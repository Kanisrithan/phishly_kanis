import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/dashboard_service.dart';
import '../themes/app_theme.dart';
import '../widgets/responsive_layout.dart';

/// Role-based Admin Dashboard displaying registered users, learning statistics,
/// quiz performance, and basic content management.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final List<String> _managedTips = [
    'Never share OTPs or UPI PINs with callers.',
    'Check the real domain before tapping any link.',
    'Enable 2FA on email and banking apps.',
  ];

  void _addTipDialog() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Add Safety Tip'),
        content: TextField(
          controller: controller,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'Enter a concise cybersecurity tip...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              setState(() => _managedTips.insert(0, text));
              Navigator.of(dialogContext).pop();
            },
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
            child: const Text('Add Tip'),
          ),
        ],
      ),
    ).then((_) => controller.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;

    // Enforce role-based access control (RBAC)
    if (user == null || !user.isAdmin) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundLight,
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_person_rounded,
                      size: 54,
                      color: AppTheme.dangerRed,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Admin Access Required',
                      style: TextStyle(
                        color: AppTheme.deepBlue,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This dashboard is restricted to Phishly administrators. Sign in with an admin account to manage users and content.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final users = AuthService.instance.allUsers;
    final ds = DashboardService.instance;
    final overview = ds.getProgressOverview();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.softBlue,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppTheme.lightBlueBorder),
                ),
                child: const Text(
                  'ADMIN',
                  style: TextStyle(
                    color: AppTheme.primaryBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 560;
              final statCards = [
                _AdminStatTile(
                  icon: Icons.people_outline_rounded,
                  label: 'Registered Users',
                  value: '${users.length}',
                ),
                _AdminStatTile(
                  icon: Icons.menu_book_rounded,
                  label: 'Lessons Completed',
                  value: '${overview.completedModules}/${overview.totalModules}',
                ),
                _AdminStatTile(
                  icon: Icons.quiz_rounded,
                  label: 'Best Quiz Score',
                  value: ds.quizAttempts.isEmpty
                      ? '—'
                      : '${ds.bestQuizPercentage}%',
                ),
                _AdminStatTile(
                  icon: Icons.radar_rounded,
                  label: 'Total Scans',
                  value: '${overview.scansCompleted}',
                ),
              ];

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  // Summary Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.midnightBlue, AppTheme.primaryBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${user.firstName}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Monitor platform adoption, learner quiz performance, and awareness content.',
                          style: TextStyle(
                            color: Color(0xFFDBEAFE),
                            fontSize: 13.5,
                            height: 1.38,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Responsive KPI Grid
                  GridView.count(
                    crossAxisCount: isWide ? 4 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: isWide ? 1.15 : 1.35,
                    children: statCards,
                  ),
                  const SizedBox(height: 22),

                  // Registered Users Roster
                  const Text(
                    'Registered Users',
                    style: TextStyle(
                      color: AppTheme.deepBlue,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Column(
                      children: users.map((u) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: u.isAdmin
                                ? AppTheme.deepBlue
                                : AppTheme.softBlue,
                            child: Text(
                              u.initials,
                              style: TextStyle(
                                color: u.isAdmin
                                    ? Colors.white
                                    : AppTheme.primaryBlue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          title: Text(
                            u.fullName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.deepBlue,
                            ),
                          ),
                          subtitle: Text(
                            u.email,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: u.isAdmin
                                  ? AppTheme.deepBlue
                                  : AppTheme.softBlue,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              u.role == UserRole.admin ? 'Admin' : 'User',
                              style: TextStyle(
                                color: u.isAdmin
                                    ? Colors.white
                                    : AppTheme.primaryBlue,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Content Management Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Content Management (Tips)',
                        style: TextStyle(
                          color: AppTheme.deepBlue,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _addTipDialog,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Tip'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: _managedTips.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final tip = entry.value;
                        return ListTile(
                          leading: const Icon(
                            Icons.tips_and_updates_outlined,
                            color: AppTheme.primaryBlue,
                          ),
                          title: Text(
                            tip,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                          trailing: IconButton(
                            tooltip: 'Delete tip',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppTheme.dangerRed,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() => _managedTips.removeAt(idx));
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AdminStatTile extends StatelessWidget {
  const _AdminStatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.primaryBlue, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
