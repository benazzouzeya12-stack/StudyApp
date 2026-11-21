import 'dart:async';
import 'package:flutter/foundation.dart';
import '../api.dart';

class TimerProvider extends ChangeNotifier {
  Map<String, dynamic>? session;
  List<Map<String, dynamic>> subjects = [];
  Map<String, dynamic>? lastResult;
  bool busy = false;
  String? error;

  Duration _offset = Duration.zero; // ecart entre l'horloge serveur et locale
  Timer? _ticker;

  bool get hasSession => session != null;
  bool get isPaused => session?['status'] == 'Paused';

  // Temps ecoule calcule a partir des timestamps du serveur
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

  Future<void> load() async {
    try {
      final r = await Api.instance.dio.get('/api/subjects');
      subjects = List<Map<String, dynamic>>.from(
          (r.data as List).map((e) => Map<String, dynamic>.from(e)));
      final c = await Api.instance.dio.get('/api/sessions/current');
      _setSession(c.statusCode == 204 ? null : Map<String, dynamic>.from(c.data));
    } catch (e) {
      error = errorMessage(e);
      notifyListeners();
    }
  }

  void _setSession(Map<String, dynamic>? data) {
    session = data;
    if (data != null) {
      _offset = DateTime.parse(data['serverNow'])
          .toUtc()
          .difference(DateTime.now().toUtc());
      _ticker ??= Timer.periodic(
          const Duration(seconds: 1), (_) => notifyListeners());
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
    error = null;
    notifyListeners();
  }

  Future<void> _call(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      error = errorMessage(e);
    }
    busy = false;
    notifyListeners();
  }

  Future<void> start(String mode, String? subjectId, int? targetMinutes) =>
      _call(() async {
        lastResult = null;
        final r = await Api.instance.dio.post('/api/sessions/start', data: {
          'mode': mode,
          'subjectId': subjectId,
          'targetMinutes': targetMinutes,
        });
        _setSession(Map<String, dynamic>.from(r.data));
      });

  Future<void> pause() => _call(() async {
        final r = await Api.instance.dio.post('/api/sessions/pause');
        _setSession(Map<String, dynamic>.from(r.data));
      });

  Future<void> resume() => _call(() async {
        final r = await Api.instance.dio.post('/api/sessions/resume');
        _setSession(Map<String, dynamic>.from(r.data));
      });

  Future<void> stop() => _call(() async {
        final r = await Api.instance.dio.post('/api/sessions/stop');
        lastResult = Map<String, dynamic>.from(r.data);
        _setSession(null);
      });

  Future<String?> addSubject(String name) async {
    try {
      final r = await Api.instance.dio
          .post('/api/subjects', data: {'name': name, 'color': '#4F46E5'});
      final s = Map<String, dynamic>.from(r.data);
      subjects = [...subjects, s];
      notifyListeners();
      return s['id'] as String;
    } catch (e) {
      error = errorMessage(e);
      notifyListeners();
      return null;
    }
  }

  void clearResult() {
    lastResult = null;
    notifyListeners();
  }

  void reset() {
    _ticker?.cancel();
    _ticker = null;
    session = null;
    subjects = [];
    lastResult = null;
    error = null;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
