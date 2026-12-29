import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/dashboard_service.dart';
import '../services/firebase_progress_service.dart';
import '../themes/app_theme.dart';
import 'activity_history_screen.dart';
import 'admin_dashboard_screen.dart';
import 'login_screen.dart';
import 'notification_settings_screen.dart';
import '../widgets/responsive_layout.dart';

/// User profile screen showing name, email, profile picture avatar,
/// completed lessons, quiz performance, cloud sync status, and account settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _syncToFirebase() {
    final user = AuthService.instance.currentUser;
    if (user == null) return;
    final ds = DashboardService.instance;
    final overview = ds.getProgressOverview();

    FirebaseProgressService.instance.saveUserProfile(
      uid: user.email,
      user: user,
      completedLessons: ds.learningItems
          .where((i) => i.isCompleted)
          .map((i) => i.id)
          .toList(),
      legalGuidesRead: overview.legalGuidesRead,
      scansCompleted: overview.scansCompleted,
      bestQuizPercentage: ds.bestQuizPercentage,
      quizAttempts: ds.quizAttempts.length,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          FirebaseProgressService.instance.isCloudSyncActive
              ? 'Progress synced to Firebase Cloud Firestore.'
              : 'Progress saved locally. Run flutterfire configure to enable cloud sync.',
        ),
      ),
    );
  }

  void _logout() {
    AuthService.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final ds = DashboardService.instance;
    final overview = ds.getProgressOverview();
    final cloudActive = FirebaseProgressService.instance.isCloudSyncActive;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('My Profile')),
      body: SafeArea(
        child: ResponsiveContainer(
          child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // Profile Header Card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.deepBlue, AppTheme.primaryBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.7),
                        width: 2.5,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.white,
                      child: Text(
                        user?.initials ?? 'U',
                        style: const TextStyle(
                          color: AppTheme.primaryBlue,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.fullName ?? 'Phishly User',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'guest@phishly.app',
                    style: const TextStyle(
                      color: Color(0xFFDBEAFE),
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          cloudActive
                              ? Icons.cloud_done_rounded
                              : Icons.cloud_outlined,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cloudActive ? 'Firestore Synced' : 'Local Storage Mode',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Learning & Quiz Performance Stats
            Row(
              children: [
                Expanded(
                  child: _ProfileStatCard(
                    icon: Icons.menu_book_rounded,
                    value: '${overview.completedModules}/${overview.totalModules}',
                    label: 'Lessons Done',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ProfileStatCard(
                    icon: Icons.quiz_rounded,
                    value: ds.quizAttempts.isEmpty
                        ? '—'
                        : '${ds.bestQuizPercentage}%',
                    label: 'Best Quiz Score',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ProfileStatCard(
                    icon: Icons.radar_rounded,
                    value: '${overview.scansCompleted}',
                    label: 'Total Scans',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            const Text(
              'Account Settings',
              style: TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),

            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.history_rounded,
                        color: AppTheme.primaryBlue),
                    title: const Text('Activity History',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${ds.activities.length} saved entries'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ActivityHistoryScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined,
                        color: AppTheme.primaryBlue),
                    title: const Text('Notification Settings',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Manage lesson, quiz & safety reminders'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const NotificationSettingsScreen(),
                      ),
                    ),
                  ),
                  if (user?.isAdmin ?? false) ...[
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: const Icon(Icons.admin_panel_settings_outlined,
                          color: AppTheme.primaryBlue),
                      title: const Text('Admin Dashboard',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: const Text('Users, statistics & content management'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AdminDashboardScreen(),
                        ),
                      ),
                    ),
                  ],
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.cloud_sync_outlined,
                        color: AppTheme.primaryBlue),
                    title: const Text('Sync Progress to Cloud',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      cloudActive
                          ? 'Connected to Firebase Firestore'
                          : 'Tap to save snapshot (Firebase ready)',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _syncToFirebase,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded, color: AppTheme.dangerRed),
              label: const Text(
                'Logout',
                style: TextStyle(
                  color: AppTheme.dangerRed,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFECACA)),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryBlue, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
