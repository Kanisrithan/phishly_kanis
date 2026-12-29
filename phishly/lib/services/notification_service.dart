import 'package:flutter/material.dart';

/// Local notification preferences and scheduling service for Phishly.
///
/// To activate native OS notifications on Android/iOS:
///   1. Run `flutter pub add flutter_local_notifications timezone`.
///   2. Initialize `FlutterLocalNotificationsPlugin` inside [initialize].
///   3. Uncomment the plugin schedule calls in [scheduleReminders].
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  bool lessonReminders = true;
  bool quizReminders = true;
  bool safetyTipAlerts = true;
  TimeOfDay reminderTime = const TimeOfDay(hour: 19, minute: 0);

  bool _isPluginReady = false;
  bool get isPluginReady => _isPluginReady;

  Future<void> initialize() async {
    // Uncomment after adding flutter_local_notifications to pubspec.yaml:
    // const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    // const ios = DarwinInitializationSettings();
    // await _plugin.initialize(
    //   const InitializationSettings(android: android, iOS: ios),
    // );
    _isPluginReady = false;
  }

  Future<void> updatePreferences({
    bool? lessons,
    bool? quizzes,
    bool? tips,
    TimeOfDay? time,
  }) async {
    if (lessons != null) lessonReminders = lessons;
    if (quizzes != null) quizReminders = quizzes;
    if (tips != null) safetyTipAlerts = tips;
    if (time != null) reminderTime = time;
    await scheduleReminders();
  }

  Future<void> scheduleReminders() async {
    debugPrint(
      'NotificationService: scheduled lessons=$lessonReminders, '
      'quizzes=$quizReminders, tips=$safetyTipAlerts '
      'at ${reminderTime.hour}:${reminderTime.minute.toString().padLeft(2, '0')}',
    );
  }

  String buildPreviewMessage() {
    if (lessonReminders) {
      return 'Time for a 5-minute Phishly lesson: Stay sharp against phishing links!';
    }
    if (quizReminders) {
      return 'Ready to test your instincts? Take the Phishly 20-question quiz today.';
    }
    if (safetyTipAlerts) {
      return 'Daily Tip: Never share OTPs or UPI PINs with unexpected callers.';
    }
    return 'All reminders are currently turned off.';
  }
}
