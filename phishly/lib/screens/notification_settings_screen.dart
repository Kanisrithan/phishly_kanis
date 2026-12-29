import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../themes/app_theme.dart';
import '../widgets/responsive_layout.dart';

/// Allows users to manage Phishly local notification reminders for
/// cybersecurity lessons, quizzes, and safety awareness activities.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final NotificationService _service = NotificationService.instance;

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _service.reminderTime,
    );
    if (picked == null) return;
    await _service.updatePreferences(time: picked);
    if (!mounted) return;
    setState(() {});
  }

  void _sendTestReminder() {
    final message = _service.buildPreviewMessage();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Reminder preview: $message')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timeFormatted = _service.reminderTime.format(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Notification Settings')),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.softBlue,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.lightBlueBorder),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.notifications_active_outlined,
                        color: AppTheme.primaryBlue, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Stay consistent with gentle reminders for lessons, quizzes, and daily safety tips.',
                        style: TextStyle(
                          color: AppTheme.deepBlue,
                          fontSize: 13.5,
                          height: 1.38,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.menu_book_rounded,
                          color: AppTheme.primaryBlue),
                      title: const Text('Lesson Reminders',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text(
                          'Weekly reminders to complete phishing lessons'),
                      activeThumbColor: AppTheme.primaryBlue,
                      value: _service.lessonReminders,
                      onChanged: (val) async {
                        await _service.updatePreferences(lessons: val);
                        if (!mounted) return;
                        setState(() {});
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile(
                      secondary: const Icon(Icons.quiz_rounded,
                          color: AppTheme.primaryBlue),
                      title: const Text('Quiz Reminders',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text(
                          'Practice alerts for the 20-question quiz'),
                      activeThumbColor: AppTheme.primaryBlue,
                      value: _service.quizReminders,
                      onChanged: (val) async {
                        await _service.updatePreferences(quizzes: val);
                        if (!mounted) return;
                        setState(() {});
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile(
                      secondary: const Icon(Icons.shield_outlined,
                          color: AppTheme.primaryBlue),
                      title: const Text('Safety Awareness Tips',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text(
                          'Bite-sized tips on links, 2FA, and UPI safety'),
                      activeThumbColor: AppTheme.primaryBlue,
                      value: _service.safetyTipAlerts,
                      onChanged: (val) async {
                        await _service.updatePreferences(tips: val);
                        if (!mounted) return;
                        setState(() {});
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.schedule_rounded,
                      color: AppTheme.primaryBlue),
                  title: const Text('Preferred Reminder Time',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Currently set to $timeFormatted'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickTime,
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _sendTestReminder,
                icon: const Icon(Icons.notifications_outlined),
                label: const Text('Preview Test Notification'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
