import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Weekly reminder to do the home mosquito check.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static const int _weeklyId = 1;

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(const InitializationSettings(android: android, iOS: ios));
  }

  /// Returns true if the user allowed notifications.
  static Future<bool> requestPermission() async {
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final ios = _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      final a = await android?.requestNotificationsPermission();
      final i = await ios?.requestPermissions(alert: true, badge: true, sound: true);
      return a ?? i ?? true;
    } catch (_) {
      return false;
    }
  }

  /// Repeats every 7 days, starting 7 days after it is switched on.
  static Future<void> enableWeekly() async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'weekly_home_check',
        'Weekly home check',
        channelDescription: 'Reminds you to remove mosquito breeding places',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.periodicallyShow(
      _weeklyId,
      'DengueGuard: weekly home check',
      'Time to look for and remove mosquito breeding places at home.',
      RepeatInterval.weekly,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> disableWeekly() => _plugin.cancel(_weeklyId);
}
