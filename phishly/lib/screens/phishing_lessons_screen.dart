import 'package:flutter/material.dart';
import '../models/awareness_models.dart';
import '../themes/app_theme.dart';

/// Interactive Phishing Awareness Lessons module covering phishing, smishing,
/// vishing, spear phishing, fake websites, and identity theft with visual
/// illustrations, real-world examples, and Previous/Next navigation buttons.
class PhishingLessonsScreen extends StatefulWidget {
  const PhishingLessonsScreen({
    super.key,
    this.initialIndex = 0,
  });

  final int initialIndex;

  @override
  State<PhishingLessonsScreen> createState() => _PhishingLessonsScreenState();
}

class _PhishingLessonsScreenState extends State<PhishingLessonsScreen> {
  static const List<PhishingLesson> _lessons = [
    PhishingLesson(
      id: 'phishing',
      title: 'Phishing (Email Scams)',
      tagline: 'Fake emails disguised as trusted organizations',
      description:
          'Phishing is the most common online scam. Attackers send emails that look like they come from your bank, employer, or a popular service to trick you into clicking a bad link or sharing your login details.',
      exampleTitle: 'Real-World Example',
      exampleText:
          '"URGENT: Your bank account has been locked due to suspicious activity. Click here within 24 hours to verify your password and keep your account active."',
      redFlags: [
        'Generic greetings such as "Dear Customer" instead of your name.',
        'Sender email uses a free or misspelled domain name.',
        'Creates panic with tight deadlines like "within 24 hours".',
      ],
      protectionTip:
          'Do not click links inside unexpected emails. Open your official banking app or type the website address directly.',
      icon: Icons.mark_email_unread_rounded,
      accentColor: Color(0xFF1D4ED8),
    ),
    PhishingLesson(
      id: 'smishing',
      title: 'Smishing (SMS Scams)',
      tagline: 'Deceptive text messages with urgent links',
      description:
          'Smishing combines "SMS" and "phishing". Scammers send text messages about fake parcel deliveries, electricity bills, lottery prizes, or bank KYC updates containing shortened or malicious links.',
      exampleTitle: 'Real-World Example',
      exampleText:
          '"Your courier parcel is held at customs. Pay ₹49 fee today to avoid return: http://bit.ly/parcel-update-now"',
      redFlags: [
        'Shortened links (like bit.ly) that hide the real website.',
        'Sent from an ordinary personal mobile number.',
        'Unexpected requests for small fees, KYC updates, or OTPs.',
      ],
      protectionTip:
          'Verify delivery or utility alerts through the company’s official app or customer care number.',
      icon: Icons.sms_failed_rounded,
      accentColor: Color(0xFF0284C7),
    ),
    PhishingLesson(
      id: 'vishing',
      title: 'Vishing (Voice Call Scams)',
      tagline: 'Phone calls from fake bank or tech support officers',
      description:
          'Vishing is voice phishing. Callers pretend to be bank employees, police officers, courier agents, or customer support representatives to pressure you into revealing OTPs, PINs, or installing remote-access apps.',
      exampleTitle: 'Real-World Example',
      exampleText:
          '"Hello, I am calling from your bank’s fraud department. Someone tried to withdraw ₹25,000. Please read out the 6-digit OTP we just sent so I can cancel it."',
      redFlags: [
        'Caller asks for your OTP, CVV, ATM PIN, or password.',
        'Tells you to install screen-sharing apps like AnyDesk or TeamViewer.',
        'Pressures you to stay on the line and not tell anyone.',
      ],
      protectionTip:
          'Hang up politely and call the official number printed on the back of your bank card.',
      icon: Icons.phone_in_talk_rounded,
      accentColor: Color(0xFF2563EB),
    ),
    PhishingLesson(
      id: 'spear-phishing',
      title: 'Spear Phishing',
      tagline: 'Personalized scams targeted specifically at you',
      description:
          'Unlike mass spam, spear phishing targets a specific person or workplace. Attackers research your name, job role, or recent activity from social media to make the fake message look convincing.',
      exampleTitle: 'Real-World Example',
      exampleText:
          'An email pretending to be your manager: "Hi Rahul, I am stuck in a meeting. Please urgently purchase 5 gift cards for a client and reply with the codes."',
      redFlags: [
        'Unusual financial or urgent requests from a familiar name.',
        'Subtle spelling changes in the sender’s email address.',
        'Discourages you from calling to confirm in person.',
      ],
      protectionTip:
          'Always double-check unusual requests from colleagues or friends using a separate channel like a phone call.',
      icon: Icons.track_changes_rounded,
      accentColor: Color(0xFF1E40AF),
    ),
    PhishingLesson(
      id: 'fake-websites',
      title: 'Fake Websites',
      tagline: 'Cloned login and shopping pages designed to steal data',
      description:
          'Scammers copy the logo, colors, and layout of real banks, payment portals, or shopping sites. Anything you type into these lookalike pages—like usernames, passwords, or card numbers—goes straight to the attacker.',
      exampleTitle: 'Real-World Example',
      exampleText:
          'A fake login page hosted at "http://hdfcbank.account-verify.xyz/login" instead of the genuine bank domain.',
      redFlags: [
        'Misspelled brand names or digit swaps (like "paypa1" instead of "paypal").',
        'Risky domain endings such as .xyz, .top, or .click.',
        'Prices that are far too cheap to be realistic on unknown shopping sites.',
      ],
      protectionTip:
          'Read the website domain from right to left and remember that HTTPS alone does not guarantee a website is genuine.',
      icon: Icons.language_rounded,
      accentColor: Color(0xFF0F3460),
    ),
    PhishingLesson(
      id: 'identity-theft',
      title: 'Identity Theft',
      tagline: 'Misuse of your personal information for fraud',
      description:
          'Identity theft happens when scammers collect your personal details—such as passwords, Aadhaar/PAN details, photos, or bank data—and pretend to be you to take loans, open fake accounts, or commit fraud.',
      exampleTitle: 'Real-World Example',
      exampleText:
          'Uploading ID proof photos to an unverified "instant job offer" or "KYC verification" form, which is later misused for unauthorized accounts.',
      redFlags: [
        'Requests for full ID documents over WhatsApp or unofficial forms.',
        'Unexpected login alerts, password resets, or credit inquiries.',
        'Friends telling you they received strange messages from your profile.',
      ],
      protectionTip:
          'Share identity documents only through official, verified portals and keep 2FA enabled on all key accounts.',
      icon: Icons.badge_outlined,
      accentColor: Color(0xFF1E3A8A),
    ),
  ];

  late int _currentIndex;
  final Set<String> _completedIds = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _lessons.length - 1);
  }

  void _goTo(int nextIndex) {
    setState(() {
      _completedIds.add(_lessons[_currentIndex].id);
      _currentIndex = nextIndex.clamp(0, _lessons.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _lessons[_currentIndex];
    final isFirst = _currentIndex == 0;
    final isLast = _currentIndex == _lessons.length - 1;
    final progress = (_currentIndex + 1) / _lessons.length;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Phishing Lessons'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_currentIndex + 1} / ${_lessons.length}',
                style: const TextStyle(
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Progress Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: AppTheme.lightBlueBorder.withValues(alpha: 0.45),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                ),
              ),
            ),

            // Horizontal Topic Selector Dots
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: _lessons.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final item = _lessons[index];
                  final selected = index == _currentIndex;
                  final done = _completedIds.contains(item.id);
                  return ChoiceChip(
                    label: Text(item.title.split(' ').first),
                    selected: selected,
                    onSelected: (_) => setState(() => _currentIndex = index),
                    selectedColor: AppTheme.primaryBlue,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppTheme.deepBlue,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                    avatar: done && !selected
                        ? const Icon(Icons.check_circle,
                            size: 16, color: AppTheme.successGreen)
                        : null,
                    backgroundColor: AppTheme.surfaceWhite,
                    side: BorderSide(
                      color: selected ? AppTheme.primaryBlue : AppTheme.borderLight,
                    ),
                  );
                },
              ),
            ),

            // Scrollable Lesson Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  child: Column(
                    key: ValueKey(lesson.id),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Illustrated Header Card
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [lesson.accentColor, AppTheme.accentBlue],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  width: 2,
                                ),
                              ),
                              child: Icon(lesson.icon, color: Colors.white, size: 40),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              lesson.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              lesson.tagline,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFDBEAFE),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Description
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'What It Is',
                                style: TextStyle(
                                  color: AppTheme.deepBlue,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                lesson.description,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 14,
                                  height: 1.48,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Real-World Example
                      Card(
                        color: AppTheme.warningBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(color: Color(0xFFFDE68A)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.visibility_outlined,
                                      color: AppTheme.warningAmber, size: 19),
                                  const SizedBox(width: 8),
                                  Text(
                                    lesson.exampleTitle,
                                    style: const TextStyle(
                                      color: AppTheme.warningAmber,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                lesson.exampleText,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 13.5,
                                  fontStyle: FontStyle.italic,
                                  height: 1.42,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Warning Signs
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Common Warning Signs',
                                style: TextStyle(
                                  color: AppTheme.deepBlue,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ...lesson.redFlags.map(
                                (flag) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.only(top: 2),
                                        child: Icon(
                                          Icons.warning_amber_rounded,
                                          color: AppTheme.dangerRed,
                                          size: 17,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          flag,
                                          style: const TextStyle(
                                            color: AppTheme.textSecondary,
                                            fontSize: 13.5,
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
                      const SizedBox(height: 12),

                      // Protection Tip
                      Card(
                        color: AppTheme.softBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(color: AppTheme.lightBlueBorder),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.shield_rounded,
                                  color: AppTheme.primaryBlue, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'How to Stay Safe',
                                      style: TextStyle(
                                        color: AppTheme.deepBlue,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      lesson.protectionTip,
                                      style: const TextStyle(
                                        color: AppTheme.deepBlue,
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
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

            // Bottom Navigation Buttons
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceWhite,
                border: Border(top: BorderSide(color: AppTheme.borderLight)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isFirst ? null : () => _goTo(_currentIndex - 1),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (isLast) {
                          _completedIds.add(lesson.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Great job! You completed all 6 phishing lessons.'),
                            ),
                          );
                          Navigator.of(context).pop();
                        } else {
                          _goTo(_currentIndex + 1);
                        }
                      },
                      icon: Icon(
                        isLast ? Icons.check_circle_rounded : Icons.arrow_forward_rounded,
                        size: 18,
                      ),
                      label: Text(isLast ? 'Finish' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
