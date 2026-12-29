import 'package:flutter/material.dart';
import '../models/awareness_models.dart';
import '../themes/app_theme.dart';

/// Cybersecurity Safety Tips screen explaining password safety, two-factor
/// authentication, safe browsing, suspicious links, and online payment protection.
class SecurityTipsScreen extends StatelessWidget {
  const SecurityTipsScreen({super.key});

  static const List<DetailedSecurityTip> _tips = [
    DetailedSecurityTip(
      title: 'Password Safety',
      category: 'Accounts',
      summary:
          'Strong, unique passwords prevent attackers from unlocking multiple accounts if one service is breached.',
      icon: Icons.password_rounded,
      checklist: [
        'Use at least 12 characters combining letters, numbers, and symbols.',
        'Never reuse the same password for email, banking, and social apps.',
        'Avoid obvious details like birthdays, names, or "123456".',
        'Consider a trusted password manager to keep track safely.',
      ],
    ),
    DetailedSecurityTip(
      title: 'Two-Factor Authentication (2FA)',
      category: 'Extra Protection',
      summary:
          '2FA adds a second verification step so even a stolen password alone is not enough to break into your account.',
      icon: Icons.phonelink_lock_rounded,
      checklist: [
        'Turn on 2FA for email, banking, UPI, and social media accounts.',
        'Prefer authenticator apps (like Google/Microsoft Authenticator) over SMS when available.',
        'Never approve a 2FA login prompt you did not initiate.',
      ],
    ),
    DetailedSecurityTip(
      title: 'Safe Browsing',
      category: 'Web Safety',
      summary:
          'Simple browsing habits keep your device safe from fake login pages, drive-by downloads, and risky pop-ups.',
      icon: Icons.public_rounded,
      checklist: [
        'Keep your browser and mobile operating system updated regularly.',
        'Avoid entering passwords or card details on public Wi-Fi networks.',
        'Download apps only from official app stores (Google Play / App Store).',
        'Bookmark important banking and government websites for direct access.',
      ],
    ),
    DetailedSecurityTip(
      title: 'Handling Suspicious Links',
      category: 'Phishing Defense',
      summary:
          'Most phishing attacks begin with a single tap on a deceptive URL sent through email, SMS, or messaging apps.',
      icon: Icons.link_off_rounded,
      checklist: [
        'Pause for 10 seconds before tapping unexpected or urgent links.',
        'Check the real domain name carefully before the first single slash (/).',
        'Be cautious with shortened links, odd extensions (.xyz, .top), or QR codes.',
        'Paste suspicious links into Phishly’s URL Detection screen first.',
      ],
    ),
    DetailedSecurityTip(
      title: 'Online Payment Protection',
      category: 'Financial Safety',
      summary:
          'Protect your bank accounts, cards, and UPI wallets while shopping or transferring money online.',
      icon: Icons.credit_card_rounded,
      checklist: [
        'Remember: You NEVER need to enter your UPI PIN to receive money.',
        'Enable instant SMS/app transaction alerts for your bank accounts.',
        'Set lower daily transaction limits for online cards and wallets.',
        'Check seller reviews carefully and avoid deals that look impossibly cheap.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Cybersecurity Safety Tips')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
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
                      Icon(Icons.tips_and_updates_rounded, color: Colors.white, size: 26),
                      SizedBox(width: 10),
                      Text(
                        'Daily Cyber Safety Checklist',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Five practical habits that block the majority of phishing scams, account takeovers, and payment fraud.',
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

            ..._tips.map(
              (tip) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: AppTheme.softBlue,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(color: AppTheme.lightBlueBorder),
                              ),
                              child: Icon(tip.icon, color: AppTheme.primaryBlue, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tip.category.toUpperCase(),
                                    style: const TextStyle(
                                      color: AppTheme.primaryBlue,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    tip.title,
                                    style: const TextStyle(
                                      color: AppTheme.deepBlue,
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          tip.summary,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...tip.checklist.map(
                          (point) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: AppTheme.successGreen,
                                    size: 17,
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    point,
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 13,
                                      height: 1.38,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
