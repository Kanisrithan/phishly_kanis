import 'package:flutter/material.dart';
import '../models/quiz_simulation_models.dart';
import '../services/dashboard_service.dart';
import '../themes/app_theme.dart';

/// Interactive 20-question cybersecurity & phishing quiz.
/// Displays questions one by one, tracks answers, calculates scores, and
/// displays detailed explanations for every question at the end.
class CyberQuizScreen extends StatefulWidget {
  const CyberQuizScreen({super.key});

  @override
  State<CyberQuizScreen> createState() => _CyberQuizScreenState();
}

class _CyberQuizScreenState extends State<CyberQuizScreen> {
  static const List<QuizQuestion> _questions = [
    QuizQuestion(
      category: 'Phishing Basics',
      question: 'What is the main goal of most phishing attacks?',
      options: [
        'To improve your internet speed',
        'To trick you into revealing passwords, OTPs, or money',
        'To install official software updates',
        'To organize your email inbox',
      ],
      correctIndex: 1,
      explanation:
          'Phishing uses deception to steal sensitive information such as login credentials, OTPs, or financial details.',
    ),
    QuizQuestion(
      category: 'URL Safety',
      question: 'Which part of "https://bank-alert.fake-login.xyz/signin" is the actual domain?',
      options: [
        'bank-alert',
        'fake-login.xyz',
        'signin',
        'https://',
      ],
      correctIndex: 1,
      explanation:
          'The true domain always sits right before the first single slash ("/"). Here, that is "fake-login.xyz".',
    ),
    QuizQuestion(
      category: 'HTTPS Myth',
      question: 'Does a padlock icon (HTTPS) guarantee a website is legitimate?',
      options: [
        'Yes, only verified banks can use HTTPS',
        'Yes, HTTPS stops all online scams',
        'No, phishing sites can also use HTTPS',
        'No, HTTPS only works on laptops',
      ],
      correctIndex: 2,
      explanation:
          'HTTPS only encrypts traffic between your browser and the site; attackers can obtain free HTTPS certificates too.',
    ),
    QuizQuestion(
      category: 'Smishing',
      question: 'What is "smishing"?',
      options: [
        'Phishing carried out through SMS text messages',
        'A secure mobile backup feature',
        'Software used to edit photos',
        'A strong type of Wi-Fi password',
      ],
      correctIndex: 0,
      explanation:
          'Smishing combines "SMS" and "phishing"—attackers send fake delivery, bank, or prize texts with malicious links.',
    ),
    QuizQuestion(
      category: 'Vishing',
      question: 'A caller claims to be from your bank and asks for the OTP you just received. What should you do?',
      options: [
        'Read the OTP quickly to protect your account',
        'Hang up and call the official bank number on your card',
        'Send the OTP by SMS instead',
        'Stay on the line and share your ATM PIN',
      ],
      correctIndex: 1,
      explanation:
          'Legitimate banks never ask for your OTP over a call. Always disconnect and verify using an official number.',
    ),
    QuizQuestion(
      category: 'Spear Phishing',
      question: 'How is spear phishing different from ordinary mass spam?',
      options: [
        'It only arrives on weekends',
        'It is personalized for a specific person or organization',
        'It never contains links or attachments',
        'It can only happen on public computers',
      ],
      correctIndex: 1,
      explanation:
          'Spear phishing uses researched personal details (like your name, role, or manager) to seem highly trustworthy.',
    ),
    QuizQuestion(
      category: 'Passwords',
      question: 'Which password habit provides the strongest protection?',
      options: [
        'Using the same simple password everywhere',
        'Using your date of birth so it is easy to remember',
        'Using a unique, long passphrase for each important account',
        'Writing your password in a public group chat',
      ],
      correctIndex: 2,
      explanation:
          'Unique, long passwords stop a single data breach from exposing all your other accounts.',
    ),
    QuizQuestion(
      category: '2FA',
      question: 'What does Two-Factor Authentication (2FA) add to your account?',
      options: [
        'A second password that is identical to the first',
        'An extra verification step beyond just your password',
        'Automatic removal of all spam emails',
        'Free mobile data while browsing',
      ],
      correctIndex: 1,
      explanation:
          '2FA requires a second factor (like an authenticator code or hardware key), blocking most stolen-password logins.',
    ),
    QuizQuestion(
      category: 'UPI & Payments',
      question: 'When is it necessary to enter your UPI PIN?',
      options: [
        'To receive a cashback refund from a stranger',
        'To accept money sent by a friend',
        'Only when sending money or checking your own balance',
        'Whenever someone asks via WhatsApp',
      ],
      correctIndex: 2,
      explanation:
          'You never need to enter your UPI PIN to receive money. Entering it authorizes money leaving your account.',
    ),
    QuizQuestion(
      category: 'Typosquatting',
      question: 'Which of these web addresses is a likely lookalike (typosquatting) scam?',
      options: [
        'https://www.google.com',
        'https://paypa1-verify.click/login',
        'https://www.microsoft.com',
        'https://www.wikipedia.org',
      ],
      correctIndex: 1,
      explanation:
          'Replacing the letter "l" with the digit "1" ("paypa1") paired with ".click" is a classic spoofing tactic.',
    ),
    QuizQuestion(
      category: 'Indian Cybercrime',
      question: 'Which helpline number should you call immediately in India for financial cyber fraud?',
      options: [
        '1930',
        '108',
        '102',
        '1999',
      ],
      correctIndex: 0,
      explanation:
          '1930 is India’s official National Financial Cyber Fraud Helpline to report and help freeze stolen funds quickly.',
    ),
    QuizQuestion(
      category: 'Reporting Portal',
      question: 'Which is India’s official portal for reporting cybercrime online?',
      options: [
        'https://free-cyber-help.xyz',
        'https://cybercrime.gov.in',
        'https://report-scam-now.top',
        'https://police-help.click',
      ],
      correctIndex: 1,
      explanation:
          'The National Cyber Crime Reporting Portal is hosted at https://cybercrime.gov.in under the Ministry of Home Affairs.',
    ),
    QuizQuestion(
      category: 'IT Act, 2000',
      question: 'Which section of the IT Act, 2000 covers cheating by personation using a computer resource?',
      options: [
        'Section 10',
        'Section 43',
        'Section 66D',
        'Section 100',
      ],
      correctIndex: 2,
      explanation:
          'Section 66D addresses cheating by impersonation using a computer, phone, or internet communication.',
    ),
    QuizQuestion(
      category: 'Evidence',
      question: 'Before blocking a scammer or deleting a phishing message, what should you save?',
      options: [
        'Nothing—delete it immediately',
        'Screenshots showing sender, URL, timestamps, and transaction IDs',
        'Only a verbal memory of what happened',
        'A photo of your own ATM PIN',
      ],
      correctIndex: 1,
      explanation:
          'Preserved screenshots and transaction reference IDs help banks and cybercrime investigators trace the fraud.',
    ),
    QuizQuestion(
      category: 'Remote Apps',
      question: 'A caller asks you to install a screen-sharing app to "fix a KYC problem." What is the risk?',
      options: [
        'They can view your screen, OTPs, and banking apps in real time',
        'It makes your battery last longer',
        'It permanently blocks spam calls',
        'There is no risk as long as you stay quiet',
      ],
      correctIndex: 0,
      explanation:
          'Remote-access apps let scammers watch your OTPs and take control of banking or payment apps.',
    ),
    QuizQuestion(
      category: 'Public Wi-Fi',
      question: 'Why should you avoid online banking on unsecured public Wi-Fi?',
      options: [
        'It drains your SIM card balance',
        'Attackers on the same network may intercept unencrypted traffic',
        'Public Wi-Fi always blocks HTTPS sites',
        'Banks delete your account on Wi-Fi',
      ],
      correctIndex: 1,
      explanation:
          'Open public Wi-Fi networks carry higher interception risks; use mobile data or a trusted network for banking.',
    ),
    QuizQuestion(
      category: 'QR Code Scams',
      question: 'What should you do before opening a link from a QR code sticker in a public place?',
      options: [
        'Scan and immediately enter your password',
        'Preview the URL shown by your camera to check if it looks legitimate',
        'Share the QR code with friends first',
        'Disable your phone lock screen',
      ],
      correctIndex: 1,
      explanation:
          'Attackers sometimes paste fake QR stickers over real ones. Always inspect the previewed URL first.',
    ),
    QuizQuestion(
      category: 'Identity Theft',
      question: 'Which practice helps reduce the risk of identity theft?',
      options: [
        'Uploading ID proofs to unknown WhatsApp groups',
        'Sharing copies of PAN/Aadhaar only on verified official portals',
        'Posting boarding passes with barcodes publicly online',
        'Using the same PIN for your phone and bank card',
      ],
      correctIndex: 1,
      explanation:
          'Limiting who receives your identity documents helps prevent scammers from opening fake accounts in your name.',
    ),
    QuizQuestion(
      category: 'Social Engineering',
      question: 'Why do scammers use phrases like "Final Warning" or "Expires in 1 Hour"?',
      options: [
        'To give you helpful customer service reminders',
        'To trigger panic so you act before verifying carefully',
        'Because email servers delete messages after 1 hour',
        'To reduce the size of the email',
      ],
      correctIndex: 1,
      explanation:
          'Urgency and fear are deliberate social-engineering tactics meant to bypass your normal caution.',
    ),
    QuizQuestion(
      category: 'Incident Response',
      question: 'If you accidentally entered your password on a phishing site, what is the best FIRST step?',
      options: [
        'Ignore it and hope nothing happens',
        'Change your password immediately on the real site and enable 2FA',
        'Email the attacker asking them to forget your password',
        'Turn off your phone for a week',
      ],
      correctIndex: 1,
      explanation:
          'Resetting your password immediately on the genuine website and enabling 2FA helps lock attackers out fast.',
    ),
  ];

  int _currentIndex = 0;
  final Map<int, int> _selectedAnswers = {};
  bool _finished = false;

  int get _score {
    var total = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_selectedAnswers[i] == _questions[i].correctIndex) total++;
    }
    return total;
  }

  void _selectOption(int optionIndex) {
    setState(() {
      _selectedAnswers[_currentIndex] = optionIndex;
    });
  }

  void _nextOrFinish() {
    if (_currentIndex < _questions.length - 1) {
      setState(() => _currentIndex++);
    } else {
      final finalScore = _score;
      DashboardService.instance.recordQuizAttempt(
        score: finalScore,
        totalQuestions: _questions.length,
      );
      setState(() => _finished = true);
    }
  }

  void _restartQuiz() {
    setState(() {
      _currentIndex = 0;
      _selectedAnswers.clear();
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return _buildResultView();
    }

    final question = _questions[_currentIndex];
    final selected = _selectedAnswers[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;
    final isLast = _currentIndex == _questions.length - 1;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Cybersecurity Quiz'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_currentIndex + 1}/${_questions.length}',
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppTheme.lightBlueBorder.withValues(alpha: 0.45),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.softBlue,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppTheme.lightBlueBorder),
                        ),
                        child: Text(
                          question.category,
                          style: const TextStyle(
                            color: AppTheme.primaryBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      question.question,
                      style: const TextStyle(
                        color: AppTheme.deepBlue,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...List.generate(question.options.length, (idx) {
                      final isSelected = selected == idx;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: Material(
                          color: isSelected ? AppTheme.softBlue : AppTheme.surfaceWhite,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: () => _selectOption(idx),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primaryBlue
                                      : AppTheme.borderLight,
                                  width: isSelected ? 1.8 : 1.2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: isSelected
                                        ? AppTheme.primaryBlue
                                        : AppTheme.backgroundLight,
                                    child: Text(
                                      String.fromCharCode(65 + idx),
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : AppTheme.textSecondary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      question.options[idx],
                                      style: TextStyle(
                                        color: isSelected
                                            ? AppTheme.deepBlue
                                            : AppTheme.textPrimary,
                                        fontSize: 14.5,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceWhite,
                border: Border(top: BorderSide(color: AppTheme.borderLight)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _currentIndex == 0
                          ? null
                          : () => setState(() => _currentIndex--),
                      child: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: selected == null ? null : _nextOrFinish,
                      child: Text(isLast ? 'Submit Quiz' : 'Next'),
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

  Widget _buildResultView() {
    final score = _score;
    final total = _questions.length;
    final pct = ((score / total) * 100).round();
    final passed = pct >= 60;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Quiz Results & Explanations')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: passed
                      ? [AppTheme.deepBlue, AppTheme.primaryBlue]
                      : [AppTheme.warningAmber, const Color(0xFFB45309)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  Icon(
                    passed ? Icons.emoji_events_rounded : Icons.refresh_rounded,
                    color: Colors.white,
                    size: 46,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$score / $total ($pct%)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    pct >= 85
                        ? 'Outstanding cyber awareness!'
                        : pct >= 60
                            ? 'Great job! Review the explanations below to aim for 100%.'
                            : 'Good practice! Review the explanations and try again.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFEFF6FF),
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _restartQuiz,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Retake 20-Question Quiz'),
            ),
            const SizedBox(height: 22),
            const Text(
              'Answer Review & Explanations',
              style: TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(_questions.length, (i) {
              final q = _questions[i];
              final userIdx = _selectedAnswers[i];
              final isCorrect = userIdx == q.correctIndex;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isCorrect
                          ? const Color(0xFFA7F3D0)
                          : const Color(0xFFFECACA),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isCorrect
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              color: isCorrect
                                  ? AppTheme.successGreen
                                  : AppTheme.dangerRed,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Q${i + 1}. ${q.question}',
                                style: const TextStyle(
                                  color: AppTheme.deepBlue,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (!isCorrect && userIdx != null)
                          Text(
                            'Your answer: ${q.options[userIdx]}',
                            style: const TextStyle(
                              color: AppTheme.dangerRed,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        Text(
                          'Correct answer: ${q.options[q.correctIndex]}',
                          style: const TextStyle(
                            color: AppTheme.successGreen,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          q.explanation,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12.5,
                            height: 1.38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
