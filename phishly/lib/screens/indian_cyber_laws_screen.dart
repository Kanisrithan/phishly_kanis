import 'package:flutter/material.dart';
import '../models/awareness_models.dart';
import '../themes/app_theme.dart';

/// Explains Indian cyber laws related to phishing and online fraud, focusing
/// on the Information Technology Act, 2000 with official references and
/// educational disclaimers.
class IndianCyberLawsScreen extends StatelessWidget {
  const IndianCyberLawsScreen({super.key});

  static const List<CyberLawProvision> _provisions = [
    CyberLawProvision(
      section: 'Section 66C',
      title: 'Punishment for Identity Theft',
      summary:
          'Applies when someone dishonestly or fraudulently uses another person’s electronic signature, password, or unique identification feature.',
      penaltyNote: 'Imprisonment up to 3 years and fine up to ₹1,00,000.',
      relevance: 'Stealing login credentials, OTPs, or banking passwords via phishing.',
    ),
    CyberLawProvision(
      section: 'Section 66D',
      title: 'Cheating by Personation Using a Computer Resource',
      summary:
          'Covers cheating someone by pretending to be another person or organization using a computer, phone, or internet communication.',
      penaltyNote: 'Imprisonment up to 3 years and fine up to ₹1,00,000.',
      relevance: 'Fake bank calls, spoofed emails, SMS scams, and cloned websites.',
    ),
    CyberLawProvision(
      section: 'Section 66',
      title: 'Computer Related Offences',
      summary:
          'Deals with dishonest or fraudulent acts that damage, access, or tamper with computer systems and data without permission.',
      penaltyNote: 'Imprisonment up to 3 years, fine up to ₹5,00,000, or both.',
      relevance: 'Unauthorized account access after obtaining stolen credentials.',
    ),
    CyberLawProvision(
      section: 'Section 43',
      title: 'Penalty & Compensation for Damage to Computer System',
      summary:
          'Provides civil compensation when someone accesses a computer or downloads/extracts data without the owner’s permission or spreads malware.',
      penaltyNote: 'Compensation payable to the affected person/organization.',
      relevance: 'Malicious phishing attachments, spyware downloads, or data theft.',
    ),
    CyberLawProvision(
      section: 'Section 72',
      title: 'Breach of Confidentiality and Privacy',
      summary:
          'Penalizes disclosing electronic records, correspondence, or personal information without the consent of the person concerned, when accessed under legal powers.',
      penaltyNote: 'Imprisonment up to 2 years, fine up to ₹1,00,000, or both.',
      relevance: 'Misuse or unauthorized leak of private electronic records.',
    ),
  ];

  static const List<Map<String, String>> _officialReferences = [
    {
      'title': 'Information Technology Act, 2000 (India Code)',
      'url': 'https://www.indiacode.nic.in',
      'desc': 'Official Government of India repository for central Acts and amendments.',
    },
    {
      'title': 'Ministry of Electronics and Information Technology (MeitY)',
      'url': 'https://www.meity.gov.in',
      'desc': 'Publishes cybersecurity policy, IT Act rules, and digital awareness notices.',
    },
    {
      'title': 'CERT-In (Indian Computer Emergency Response Team)',
      'url': 'https://www.cert-in.org.in',
      'desc': 'National nodal agency for cybersecurity alerts, advisories, and incident response.',
    },
    {
      'title': 'National Cyber Crime Reporting Portal',
      'url': 'https://cybercrime.gov.in',
      'desc': 'Official portal by the Ministry of Home Affairs to report cybercrime in India.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Indian Cyber Laws')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // Educational Disclaimer Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.warningBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: AppTheme.warningAmber, size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Educational Disclaimer: This summary is for general awareness only and is not formal legal advice. Penalties and sections may change with amendments or applicable laws (such as the Bharatiya Nyaya Sanhita). Consult a qualified lawyer or official authority for specific legal matters.',
                      style: TextStyle(
                        color: AppTheme.warningAmber,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            const Text(
              'Information Technology Act, 2000',
              style: TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'India’s primary law addressing cybercrime, electronic records, online impersonation, and digital fraud.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),

            // Provision Cards
            ..._provisions.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.softBlue,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppTheme.lightBlueBorder),
                              ),
                              child: Text(
                                p.section,
                                style: const TextStyle(
                                  color: AppTheme.primaryBlue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                p.title,
                                style: const TextStyle(
                                  color: AppTheme.deepBlue,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          p.summary,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13.5,
                            height: 1.42,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppTheme.borderLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Phishing relevance: ${p.relevance}',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Typical provision: ${p.penaltyNote}',
                                style: const TextStyle(
                                  color: AppTheme.deepBlue,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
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

            const SizedBox(height: 14),
            const Text(
              'Official References',
              style: TextStyle(
                color: AppTheme.deepBlue,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),

            ..._officialReferences.map(
              (ref) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: AppTheme.softBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppTheme.lightBlueBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ref['title']!,
                          style: const TextStyle(
                            color: AppTheme.deepBlue,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ref['desc']!,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SelectableText(
                          ref['url']!,
                          style: const TextStyle(
                            color: AppTheme.primaryBlue,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
