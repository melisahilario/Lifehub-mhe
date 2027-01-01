import 'dart:io' show Platform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';

class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    tz.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (response) {
        // Acciones: done / snooze / add
        // El payload es 'habitId|action'
        final payload = response.payload ?? '';
        if (payload.isEmpty) return;
        final parts = payload.split('|');
        if (parts.length < 2) return;
        final habitId = parts[0];
        final action = parts[1];
        // Se delega en el callback registrado por la app
        _onAction?.call(habitId, action);
      },
    );
    _ready = true;
    if (Platform.isAndroid) {
      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestExactAlarmsPermission();
    }
  }

  void Function(String habitId, String action)? _onAction;

  void setActionHandler(void Function(String habitId, String action) handler) {
    _onAction = handler;
  }

  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    String? payload,
  }) async {
    await init();
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, hour, minute,
    );
    if (when.isBefore(now)) {
      when = when.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      _details(payload),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleWeekly({
    required int id,
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
    String? payload,
  }) async {
    await init();
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, hour, minute,
    );
    while (when.weekday != weekday || when.isBefore(now)) {
      when = when.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      _details(payload),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  NotificationDetails _details(String? payload) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'habits',
        'Hábitos',
        channelDescription: 'Recordatorios de hábitos',
        importance: Importance.high,
        priority: Priority.high,
        actions: const [
          AndroidNotificationAction('done', 'Hecho', showsUserInterface: false),
          AndroidNotificationAction('snooze', 'Posponer 5 min', showsUserInterface: false),
          AndroidNotificationAction('add', 'Añadir +1', showsUserInterface: false),
        ],
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  Future<void> cancel(int id) async {
    await init();
    await _plugin.cancel(id);
  }
}
