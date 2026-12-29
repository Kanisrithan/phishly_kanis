import 'package:flutter_test/flutter_test.dart';
import 'package:phishly/models/detection_models.dart';
import 'package:phishly/services/auth_service.dart';
import 'package:phishly/services/phishing_analyzer_service.dart';

void main() {
  final analyzer = PhishingAnalyzerService.instance;

  group('PhishingAnalyzerService - URL Analysis', () {
    test('detects high-risk phishing URL with HTTP, subdomain, and .xyz TLD', () {
      final result = analyzer.analyzeUrl(
        'http://paypal.secure-login-verify.xyz/signin',
      );
      expect(result.riskLevel, RiskLevel.high);
      expect(result.riskScore, greaterThanOrEqualTo(60));
      expect(result.warningSigns, isNotEmpty);
    });

    test('detects raw IP address URL', () {
      final result = analyzer.analyzeUrl('http://192.168.1.45/bank-login');
      expect(result.warningSigns.any((w) => w.title.contains('IP address')), isTrue);
      expect(result.riskScore, greaterThanOrEqualTo(50));
    });

    test('detects @ redirect symbol trick', () {
      final result = analyzer.analyzeUrl('https://google.com@evil-login.xyz/auth');
      expect(result.warningSigns.any((w) => w.title.contains('@')), isTrue);
    });

    test('detects lookalike typosquatting domain', () {
      final result = analyzer.analyzeUrl('https://paypa1.com/login');
      expect(
        result.warningSigns.any((w) => w.category == 'Spelling'),
        isTrue,
      );
    });

    test('rates legitimate HTTPS site as low risk', () {
      final result = analyzer.analyzeUrl('https://www.wikipedia.org/wiki/Phishing');
      expect(result.riskLevel, RiskLevel.low);
      expect(result.riskScore, lessThan(25));
    });
  });

  group('PhishingAnalyzerService - Email Analysis', () {
    test('flags urgent bank email from free domain asking for OTP', () {
      final result = analyzer.analyzeEmail(
        sender: 'bank-support-alert@gmail.com',
        body:
            'Dear Customer, URGENT: Your account is suspended! Share your password and OTP at http://secure-bank.xyz/verify',
      );
      expect(result.riskLevel, RiskLevel.high);
      expect(result.warningSigns.length, greaterThanOrEqualTo(3));
    });

    test('rates normal work email as low risk', () {
      final result = analyzer.analyzeEmail(
        sender: 'manager@company.com',
        body: 'Hi team, please bring your updated slides to Thursday’s review meeting.',
      );
      expect(result.riskLevel, RiskLevel.low);
    });
  });

  group('PhishingAnalyzerService - SMS Analysis', () {
    test('flags prize scam SMS with shortened URL and OTP request', () {
      final result = analyzer.analyzeSms(
        sender: '+15550198842',
        message:
            'Congratulations! You won a prize. Claim today only with your OTP at https://bit.ly/claim-now',
      );
      expect(result.riskLevel, RiskLevel.high);
    });

    test('rates casual personal SMS as low risk', () {
      final result = analyzer.analyzeSms(
        sender: 'Mom',
        message: 'Dinner is ready at 7:30 PM tonight.',
      );
      expect(result.riskLevel, RiskLevel.low);
    });
  });

  group('AuthService - Validation & Roles', () {
    test('validates email format correctly', () {
      expect(AuthService.instance.validateEmail(''), isNotNull);
      expect(AuthService.instance.validateEmail('invalid-email'), isNotNull);
      expect(AuthService.instance.validateEmail('user@example.com'), isNull);
    });

    test('validates password length and match', () {
      expect(AuthService.instance.validatePassword('123'), isNotNull);
      expect(AuthService.instance.validatePassword('secret123'), isNull);
      expect(
        AuthService.instance.validateConfirmPassword('abc', 'xyz'),
        isNotNull,
      );
      expect(
        AuthService.instance.validateConfirmPassword('abc123', 'abc123'),
        isNull,
      );
    });

    test('seeded admin account grants admin role', () async {
      final res = await AuthService.instance.login(
        email: 'admin@phishly.app',
        password: 'Admin123!',
      );
      expect(res.success, isTrue);
      expect(res.user?.isAdmin, isTrue);
      AuthService.instance.logout();
    });
  });
}
