import 'package:flutter/material.dart';
import '../models/awareness_models.dart';
import '../services/dashboard_service.dart';
import '../themes/app_theme.dart';
import 'cybercrime_reporting_screen.dart';
import 'indian_cyber_laws_screen.dart';

/// Legal Awareness screen explaining phishing, cybercrime, digital rights,
/// and online safety using expandable cards in simple English.
class LegalAwarenessScreen extends StatefulWidget {
  const LegalAwarenessScreen({super.key});

  @override
  State<LegalAwarenessScreen> createState() => _LegalAwarenessScreenState();
}

class _LegalAwarenessScreenState extends State<LegalAwarenessScreen> {
  static const List<LegalTopic> _topics = [
    LegalTopic(
      title: 'What is Phishing?',
      subtitle: 'Understanding online trick messages & fake links',
      icon: Icons.phishing_rounded,
      explanation:
          'Phishing is a type of online scam where someone pretends to be a bank, delivery company, government office, or friend. They send fake emails, text messages, or links to trick you into sharing passwords, OTPs, or money.',
      keyPoints: [
        'Phishing targets people, not just computers.',
        'Scammers often create panic using words like "urgent" or "account blocked".',
        'A fake website can look very similar to a real one—always check the web address.',
      ],
    ),
    LegalTopic(
      title: 'What is Cybercrime?',
      subtitle: 'Unlawful activities using phones, computers, or the internet',
      icon: Icons.gavel_rounded,
      explanation:
          'Cybercrime means any illegal act carried out using a computer, smartphone, or the internet. Common examples include online banking fraud, stealing someone’s identity, hacking social media accounts, and creating fake websites.',
      keyPoints: [
        'Stealing login details or money online is a punishable crime.',
        'Even an attempted scam can be reported so others stay protected.',
        'Victims of phishing are NOT criminals—the law protects innocent victims.',
      ],
    ),
    LegalTopic(
      title: 'Your Digital Rights',
      subtitle: 'What you are entitled to as an internet user',
      icon: Icons.verified_user_outlined,
      explanation:
          'Every internet user has basic rights to privacy, safety, and fair treatment online. Companies that store your personal data must protect it reasonably, and you have the right to report fraud or misuse of your identity.',
      keyPoints: [
        'Right to privacy: Personal information should not be misused without permission.',
        'Right to report: You can file a cybercrime complaint if you face online fraud.',
        'Right to dispute: Prompt reporting to your bank helps protect you in unauthorized transactions.',
      ],
    ),
    LegalTopic(
      title: 'Online Safety Basics',
      subtitle: 'Everyday habits that keep your accounts secure',
      icon: Icons.shield_outlined,
      explanation:
          'Most online scams can be stopped with a few simple habits. Slow down before tapping unexpected links, turn on extra account protection, and never share secret codes with anyone.',
      keyPoints: [
        'Never share OTPs, PINs, or passwords over SMS, email, or phone calls.',
        'Use strong, different passwords and turn on two-factor authentication (2FA).',
        'Save screenshots of suspicious messages before deleting or blocking them.',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    DashboardService.instance.markLegalGuideRead();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Legal Awareness')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // Intro Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.deepBlue, AppTheme.primaryBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.balance_rounded, color: Colors.white, size: 26),
                      SizedBox(width: 10),
                      Text(
                        'Know Your Digital Rights',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Simple, beginner-friendly guides explaining online fraud, cybercrime protections, and how to stay safe on the internet.',
                    style: TextStyle(
                      color: Color(0xFFDBEAFE),
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            const Text(
              'Essential Topics',
              style: TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),

            // Expandable Topic Cards
            ..._topics.asMap().entries.map((entry) {
              final index = entry.key;
              final topic = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      initiallyExpanded: index == 0,
                      tilePadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.softBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(topic.icon, color: AppTheme.primaryBlue, size: 22),
                      ),
                      title: Text(
                        topic.title,
                        style: const TextStyle(
                          color: AppTheme.deepBlue,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        topic.subtitle,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                      children: [
                        Text(
                          topic.explanation,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...topic.keyPoints.map(
                          (point) => Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: AppTheme.primaryBlue,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    point,
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 13,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 10),
            const Text(
              'Explore More',
              style: TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),

            _NavigationActionCard(
              icon: Icons.menu_book_rounded,
              title: 'Indian Cyber Laws',
              subtitle: 'Information Technology Act, 2000 provisions & official references.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const IndianCyberLawsScreen(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _NavigationActionCard(
              icon: Icons.support_agent_rounded,
              title: 'Cybercrime Reporting Guide',
              subtitle: 'Step-by-step guide with the 1930 helpline & official portal.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CybercrimeReportingScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationActionCard extends StatelessWidget {
  const _NavigationActionCard({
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
    return Card(
      color: AppTheme.softBlue,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.lightBlueBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                        height: 1.3,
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
