import 'package:material_ui/material_ui.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/business_suite.dart';
import '../widgets/common.dart';

class CompanyTermsScreen extends StatefulWidget {
  const CompanyTermsScreen({super.key});
  @override
  State<CompanyTermsScreen> createState() => _CompanyTermsScreenState();
}

class _CompanyTermsScreenState extends State<CompanyTermsScreen> {
  bool accepted = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: AppText(context.l10n.companyTermsTitle)),
    body: Stack(
      children: [
        Positioned.fill(
          child: AmbientBackground(
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
        PageFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      context.l10n.navBusinessSuitePro,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        fontFamily: displayFont,
                      ),
                    ),
                    const SizedBox(height: 7),
                    AppText(
                      context.l10n.authcompanyTermsConditionsEgp25,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      context.l10n.termsVersion(
                        AccountStore.instance.requiredConsentVersion(
                          'company_terms',
                        ),
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 15),
                    for (final (index, term) in businessSuiteTerms.indexed) ...[
                      AppText(
                        context.l10n.termsSectionNumber(index + 1, term.$1),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AppText(term.$2, style: const TextStyle(height: 1.6)),
                      const SizedBox(height: 18),
                    ],
                    const Divider(),
                    CheckboxListTile(
                      key: const ValueKey('accept-company-terms'),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: AppText(context.l10n.companyTermsAgree),
                      value: accepted,
                      onChanged: (value) =>
                          setState(() => accepted = value ?? false),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('submit-company-terms'),
                        onPressed: accepted
                            ? () async {
                                if (ApiClient.instance.isAuthenticated) {
                                  try {
                                    await AccountStore.instance.acceptConsents(
                                      AccountStore.instance
                                          .consentsForDocumentTypes([
                                            'company_terms',
                                          ]),
                                    );
                                  } catch (_) {
                                    // Keep the local acceptance when offline.
                                  }
                                }
                                if (context.mounted) {
                                  Navigator.pop(context, true);
                                }
                              }
                            : null,
                        child: AppText(context.l10n.companyTermsSubmit),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
