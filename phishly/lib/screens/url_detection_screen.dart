import 'package:flutter/material.dart';
import '../models/detection_models.dart';
import '../services/dashboard_service.dart';
import '../services/phishing_analyzer_service.dart';
import '../themes/app_theme.dart';
import 'detection_result_screen.dart';

/// Screen where users can enter a suspicious website URL and analyze it safely.
class UrlDetectionScreen extends StatefulWidget {
  const UrlDetectionScreen({super.key});

  @override
  State<UrlDetectionScreen> createState() => _UrlDetectionScreenState();
}

class _UrlDetectionScreenState extends State<UrlDetectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();

  bool _isAnalyzing = false;
  DetectionResult? _latestResult;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _analyzeUrl() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isAnalyzing = true;
      _latestResult = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 900));
    final result = PhishingAnalyzerService.instance.analyzeUrl(_urlController.text);
    DashboardService.instance.incrementScans(
      label: 'URL Scan: ${_urlController.text.trim()}',
      resultSummary: '${result.riskLevel.label} (${result.riskScore}/100)',
    );

    if (!mounted) return;
    setState(() {
      _isAnalyzing = false;
      _latestResult = result;
    });
  }

  void _openFullResult(DetectionResult result) {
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
      appBar: AppBar(title: const Text('URL Detection')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.softBlue,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.lightBlueBorder),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: AppTheme.primaryBlue, size: 22),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Safe Mode: Phishly checks URL patterns offline and never opens suspicious websites automatically.',
                        style: TextStyle(
                          color: AppTheme.deepBlue,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Input Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Check a Suspicious Website URL',
                          style: TextStyle(
                            color: AppTheme.deepBlue,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Checks HTTPS usage, lookalike spellings, misleading subdomains, IP links, and risky patterns.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _urlController,
                          keyboardType: TextInputType.url,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _isAnalyzing ? null : _analyzeUrl(),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Please enter a website URL to analyze';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'Website URL',
                            hintText: 'https://example.com/login',
                            prefixIcon: const Icon(Icons.link_rounded, color: AppTheme.primaryBlue),
                            suffixIcon: _urlController.text.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Clear URL',
                                    onPressed: () {
                                      _urlController.clear();
                                      setState(() => _latestResult = null);
                                    },
                                    icon: const Icon(Icons.clear_rounded),
                                  )
                                : null,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Try an example:',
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
                              label: const Text('Phishing URL'),
                              backgroundColor: AppTheme.softBlue,
                              side: const BorderSide(color: AppTheme.lightBlueBorder),
                              onPressed: () => setState(() {
                                _urlController.text =
                                    'http://paypal.secure-login-verify.xyz/signin';
                              }),
                            ),
                            ActionChip(
                              label: const Text('Typosquatting'),
                              backgroundColor: AppTheme.softBlue,
                              side: const BorderSide(color: AppTheme.lightBlueBorder),
                              onPressed: () => setState(() {
                                _urlController.text = 'https://paypa1-support.click/verify';
                              }),
                            ),
                            ActionChip(
                              label: const Text('Safe URL'),
                              backgroundColor: AppTheme.softBlue,
                              side: const BorderSide(color: AppTheme.lightBlueBorder),
                              onPressed: () => setState(() {
                                _urlController.text = 'https://www.wikipedia.org/wiki/Phishing';
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: _isAnalyzing ? null : _analyzeUrl,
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
                          label: Text(_isAnalyzing ? 'Analyzing URL…' : 'Analyze URL'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Loading Animation
              if (_isAnalyzing)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                    child: Column(
                      children: [
                        const CircularProgressIndicator(color: AppTheme.primaryBlue),
                        const SizedBox(height: 14),
                        const Text(
                          'Inspecting URL structure safely…',
                          style: TextStyle(
                            color: AppTheme.deepBlue,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Checking protocol, domain spelling, subdomains, and patterns.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.textSecondary.withValues(alpha: 0.9),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Clear Result Section
              if (_latestResult != null && !_isAnalyzing)
                _QuickResultCard(
                  result: _latestResult!,
                  onViewDetails: () => _openFullResult(_latestResult!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickResultCard extends StatelessWidget {
  const _QuickResultCard({
    required this.result,
    required this.onViewDetails,
  });

  final DetectionResult result;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final level = result.riskLevel;

    return Card(
      color: level.backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: level.borderColor, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(level.icon, color: level.color, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    level.label,
                    style: TextStyle(
                      color: level.color,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Score: ${result.riskScore}/100',
                    style: TextStyle(
                      color: level.color,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              result.summary,
              style: TextStyle(
                color: level.color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Warning signs detected: ${result.warningSigns.length}',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onViewDetails,
              style: ElevatedButton.styleFrom(backgroundColor: level.color),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('View Full Report'),
            ),
          ],
        ),
      ),
    );
  }
}
