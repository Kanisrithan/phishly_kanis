import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

/// Overall phishing risk classification.
enum RiskLevel { low, suspicious, high }

extension RiskLevelInfo on RiskLevel {
  String get label {
    switch (this) {
      case RiskLevel.low:
        return 'Low Risk';
      case RiskLevel.suspicious:
        return 'Suspicious';
      case RiskLevel.high:
        return 'High Risk';
    }
  }

  Color get color {
    switch (this) {
      case RiskLevel.low:
        return AppTheme.successGreen;
      case RiskLevel.suspicious:
        return AppTheme.warningAmber;
      case RiskLevel.high:
        return AppTheme.dangerRed;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case RiskLevel.low:
        return AppTheme.successBg;
      case RiskLevel.suspicious:
        return AppTheme.warningBg;
      case RiskLevel.high:
        return AppTheme.dangerBg;
    }
  }

  Color get borderColor {
    switch (this) {
      case RiskLevel.low:
        return const Color(0xFFA7F3D0);
      case RiskLevel.suspicious:
        return const Color(0xFFFDE68A);
      case RiskLevel.high:
        return const Color(0xFFFECACA);
    }
  }

  IconData get icon {
    switch (this) {
      case RiskLevel.low:
        return Icons.verified_user_rounded;
      case RiskLevel.suspicious:
        return Icons.warning_amber_rounded;
      case RiskLevel.high:
        return Icons.gpp_bad_rounded;
    }
  }
}

/// Severity of an individual detected phishing indicator.
enum WarningSeverity { low, medium, high }

extension WarningSeverityInfo on WarningSeverity {
  String get label {
    switch (this) {
      case WarningSeverity.low:
        return 'Low';
      case WarningSeverity.medium:
        return 'Medium';
      case WarningSeverity.high:
        return 'High';
    }
  }

  Color get color {
    switch (this) {
      case WarningSeverity.low:
        return AppTheme.primaryBlue;
      case WarningSeverity.medium:
        return AppTheme.warningAmber;
      case WarningSeverity.high:
        return AppTheme.dangerRed;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case WarningSeverity.low:
        return AppTheme.softBlue;
      case WarningSeverity.medium:
        return AppTheme.warningBg;
      case WarningSeverity.high:
        return AppTheme.dangerBg;
    }
  }
}

/// Represents a single red flag found during URL, email, or SMS analysis.
class WarningSign {
  const WarningSign({
    required this.title,
    required this.description,
    required this.severity,
    this.category = 'General',
  });

  final String title;
  final String description;
  final WarningSeverity severity;
  final String category;
}

/// Type of input that was analyzed.
enum AnalysisSourceType { url, email, sms }

extension AnalysisSourceTypeInfo on AnalysisSourceType {
  String get title {
    switch (this) {
      case AnalysisSourceType.url:
        return 'URL Analysis';
      case AnalysisSourceType.email:
        return 'Email Analysis';
      case AnalysisSourceType.sms:
        return 'SMS Analysis';
    }
  }
}

/// Unified result object returned by [PhishingAnalyzerService].
class DetectionResult {
  const DetectionResult({
    required this.sourceType,
    required this.inputPreview,
    required this.riskScore,
    required this.riskLevel,
    required this.summary,
    required this.explanation,
    required this.warningSigns,
    required this.safetyActions,
    required this.analyzedAt,
  });

  final AnalysisSourceType sourceType;
  final String inputPreview;

  /// Score from 0 (safest) to 100 (highest phishing risk).
  final int riskScore;
  final RiskLevel riskLevel;
  final String summary;
  final String explanation;
  final List<WarningSign> warningSigns;
  final List<String> safetyActions;
  final DateTime analyzedAt;
}
