import 'package:flutter/material.dart';
import '../models/detection_models.dart';
import '../services/dashboard_service.dart';
import '../services/phishing_analyzer_service.dart';
import '../themes/app_theme.dart';
import 'detection_result_screen.dart';

/// Email phishing analysis screen checking sender details, urgency,
/// confidential information requests, and embedded suspicious links.
class EmailDetectionScreen extends StatefulWidget {
  const EmailDetectionScreen({super.key});

  @override
  State<EmailDetectionScreen> createState() => _EmailDetectionScreenState();
}

class _EmailDetectionScreenState extends State<EmailDetectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _senderController = TextEditingController();
  final _bodyController = TextEditingController();

  bool _isAnalyzing = false;

  @override
  void dispose() {
    _senderController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _analyzeEmail() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isAnalyzing = true);
    await Future<void>.delayed(const Duration(milliseconds: 850));

    final result = PhishingAnalyzerService.instance.analyzeEmail(
      sender: _senderController.text,
      body: _bodyController.text,
    );
    DashboardService.instance.incrementScans(
      label: 'Email Scan${_senderController.text.trim().isNotEmpty ? ': ${_senderController.text.trim()}' : ''}',
      resultSummary: '${result.riskLevel.label} (${result.riskScore}/100)',
    );

    if (!mounted) return;
    setState(() => _isAnalyzing = false);

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetectionResultScreen(result: result),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Email Phishing Detection')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.mark_email_read_outlined,
                            color: AppTheme.primaryBlue, size: 24),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Analyze Suspicious Email',
                            style: TextStyle(
                              color: AppTheme.deepBlue,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Paste the sender address and email content to inspect for urgency, credential requests, and risky links.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13.5,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _senderController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Sender Email (Optional)',
                        hintText: 'e.g., bank-support-alert@gmail.com',
                        prefixIcon: Icon(Icons.person_search_outlined,
                            color: AppTheme.primaryBlue),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _bodyController,
                      maxLines: 7,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Please paste the email content to analyze';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Email Content',
                        hintText: 'Paste the suspicious email message here...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Try a sample email:',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ActionChip(
                          label: const Text('Phishing Email'),
                          backgroundColor: AppTheme.softBlue,
                          side: const BorderSide(color: AppTheme.lightBlueBorder),
                          onPressed: () {
                            _senderController.text = 'security-bank-verify@gmail.com';
                            _bodyController.text =
                                'Dear Customer,\nURGENT: Your account has been suspended due to unusual login activity!! Verify your password and OTP within 24 hours at http://secure-bank-login.xyz/verify to prevent permanent closure.';
                          },
                        ),
                        ActionChip(
                          label: const Text('Safe Email'),
                          backgroundColor: AppTheme.softBlue,
                          side: const BorderSide(color: AppTheme.lightBlueBorder),
                          onPressed: () {
                            _senderController.text = 'team@company.com';
                            _bodyController.text =
                                'Hi Priya, just a friendly reminder that our project sync is on Thursday at 2:00 PM in Meeting Room B. Let me know if you need anything before then.';
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _isAnalyzing ? null : _analyzeEmail,
                      icon: _isAnalyzing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.security_rounded),
                      label: Text(_isAnalyzing ? 'Analyzing Email…' : 'Analyze Email'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
