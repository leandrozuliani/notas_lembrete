import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../database/database_helper.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    await _setLocalTimeZone();

    const androidSettings =
        AndroidInitializationSettings('@drawable/ic_notification');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);
    await requestPermissions();
    await restoreUpcoming();
  }

  Future<void> requestPermissions() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  Future<void> _setLocalTimeZone() async {
    try {
      final timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
    }
  }

  Future<void> restoreUpcoming() async {
    final notes = await DatabaseHelper.instance.getAll();
    final now = DateTime.now();
    for (final note in notes) {
      final reminderAt = note.reminderAt;
      if (note.id == null || reminderAt == null) continue;
      if (!reminderAt.isAfter(now)) continue;
      await schedule(
        id: note.id!,
        title: note.title,
        body: note.content,
        when: reminderAt,
      );
    }
  }

  Future<bool> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime when,
  }) async {
    if (!when.isAfter(DateTime.now())) return false;

    try {
      await requestPermissions();
      final scheduledDate = tz.TZDateTime.from(when, tz.local);
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'lembretes_notas',
          'Lembrete de notas',
          channelDescription: 'Alerta de lembretes',
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.reminder,
          playSound: true,
          enableVibration: true,
        ),
      );

      try {
        await _plugin.zonedSchedule(
          id,
          title,
          _preview(body),
          scheduledDate,
          details,
          androidScheduleMode: AndroidScheduleMode.alarmClock,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: id.toString(),
        );
      } catch (_) {
        await _plugin.zonedSchedule(
          id,
          title,
          _preview(body),
          scheduledDate,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: id.toString(),
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }

  String _preview(String body) {
    final text = body.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isEmpty) return 'Você tem um lembrete.';
    if (text.length <= 140) return text;
    return '${text.substring(0, 137)}...';
  }
}
