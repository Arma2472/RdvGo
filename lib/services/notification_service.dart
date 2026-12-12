import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/appointment.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel =
      AndroidNotificationChannel(
    'rdvgo_reminders',
    'Rappels RdvGo',
    description: 'Rappels locaux de vos rendez-vous.',
    importance: Importance.max,
  );

  Future<void> init() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(settings);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  Future<bool> requestPermissions() async {
    var granted = true;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final permission = await android.requestNotificationsPermission();
      granted = permission ?? true;
      await android.requestExactAlarmsPermission();
    }

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final permission = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      granted = permission ?? true;
    }

    return granted;
  }

  Future<void> schedule(Appointment appointment) async {
    await cancel(appointment.id);

    final fireAt = appointment.reminderDate;
    if (fireAt == null || !fireAt.isAfter(DateTime.now())) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'rdvgo_reminders',
        'Rappels RdvGo',
        channelDescription: 'Rappels locaux de vos rendez-vous.',
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _plugin.zonedSchedule(
      appointment.id,
      'Rendez-vous : ${appointment.title}',
      'Prévu à ${_two(appointment.start.hour)}:${_two(appointment.start.minute)}'
          '${appointment.location.isEmpty ? '' : ' • ${appointment.location}'}',
      tz.TZDateTime.from(fireAt, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: appointment.id.toString(),
    );
  }

  Future<void> cancel(int id) => _plugin.cancel(id);

  String _two(int value) => value.toString().padLeft(2, '0');
}
