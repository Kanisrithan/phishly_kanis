import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/dashboard_service.dart';
import '../themes/app_theme.dart';
import '../widgets/dashboard_cards.dart';
import 'login_screen.dart';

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

  void _openQuickScanSheet() {
    final inputController = TextEditingController();
    String? resultText;
    bool? isRisky;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void runScan() {
              final text = inputController.text.trim();
              if (text.isEmpty) return;

              final lower = text.toLowerCase();
              final riskyKeywords = [
                'http://',
                '.xyz',
                '.top',
                '.click',
                'urgent',
                'verify',
                'suspended',
                'otp',
                'password',
                'bit.ly',
              ];
              final hits = riskyKeywords.where(lower.contains).toList();

              _dashboardService.incrementScans();
              setState(() {});

              setSheetState(() {
                isRisky = hits.isNotEmpty;
                resultText = hits.isNotEmpty
                    ? 'Suspicious signals detected (${hits.join(", ")}). Avoid clicking or sharing personal details.'
                    : 'No obvious phishing keywords found. Always verify the sender before taking action.';
              });
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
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
                    'Quick Phishing Check',
                    style: TextStyle(
                      color: AppTheme.deepBlue,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Paste a suspicious URL or SMS/email message below.',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.5),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: inputController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'e.g., http://verify-bank-login.xyz/signin',
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: runScan,
                    icon: const Icon(Icons.radar_rounded),
                    label: const Text('Analyze Now'),
                  ),
                  if (resultText != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: (isRisky ?? false) ? AppTheme.dangerBg : AppTheme.successBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (isRisky ?? false)
                              ? const Color(0xFFFECACA)
                              : const Color(0xFFA7F3D0),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            (isRisky ?? false)
                                ? Icons.warning_amber_rounded
                                : Icons.check_circle_outline_rounded,
                            color: (isRisky ?? false)
                                ? AppTheme.dangerRed
                                : AppTheme.successGreen,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              resultText!,
                              style: TextStyle(
                                color: (isRisky ?? false)
                                    ? AppTheme.dangerRed
                                    : AppTheme.successGreen,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    ).then((_) => inputController.dispose());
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
