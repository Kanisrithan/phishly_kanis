import 'package:flutter/material.dart';
import '../models/detection_models.dart';
import '../services/dashboard_service.dart';
import '../services/phishing_analyzer_service.dart';
import '../themes/app_theme.dart';
import 'detection_result_screen.dart';

/// SMS phishing (smishing) analysis screen checking links, fake offers,
/// impersonation, and requests for personal information.
class SmsDetectionScreen extends StatefulWidget {
  const SmsDetectionScreen({super.key});

  @override
  State<SmsDetectionScreen> createState() => _SmsDetectionScreenState();
}

class _SmsDetectionScreenState extends State<SmsDetectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _senderController = TextEditingController();
  final _messageController = TextEditingController();

  bool _isAnalyzing = false;

  @override
  void dispose() {
    _senderController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _analyzeSms() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isAnalyzing = true);
    await Future<void>.delayed(const Duration(milliseconds: 850));

    final result = PhishingAnalyzerService.instance.analyzeSms(
      sender: _senderController.text,
      message: _messageController.text,
    );
    DashboardService.instance.incrementScans(
      label: 'SMS Scan${_senderController.text.trim().isNotEmpty ? ': ${_senderController.text.trim()}' : ''}',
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
      appBar: AppBar(title: const Text('SMS Phishing Detection')),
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
                        Icon(Icons.sms_outlined, color: AppTheme.primaryBlue, size: 24),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Analyze Suspicious SMS',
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
                      'Check text messages for shortened scam links, fake offers, bank or courier impersonation, and OTP/KYC requests.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13.5,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _senderController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Sender Number / ID (Optional)',
                        hintText: 'e.g., +15550192834 or BANK-ALERT',
                        prefixIcon:
                            Icon(Icons.phone_android_rounded, color: AppTheme.primaryBlue),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _messageController,
                      maxLines: 6,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Please paste the SMS message to analyze';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'SMS Message',
                        hintText: 'Paste the suspicious text message here...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Try a sample SMS:',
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
                          label: const Text('Fake Prize SMS'),
                          backgroundColor: AppTheme.softBlue,
                          side: const BorderSide(color: AppTheme.lightBlueBorder),
                          onPressed: () {
                            _senderController.text = '+15550198842';
                            _messageController.text =
                                'Congratulations! You won a \$1,000 gift card! Claim your prize today only by sharing your OTP and card details at https://bit.ly/claim-now';
                          },
                        ),
                        ActionChip(
                          label: const Text('Courier Scam'),
                          backgroundColor: AppTheme.softBlue,
                          side: const BorderSide(color: AppTheme.lightBlueBorder),
                          onPressed: () {
                            _senderController.text = '+15550142290';
                            _messageController.text =
                                'URGENT: Your DHL parcel is held at customs. Pay small fee within 24 hours at http://dhl-parcel-pay.top/update';
                          },
                        ),
                        ActionChip(
                          label: const Text('Safe SMS'),
                          backgroundColor: AppTheme.softBlue,
                          side: const BorderSide(color: AppTheme.lightBlueBorder),
                          onPressed: () {
                            _senderController.text = 'Mom';
                            _messageController.text =
                                'Hey, dinner is ready around 7:30 PM tonight. Let me know when you are on your way!';
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _isAnalyzing ? null : _analyzeSms,
                      icon: _isAnalyzing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.radar_rounded),
                      label: Text(_isAnalyzing ? 'Analyzing SMS…' : 'Analyze SMS'),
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
