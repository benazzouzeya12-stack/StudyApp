import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  // ids reserves: 100 = objectif Focus, 200..215 = phases Pomodoro
  static const _focusId = 100;
  static const _pomodoroFirstId = 200;
  static const _pomodoroCount = 16;

  Future<void> init() async {
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(const InitializationSettings(android: android));
      final impl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await impl?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {
      // plateforme non supportee (web, desktop): on ignore
    }
  }

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'study_timer',
      'Study Timer',
      channelDescription: 'Alertes de seance (objectif, Pomodoro)',
      importance: Importance.max,
      priority: Priority.high,
    ),
  );

  Future<void> schedule(
      int id, String title, String body, Duration delay) async {
    if (!_ready) return;
    final when =
        tz.TZDateTime.from(DateTime.now().add(delay), tz.UTC);
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        _details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          when,
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (_) {}
    }
  }

  Future<void> cancelSession() async {
    if (!_ready) return;
    try {
      await _plugin.cancel(_focusId);
      for (var i = 0; i < _pomodoroCount; i++) {
        await _plugin.cancel(_pomodoroFirstId + i);
      }
    } catch (_) {}
  }

  int get focusId => _focusId;
  int get pomodoroFirstId => _pomodoroFirstId;
}
