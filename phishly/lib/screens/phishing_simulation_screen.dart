import 'package:flutter/material.dart';
import '../models/quiz_simulation_models.dart';
import '../services/dashboard_service.dart';
import '../themes/app_theme.dart';

/// Educational phishing awareness simulation using fictional email and SMS
/// examples. Users tap clues to identify suspicious signs and receive immediate
/// explanations. Never collects real credentials.
class PhishingSimulationScreen extends StatefulWidget {
  const PhishingSimulationScreen({super.key});

  @override
  State<PhishingSimulationScreen> createState() =>
      _PhishingSimulationScreenState();
}

class _PhishingSimulationScreenState extends State<PhishingSimulationScreen> {
  static const List<SimulationScenario> _scenarios = [
    SimulationScenario(
      id: 'sim-email-bank',
      channel: 'Email',
      title: 'Fictional Bank Alert Email',
      sender: 'secure-alerts@example-bank-help.xyz',
      subject: 'URGENT: Account Suspended in 24 Hours!',
      body:
          'Dear Customer,\nWe noticed unusual login activity. Please verify your password and OTP immediately at http://bank-verify-demo.xyz/login so we do not permanently close your account.\n\nThank you,\nSecurity Team',
      clues: [
        SimulationClue(
          id: 'c1',
          label: 'Sender uses ".xyz" domain',
          isSuspicious: true,
          explanation:
              'Correct! Real banks do not send urgent security alerts from disposable ".xyz" domains.',
        ),
        SimulationClue(
          id: 'c2',
          label: 'Threatens suspension in 24 hours',
          isSuspicious: true,
          explanation:
              'Correct! High-pressure deadlines push victims to click without checking carefully.',
        ),
        SimulationClue(
          id: 'c3',
          label: 'Asks for password and OTP',
          isSuspicious: true,
          explanation:
              'Correct! Banks never ask you to share your password or OTP through email links.',
        ),
        SimulationClue(
          id: 'c4',
          label: 'Ends with "Thank you, Security Team"',
          isSuspicious: false,
          explanation:
              'A polite closing alone is normal in emails; watch the sender, links, and urgency instead.',
        ),
      ],
    ),
    SimulationScenario(
      id: 'sim-sms-parcel',
      channel: 'SMS',
      title: 'Fictional Parcel Delivery SMS',
      sender: '+91-90000-00000 (Fictional Number)',
      subject: 'Delivery Fee Notice',
      body:
          'Your courier package is held at our warehouse. Pay ₹49 re-delivery fee today only at http://bit.ly/fake-parcel-demo or it will be returned immediately.',
      clues: [
        SimulationClue(
          id: 's1',
          label: 'Sent from an unknown mobile number',
          isSuspicious: true,
          explanation:
              'Correct! Official courier alerts normally come from registered sender IDs, not random personal numbers.',
        ),
        SimulationClue(
          id: 's2',
          label: 'Shortened "bit.ly" payment link',
          isSuspicious: true,
          explanation:
              'Correct! URL shorteners hide the true website destination and are heavily abused in SMS scams.',
        ),
        SimulationClue(
          id: 's3',
          label: 'Urgent "today only" small fee demand',
          isSuspicious: true,
          explanation:
              'Correct! Small fee requests lure people into entering card or UPI details on fake payment pages.',
        ),
        SimulationClue(
          id: 's4',
          label: 'Mentions the word "warehouse"',
          isSuspicious: false,
          explanation:
              'The word "warehouse" itself is harmless; focus on the sender number, link, and payment urgency.',
        ),
      ],
    ),
  ];

  int _scenarioIndex = 0;
  final Set<String> _selectedClueIds = {};
  final Set<String> _loggedScenarioIds = {};

  void _toggleClue(SimulationScenario scenario, SimulationClue clue) {
    setState(() {
      _selectedClueIds.add(clue.id);

      final suspiciousClues =
          scenario.clues.where((c) => c.isSuspicious).toList();
      final foundCount = suspiciousClues
          .where((c) => _selectedClueIds.contains(c.id))
          .length;

      if (foundCount == suspiciousClues.length &&
          !_loggedScenarioIds.contains(scenario.id)) {
        _loggedScenarioIds.add(scenario.id);
        DashboardService.instance.recordSimulationResult(
          scenarioTitle: scenario.title,
          found: foundCount,
          totalSuspicious: suspiciousClues.length,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scenario = _scenarios[_scenarioIndex];
    final suspiciousTotal =
        scenario.clues.where((c) => c.isSuspicious).length;
    final suspiciousFound = scenario.clues
        .where((c) => c.isSuspicious && _selectedClueIds.contains(c.id))
        .length;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Phishing Simulation')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            // Safe educational notice
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppTheme.softBlue,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.lightBlueBorder),
              ),
              child: const Row(
                children: [
                  Icon(Icons.school_outlined, color: AppTheme.primaryBlue, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Safe Training Mode: All messages below are fictional examples. No real credentials are ever collected.',
                      style: TextStyle(
                        color: AppTheme.deepBlue,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Scenario selector
            Row(
              children: List.generate(_scenarios.length, (idx) {
                final item = _scenarios[idx];
                final selected = idx == _scenarioIndex;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: idx == 0 ? 8 : 0),
                    child: ChoiceChip(
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(
                          '${item.channel} Scenario',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      selected: selected,
                      onSelected: (_) => setState(() => _scenarioIndex = idx),
                      selectedColor: AppTheme.primaryBlue,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.deepBlue,
                        fontWeight: FontWeight.w700,
                      ),
                      backgroundColor: AppTheme.surfaceWhite,
                      side: BorderSide(
                        color: selected
                            ? AppTheme.primaryBlue
                            : AppTheme.borderLight,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),

            // Fictional message preview card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          scenario.title,
                          style: const TextStyle(
                            color: AppTheme.deepBlue,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.softBlue,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$suspiciousFound/$suspiciousTotal spotted',
                            style: const TextStyle(
                              color: AppTheme.primaryBlue,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    Text(
                      'From: ${scenario.sender}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Subject: ${scenario.subject}',
                      style: const TextStyle(
                        color: AppTheme.deepBlue,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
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
                      child: Text(
                        scenario.body,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13.5,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            const Text(
              'Tap every clue to test your instincts:',
              style: TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),

            ...scenario.clues.map((clue) {
              final revealed = _selectedClueIds.contains(clue.id);
              final borderColor = !revealed
                  ? AppTheme.borderLight
                  : clue.isSuspicious
                      ? const Color(0xFFA7F3D0)
                      : const Color(0xFFFDE68A);
              final bgColor = !revealed
                  ? AppTheme.surfaceWhite
                  : clue.isSuspicious
                      ? AppTheme.successBg
                      : AppTheme.warningBg;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: bgColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: borderColor, width: 1.3),
                  ),
                  child: InkWell(
                    onTap: () => _toggleClue(scenario, clue),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                !revealed
                                    ? Icons.touch_app_outlined
                                    : clue.isSuspicious
                                        ? Icons.check_circle_rounded
                                        : Icons.info_outline_rounded,
                                color: !revealed
                                    ? AppTheme.primaryBlue
                                    : clue.isSuspicious
                                        ? AppTheme.successGreen
                                        : AppTheme.warningAmber,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  clue.label,
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (revealed) ...[
                            const SizedBox(height: 8),
                            Text(
                              clue.explanation,
                              style: TextStyle(
                                color: clue.isSuspicious
                                    ? AppTheme.successGreen
                                    : AppTheme.warningAmber,
                                fontSize: 12.8,
                                fontWeight: FontWeight.w600,
                                height: 1.38,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

            if (suspiciousFound == suspiciousTotal) ...[
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () {
                  if (_scenarioIndex < _scenarios.length - 1) {
                    setState(() => _scenarioIndex++);
                  } else {
                    Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(
                  _scenarioIndex < _scenarios.length - 1
                      ? 'Next Scenario'
                      : 'Complete Simulation',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
