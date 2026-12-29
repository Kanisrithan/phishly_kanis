import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/detection_models.dart';
import '../themes/app_theme.dart';

/// Professional detection result screen displaying Low Risk, Suspicious, or
/// High Risk with a visual risk indicator, warning signs, explanation, and
/// recommended safety actions.
class DetectionResultScreen extends StatelessWidget {
  const DetectionResultScreen({
    super.key,
    required this.result,
  });

  final DetectionResult result;

  void _copySummary(BuildContext context) {
    final buffer = StringBuffer()
      ..writeln('Phishly ${result.sourceType.title}')
      ..writeln('Risk Level: ${result.riskLevel.label} (${result.riskScore}/100)')
      ..writeln('Summary: ${result.summary}')
      ..writeln('Warnings Found: ${result.warningSigns.length}');
    for (final w in result.warningSigns) {
      buffer.writeln('- [${w.severity.label}] ${w.title}: ${w.description}');
    }
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Analysis summary copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = result.riskLevel;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('${result.sourceType.title} Result'),
        actions: [
          IconButton(
            tooltip: 'Copy summary',
            onPressed: () => _copySummary(context),
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Risk Hero Card
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: level.backgroundColor,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: level.borderColor, width: 1.5),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(level.icon, color: level.color, size: 28),
                        const SizedBox(width: 8),
                        Text(
                          level.label,
                          style: TextStyle(
                            color: level.color,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: 122,
                      height: 122,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: result.riskScore / 100),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeOutCubic,
                            builder: (_, value, __) => CircularProgressIndicator(
                              value: value,
                              strokeWidth: 11,
                              strokeCap: StrokeCap.round,
                              backgroundColor: Colors.white.withValues(alpha: 0.75),
                              valueColor: AlwaysStoppedAnimation<Color>(level.color),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${result.riskScore}',
                                style: TextStyle(
                                  color: level.color,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  height: 1.0,
                                ),
                              ),
                              Text(
                                'OUT OF 100',
                                style: TextStyle(
                                  color: level.color.withValues(alpha: 0.8),
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      result.summary,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: level.color,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Non-clickable Analyzed Content Preview
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.shield_outlined,
                              color: AppTheme.primaryBlue, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Analyzed Input (Safe Preview)',
                            style: TextStyle(
                              color: AppTheme.deepBlue,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.backgroundLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: SelectableText(
                          result.inputPreview,
                          maxLines: 5,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Links are intentionally disabled and never opened automatically.',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Explanation Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Explanation',
                        style: TextStyle(
                          color: AppTheme.deepBlue,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        result.explanation,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Detected Warning Signs
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Detected Warning Signs',
                    style: TextStyle(
                      color: AppTheme.deepBlue,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.softBlue,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${result.warningSigns.length} found',
                      style: const TextStyle(
                        color: AppTheme.primaryBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (result.warningSigns.isEmpty)
                Card(
                  color: AppTheme.successBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFA7F3D0)),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_rounded, color: AppTheme.successGreen),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'No major phishing warning signs were triggered by our offline checks.',
                            style: TextStyle(
                              color: AppTheme.successGreen,
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...result.warningSigns.map(
                  (warning) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    warning.title,
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: warning.severity.backgroundColor,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    warning.severity.label,
                                    style: TextStyle(
                                      color: warning.severity.color,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              warning.description,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Category: ${warning.category}',
                              style: const TextStyle(
                                color: AppTheme.primaryBlue,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 18),

              // Recommended Safety Actions
              const Text(
                'Recommended Safety Actions',
                style: TextStyle(
                  color: AppTheme.deepBlue,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                color: AppTheme.softBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: AppTheme.lightBlueBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: result.safetyActions
                        .map(
                          (action) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_outline_rounded,
                                    color: AppTheme.primaryBlue,
                                    size: 19,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    action,
                                    style: const TextStyle(
                                      color: AppTheme.deepBlue,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      height: 1.4,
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
              const SizedBox(height: 22),

              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Scan Another Item'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _copySummary(context),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Summary'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
