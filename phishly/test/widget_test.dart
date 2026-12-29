import 'package:flutter_test/flutter_test.dart';
import 'package:phishly/main.dart';

void main() {
  testWidgets('Phishly splash screen displays brand name and tagline',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PhishlyApp());

    expect(find.text('Phishly'), findsOneWidget);
    expect(find.text('Phishing Detection & Legal Awareness'), findsOneWidget);

    // Advance past splash timer so test ends cleanly with no pending timers.
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
