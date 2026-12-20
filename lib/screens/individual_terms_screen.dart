import 'package:flutter/material.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/individual_terms.dart';
import '../widgets/common.dart';

class TermsSections extends StatelessWidget {
  const TermsSections(this.sections, {super.key});
  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, section) in sections.indexed) ...[
        AppText(
          '${index + 1}. ${section.$1}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        AppText(section.$2, style: const TextStyle(height: 1.6)),
        const SizedBox(height: 18),
      ],
    ],
  );
}

class IndividualTermsScreen extends StatefulWidget {
  const IndividualTermsScreen({super.key, required this.accountType});
  final String accountType;

  @override
  State<IndividualTermsScreen> createState() => _IndividualTermsScreenState();
}

class _IndividualTermsScreenState extends State<IndividualTermsScreen> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    final freelancer = widget.accountType == 'Freelancer';
    final role = freelancer ? 'Freelancer' : 'Recruiter';
    return Scaffold(
      appBar: AppBar(title: AppText('$role Terms & Conditions')),
      body: Stack(
        children: [
          Positioned.fill(
            child: AmbientBackground(
              isDark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
          PageFrame(
            child: CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppText(
                    '$role Terms & Conditions',
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      fontFamily: displayFont,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const AppText(
                    'Please read the terms and privacy policy before continuing.',
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    'Terms version ${AccountStore.instance.requiredConsentVersion('individual_terms')} · Privacy version ${AccountStore.instance.requiredConsentVersion('privacy_policy')}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 22),
                  TermsSections([
                    ...(freelancer ? freelancerTerms : recruiterTerms),
                    ...commonIndividualTerms,
                  ]),
                  const Divider(),
                  const SizedBox(height: 12),
                  const AppText(
                    'Privacy Policy — Private Messages & Safety',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  const TermsSections(chatPrivacyTerms),
                  const Divider(),
                  CheckboxListTile(
                    key: const ValueKey('accept-individual-terms'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const AppText(
                      'I have read and agree to the Terms & Conditions and acknowledge the Privacy Policy.',
                    ),
                    value: _accepted,
                    onChanged: (value) =>
                        setState(() => _accepted = value ?? false),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    key: const ValueKey('submit-individual-terms'),
                    onPressed: _accepted
                        ? () async {
                            if (ApiClient.instance.isAuthenticated) {
                              try {
                                await AccountStore.instance.acceptConsents(
                                  AccountStore.instance
                                      .consentsForDocumentTypes(const [
                                        'individual_terms',
                                        'privacy_policy',
                                      ]),
                                );
                              } catch (_) {
                                // Keep the local acceptance when offline.
                              }
                            }
                            if (context.mounted) Navigator.pop(context, true);
                          }
                        : null,
                    child: const AppText('Agree and continue'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
