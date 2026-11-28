
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    final timeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZone.identifier));

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings);

    await _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> programmerRappel({
    required String bookingId,
    required DateTime startAt,
    required String roomName,
  }) async {
    final notificationTime =
    startAt.subtract(const Duration(minutes: 30));

    if (!notificationTime.isAfter(DateTime.now())) {
      return;
    }

    await _notifications.zonedSchedule(
      bookingId.hashCode,
      'Rappel de réservation',
      'Votre réservation de $roomName commence dans 30 minutes.',
      tz.TZDateTime.from(notificationTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'booking_reminders',
          'Rappels de réservation',
          channelDescription:
          'Rappel 30 minutes avant le début de la réservation',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: bookingId,
    );
  }
}
