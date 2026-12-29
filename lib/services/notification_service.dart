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
    await _requestNotificationPermission();
    await restoreUpcoming();
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> _requestNotificationPermission() async {
    await _android?.requestNotificationsPermission();
  }

  Future<bool> _canScheduleExact() async {
    final canExact = await _android?.canScheduleExactNotifications();
    return canExact ?? true;
  }

  Future<void> ensureExactAlarmPermission() async {
    if (await _canScheduleExact()) return;
    await _android?.requestExactAlarmsPermission();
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
      final exact = await _canScheduleExact();
      final scheduled = await _zonedSchedule(
        id: id,
        title: title,
        body: _preview(body),
        when: scheduledDate,
        details: details,
        mode: exact
            ? AndroidScheduleMode.alarmClock
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
      if (scheduled || !exact) return scheduled;

      return await _zonedSchedule(
        id: id,
        title: title,
        body: _preview(body),
        when: scheduledDate,
        details: details,
        mode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> _zonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    required NotificationDetails details,
    required AndroidScheduleMode mode,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        details,
        androidScheduleMode: mode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: id.toString(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id);
    } catch (_) {}
  }

  String _preview(String body) {
    final text = body.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isEmpty) return 'Você tem um lembrete.';
    if (text.length <= 140) return text;
    return '${text.substring(0, 137)}...';
  }
}
