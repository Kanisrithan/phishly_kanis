import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/dashboard_service.dart';
import '../themes/app_theme.dart';
import '../widgets/dashboard_cards.dart';
import 'email_detection_screen.dart';
import 'login_screen.dart';
import 'sms_detection_screen.dart';
import 'url_detection_screen.dart';

/// Modern Home Dashboard for Phishly displaying welcome header, profile icon,
/// progress overview, phishing detection shortcut, legal awareness card,
/// learning section, and security tips.
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final DashboardService _dashboardService = DashboardService.instance;

  Future<void> _openDetector(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    if (!mounted) return;
    setState(() {});
  }

  void _openQuickScanSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.borderLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Choose Detection Tool',
                style: TextStyle(
                  color: AppTheme.deepBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Select what you would like to analyze safely.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.5),
              ),
              const SizedBox(height: 16),
              _DetectorChoiceTile(
                icon: Icons.link_rounded,
                title: 'URL Detection',
                subtitle: 'Check HTTPS, spelling irregularities & subdomains.',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _openDetector(const UrlDetectionScreen());
                },
              ),
              const SizedBox(height: 10),
              _DetectorChoiceTile(
                icon: Icons.mark_email_read_outlined,
                title: 'Email Phishing Detection',
                subtitle: 'Spot fake senders, urgency & confidential requests.',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _openDetector(const EmailDetectionScreen());
                },
              ),
              const SizedBox(height: 10),
              _DetectorChoiceTile(
                icon: Icons.sms_outlined,
                title: 'SMS Phishing Detection',
                subtitle: 'Detect fake offers, impersonation & scam links.',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _openDetector(const SmsDetectionScreen());
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _openLegalAwarenessSheet() {
    _dashboardService.markLegalGuideRead();
    setState(() {});

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.borderLight,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(Icons.gavel_rounded, color: AppTheme.primaryBlue),
                SizedBox(width: 10),
                Text(
                  'Legal Awareness Essentials',
                  style: TextStyle(
                    color: AppTheme.deepBlue,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const _BulletLine(
              text: 'Preserve screenshots showing sender address, full URL, and timestamp.',
            ),
            const _BulletLine(
              text: 'Report financial phishing immediately through your bank’s official helpline.',
            ),
            const _BulletLine(
              text: 'File an incident report with your national cybercrime portal even if no money was lost.',
            ),
            const _BulletLine(
              text: 'Victims of online impersonation are protected under cybercrime and consumer laws.',
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Got It'),
            ),
          ],
        ),
      ),
    );
  }

  void _openProfileSheet() {
    final user = AuthService.instance.currentUser;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppTheme.primaryBlue,
              child: Text(
                user?.initials ?? 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              user?.fullName ?? 'Phishly User',
              style: const TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user?.email ?? 'guest@phishly.app',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13.5),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                AuthService.instance.logout();
                Navigator.of(sheetContext).pop();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout_rounded, color: AppTheme.dangerRed),
              label: const Text(
                'Logout',
                style: TextStyle(color: AppTheme.dangerRed, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFECACA)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final overview = _dashboardService.getProgressOverview();
    final learningItems = _dashboardService.learningItems;
    final tips = _dashboardService.securityTips;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Top Header with Welcome Message & User Profile Icon
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, ${user?.firstName ?? "Friend"} 👋',
                            style: const TextStyle(
                              color: AppTheme.deepBlue,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Stay alert and browse safely today.',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: _openProfileSheet,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.lightBlueBorder, width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: AppTheme.primaryBlue,
                          child: Text(
                            user?.initials ?? 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Progress Overview
                  ProgressOverviewCard(overview: overview),
                  const SizedBox(height: 20),

                  // Phishing Detection Shortcut
                  PhishingDetectionShortcutCard(
                    onScanPressed: _openQuickScanSheet,
                  ),
                  const SizedBox(height: 12),

                  // Direct Quick-Access Row for URL / Email / SMS Scanners
                  Row(
                    children: [
                      Expanded(
                        child: _QuickToolChip(
                          icon: Icons.link_rounded,
                          label: 'URL Check',
                          onTap: () => _openDetector(const UrlDetectionScreen()),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickToolChip(
                          icon: Icons.email_outlined,
                          label: 'Email Check',
                          onTap: () => _openDetector(const EmailDetectionScreen()),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickToolChip(
                          icon: Icons.sms_outlined,
                          label: 'SMS Check',
                          onTap: () => _openDetector(const SmsDetectionScreen()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Legal Awareness Card
                  LegalAwarenessCard(
                    guidesRead: overview.legalGuidesRead,
                    totalGuides: overview.totalLegalGuides,
                    onTap: _openLegalAwarenessSheet,
                  ),
                  const SizedBox(height: 24),

                  // Learning Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Learning Section',
                        style: TextStyle(
                          color: AppTheme.deepBlue,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${overview.completedModules}/${overview.totalModules} Done',
                        style: const TextStyle(
                          color: AppTheme.primaryBlue,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  ...learningItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LearningModuleCard(
                        item: item,
                        onToggleComplete: () {
                          setState(() {
                            _dashboardService.toggleLearningItem(item.id);
                          });
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Security Tips Header
                  const Text(
                    'Security Tips',
                    style: TextStyle(
                      color: AppTheme.deepBlue,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                ]),
              ),
            ),

            // Horizontal Security Tips Strip
            SliverToBoxAdapter(
              child: SizedBox(
                height: 162,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: tips.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, index) => SecurityTipCard(tip: tips[index]),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  const _BulletLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.check_circle_rounded, size: 18, color: AppTheme.primaryBlue),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickToolChip extends StatelessWidget {
  const _QuickToolChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surfaceWhite,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppTheme.primaryBlue, size: 22),
              const SizedBox(height: 5),
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.deepBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetectorChoiceTile extends StatelessWidget {
  const _DetectorChoiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.softBlue,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppTheme.primaryBlue, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppTheme.deepBlue,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppTheme.primaryBlue),
            ],
          ),
        ),
      ),
    );
  }
}
