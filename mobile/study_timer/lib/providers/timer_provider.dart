import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api.dart';
import '../i18n.dart' show tr;
import '../services/notification_service.dart';

class TimerProvider extends ChangeNotifier {
  Map<String, dynamic>? session;
  List<Map<String, dynamic>> subjects = [];
  Map<String, dynamic>? lastResult;
  bool busy = false;
  String? error;

  // File d'attente des evenements (Start/Pause/Resume/Stop) a synchroniser
  List<Map<String, dynamic>> _queue = [];
  bool _queueLoaded = false;
  bool _flushing = false;

  Duration _offset = Duration.zero; // ecart entre l'horloge serveur et locale
  Timer? _ticker;
  Timer? _retry;

  int get pendingCount => _queue.length;
  bool get hasSession => session != null;
  bool get isPaused => session?['status'] == 'Paused';

  // Temps ecoule calcule a partir des timestamps (RG02)
  int get elapsedSeconds {
    final s = session;
    if (s == null) return 0;
    final started = DateTime.parse(s['startedAt']).toUtc();
    final pausedSeconds = (s['pausedSeconds'] ?? 0) as int;
    final end = isPaused
        ? DateTime.parse(s['pausedAt']).toUtc()
        : DateTime.now().toUtc().add(_offset);
    final v = end.difference(started).inSeconds - pausedSeconds;
    return v < 0 ? 0 : v;
  }

  // ------------------------------------------------------ stockage local
  Future<void> _saveQueue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pending_events', jsonEncode(_queue));
  }

  Future<void> _loadQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('pending_events');
    _queue = raw == null
        ? []
        : List<Map<String, dynamic>>.from(
            (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e)));
    _queueLoaded = true;
    // reconstruit la seance en cours a partir des evenements non synchronises
    if (_queue.isNotEmpty) {
      Map<String, dynamic>? s;
      for (final ev in _queue) {
        s = _apply(s, ev, setResult: false);
      }
      session = s;
      _updateTicker();
      _retry ??= Timer.periodic(const Duration(seconds: 10), (_) => flush());
    }
  }

  Future<void> _saveSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('subjects_cache', jsonEncode(subjects));
  }

  Future<void> _loadSubjectsCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('subjects_cache');
    if (raw != null) {
      subjects = List<Map<String, dynamic>>.from(
          (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e)));
    }
  }

  // ------------------------------------------------- application locale
  Map<String, dynamic>? _apply(Map<String, dynamic>? s, Map<String, dynamic> ev,
      {bool setResult = true}) {
    final type = ev['type'];
    final at = DateTime.parse(ev['at']).toUtc();

    if (type == 'start') {
      String? subjectName;
      for (final sub in subjects) {
        if (sub['id'] == ev['subjectId']) subjectName = sub['name'] as String?;
      }
      return {
        'id': 'local',
        'mode': ev['mode'],
        'status': 'Running',
        'subjectId': ev['subjectId'],
        'subjectName': subjectName,
        'targetMinutes': ev['targetMinutes'],
        'startedAt': ev['at'],
        'pausedAt': null,
        'pausedSeconds': 0,
      };
    }
    if (s == null) return null;

    final started = DateTime.parse(s['startedAt']).toUtc();
    final paused = (s['pausedSeconds'] ?? 0) as int;

    if (type == 'pause' && s['status'] == 'Running') {
      return {...s, 'status': 'Paused', 'pausedAt': ev['at']};
    }
    if (type == 'resume' && s['status'] == 'Paused') {
      final p = DateTime.parse(s['pausedAt']).toUtc();
      return {
        ...s,
        'status': 'Running',
        'pausedAt': null,
        'pausedSeconds': paused + at.difference(p).inSeconds,
      };
    }
    if (type == 'stop') {
      final end =
          s['status'] == 'Paused' ? DateTime.parse(s['pausedAt']).toUtc() : at;
      final sec = end.difference(started).inSeconds - paused;
      final valid = sec >= 60 && sec <= 12 * 3600;
      if (setResult) {
        lastResult = {
          'status': valid ? 'Completed' : 'Rejected',
          'isValid': valid,
          'elapsedSeconds': sec < 0 ? 0 : sec,
        };
      }
      return null;
    }
    return s;
  }

  void _updateTicker() {
    if (session != null) {
      _ticker ??=
          Timer.periodic(const Duration(seconds: 1), (_) => notifyListeners());
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  void _setSession(Map<String, dynamic>? data) {
    session = data;
    if (data != null && data['serverNow'] != null) {
      _offset = DateTime.parse(data['serverNow'])
          .toUtc()
          .difference(DateTime.now().toUtc());
    }
    _updateTicker();
    error = null;
    _syncNotifications();
    notifyListeners();
  }

  // ---------------------------------------------------- synchronisation
  Future<void> flush() async {
    if (_flushing || _queue.isEmpty) return;
    _flushing = true;
    final batch = List<Map<String, dynamic>>.from(_queue);
    try {
      final r = await Api.instance.dio
          .post('/api/sessions/sync', data: {'events': batch});
      final data = Map<String, dynamic>.from(r.data);
      if (data['serverNow'] != null) {
        _offset = DateTime.parse(data['serverNow'])
            .toUtc()
            .difference(DateTime.now().toUtc());
      }
      _queue.removeRange(0, batch.length);
      await _saveQueue();

      String? failure;
      for (final res in (data['results'] as List)) {
        if (res['ok'] != true && failure == null) {
          failure = res['error']?.toString();
        }
      }
      if (_queue.isEmpty) {
        if (data['lastStopped'] != null) {
          lastResult = Map<String, dynamic>.from(data['lastStopped']);
        }
        final cur = data['current'];
        _setSession(cur == null ? null : Map<String, dynamic>.from(cur));
      }
      error = failure;
    } on DioException catch (e) {
      if (e.response != null) {
        final code = e.response!.statusCode ?? 0;
        // erreur definitive (hors 401): on abandonne ce lot
        if (code >= 400 && code < 500 && code != 401) {
          _queue.removeRange(0, batch.length);
          await _saveQueue();
        }
        error = errorMessage(e);
      }
      // sans reponse = hors ligne: on garde la file et on reessaie
    } catch (_) {
      error = 'Erreur de synchronisation.';
    } finally {
      _flushing = false;
      if (_queue.isEmpty) {
        _retry?.cancel();
        _retry = null;
      } else {
        _retry ??= Timer.periodic(const Duration(seconds: 10), (_) => flush());
      }
      notifyListeners();
    }
  }

  Future<void> _enqueue(Map<String, dynamic> ev) async {
    if (!_queueLoaded) await _loadQueue();
    ev['at'] = DateTime.now().toUtc().add(_offset).toIso8601String();
    if (ev['type'] != 'start') ev['key'] = session?['startedAt'];
    session = _apply(session, ev);
    _queue.add(ev);
    await _saveQueue();
    _updateTicker();
    _syncNotifications();
    error = null;
    notifyListeners();
    await flush();
  }

  // -------------------------------------------------------------- API
  Future<void> load() async {
    if (!_queueLoaded) await _loadQueue();
    await flush();
    try {
      final r = await Api.instance.dio.get('/api/subjects');
      subjects = List<Map<String, dynamic>>.from(
          (r.data as List).map((e) => Map<String, dynamic>.from(e)));
      await _saveSubjects();
      if (_queue.isEmpty) {
        final c = await Api.instance.dio.get('/api/sessions/current');
        _setSession(
            c.statusCode == 204 ? null : Map<String, dynamic>.from(c.data));
      }
    } catch (e) {
      if (subjects.isEmpty) await _loadSubjectsCache();
      error = (e is DioException && e.response == null)
          ? 'Mode hors ligne : tes actions seront synchronisees plus tard.'
          : errorMessage(e);
      notifyListeners();
    }
  }

  Future<void> start(String mode, String? subjectId, int? targetMinutes,
      [String? taskId]) async {
    if (session != null) {
      error = 'Une seance est deja en cours.';
      notifyListeners();
      return;
    }
    lastResult = null;
    await _enqueue({
      'type': 'start',
      'mode': mode,
      'subjectId': subjectId,
      'targetMinutes': targetMinutes,
      'taskId': taskId,
    });
  }

  Future<void> pause() async {
    if (session == null || isPaused) return;
    await _enqueue({'type': 'pause'});
  }

  Future<void> resume() async {
    if (session == null || !isPaused) return;
    await _enqueue({'type': 'resume'});
  }

  Future<void> stop() async {
    if (session == null) return;
    await _enqueue({'type': 'stop'});
  }

  Future<String?> addSubject(String name) async {
    try {
      final r = await Api.instance.dio
          .post('/api/subjects', data: {'name': name, 'color': '#4F46E5'});
      final s = Map<String, dynamic>.from(r.data);
      subjects = [...subjects, s];
      await _saveSubjects();
      notifyListeners();
      return s['id'] as String;
    } catch (e) {
      error = errorMessage(e);
      notifyListeners();
      return null;
    }
  }

  // Programme (ou annule) les notifications de la seance en cours
  Future<void> _syncNotifications() async {
    final n = NotificationService.instance;
    await n.cancelSession();
    final s = session;
    if (s == null || isPaused) return;

    final mode = s['mode'] as String;
    final elapsed = elapsedSeconds;

    if (mode == 'Focus' && s['targetMinutes'] != null) {
      final target = (s['targetMinutes'] as int) * 60;
      if (elapsed < target) {
        await n.schedule(
          n.focusId,
          tr('Objectif atteint !'),
          tr('Tu as etudie ${s['targetMinutes']} minutes. Bravo !'),
          Duration(seconds: target - elapsed),
        );
      }
    } else if (mode == 'Pomodoro') {
      var id = n.pomodoroFirstId;
      var count = 0;
      for (var c = elapsed ~/ 1800; count < 16; c++) {
        final workEnd = c * 1800 + 1500;
        final pauseEnd = (c + 1) * 1800;
        if (workEnd > elapsed && count < 16) {
          await n.schedule(
              id++,
              tr('Pause !'),
              tr('25 minutes de travail terminees. Repose-toi 5 minutes.'),
              Duration(seconds: workEnd - elapsed));
          count++;
        }
        if (pauseEnd > elapsed && count < 16) {
          await n.schedule(
              id++,
              tr('Au travail !'),
              tr('Pause terminee, on reprend.'),
              Duration(seconds: pauseEnd - elapsed));
          count++;
        }
      }
    }
  }

  void clearResult() {
    lastResult = null;
    notifyListeners();
  }

  // Appele a la deconnexion: efface les donnees locales de l'utilisateur
  void reset() {
    _ticker?.cancel();
    _ticker = null;
    _retry?.cancel();
    _retry = null;
    session = null;
    subjects = [];
    lastResult = null;
    error = null;
    _queue = [];
    _queueLoaded = false;
    SharedPreferences.getInstance().then((p) {
      p.remove('pending_events');
      p.remove('subjects_cache');
    });
    NotificationService.instance.cancelSession();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _retry?.cancel();
    super.dispose();
  }
}
