import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/awareness_models.dart';
import '../themes/app_theme.dart';

/// Step-by-step Cybercrime Reporting Guide for India featuring the 1930
/// financial cyber fraud helpline and the National Cyber Crime Reporting Portal.
class CybercrimeReportingScreen extends StatelessWidget {
  const CybercrimeReportingScreen({super.key});

  static const String _helplineNumber = '1930';
  static const String _portalUrl = 'https://cybercrime.gov.in';

  static const List<ReportingStep> _steps = [
    ReportingStep(
      number: 1,
      title: 'Stay Calm & Stop Further Interaction',
      description:
          'Do not reply to the scammer, do not share any more OTPs, and do not click additional links. If malware downloaded, disconnect from the internet.',
      icon: Icons.pan_tool_outlined,
    ),
    ReportingStep(
      number: 2,
      title: 'Call 1930 Immediately (Financial Fraud)',
      description:
          'If money was deducted or you shared bank/UPI details, dial 1930 right away. Fast reporting helps authorities alert banks and freeze stolen funds.',
      icon: Icons.call_rounded,
    ),
    ReportingStep(
      number: 3,
      title: 'Contact Your Bank or Payment App',
      description:
          'Use the official helpline inside your banking app or on the back of your card to block cards, freeze compromised accounts, and raise a dispute.',
      icon: Icons.account_balance_outlined,
    ),
    ReportingStep(
      number: 4,
      title: 'Save Clear Digital Evidence',
      description:
          'Take screenshots of the SMS, email, caller number, suspicious URL, and transaction reference IDs (UTR / UPI reference number) with timestamps.',
      icon: Icons.screenshot_outlined,
    ),
    ReportingStep(
      number: 5,
      title: 'File a Complaint on cybercrime.gov.in',
      description:
          'Submit an official report on the National Cyber Crime Reporting Portal under "Report Cyber Crime" and save your acknowledgement number to track status.',
      icon: Icons.description_outlined,
    ),
    ReportingStep(
      number: 6,
      title: 'Secure Your Accounts',
      description:
          'Change passwords on affected email, banking, and social accounts from a safe device, and turn on two-factor authentication (2FA).',
      icon: Icons.lock_outline_rounded,
    ),
  ];

  static const List<String> _evidenceChecklist = [
    'Date, time, and approximate amount involved (if financial fraud)',
    'Bank statement screenshot or transaction / UTR / UPI reference ID',
    'Screenshots of phishing SMS, email, WhatsApp chat, or fake website URL',
    'Scammer phone number, email address, or UPI ID / bank account details',
    'Government ID proof (kept ready when completing the official portal form)',
  ];

  void _copy(BuildContext context, String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied: $value')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Cybercrime Reporting')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // 1930 Helpline Card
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
                  const Row(
                    children: [
                      Icon(Icons.emergency_rounded, color: Colors.white, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Financial Cyber Fraud Helpline',
                        style: TextStyle(
                          color: Color(0xFFDBEAFE),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        _helplineNumber,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Dial immediately to report online banking, UPI, or card fraud in India.',
                          style: TextStyle(
                            color: Color(0xFFEFF6FF),
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          _copy(context, _helplineNumber, 'Helpline number'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.deepBlue,
                        minimumSize: const Size(double.infinity, 46),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy 1930 Helpline'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Official Portal Card
            Card(
              color: AppTheme.softBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: AppTheme.lightBlueBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.public_rounded, color: AppTheme.primaryBlue),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'National Cyber Crime Reporting Portal',
                            style: TextStyle(
                              color: AppTheme.deepBlue,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Official Government of India portal (Ministry of Home Affairs) to lodge online complaints for phishing, identity theft, and cyber fraud.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceWhite,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.lightBlueBorder),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: SelectableText(
                              _portalUrl,
                              style: TextStyle(
                                color: AppTheme.primaryBlue,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Copy portal URL',
                            onPressed: () =>
                                _copy(context, _portalUrl, 'Official portal URL'),
                            icon: const Icon(Icons.copy_rounded,
                                color: AppTheme.primaryBlue, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            const Text(
              'Step-by-Step Reporting Guide',
              style: TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            ..._steps.map(
              (step) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 17,
                          backgroundColor: AppTheme.primaryBlue,
                          child: Text(
                            '${step.number}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.title,
                                style: const TextStyle(
                                  color: AppTheme.deepBlue,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                step.description,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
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
              ),
            ),

            const SizedBox(height: 16),
            const Text(
              'Evidence Checklist',
              style: TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: _evidenceChecklist
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.check_box_outlined,
                                  color: AppTheme.primaryBlue,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item,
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
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
