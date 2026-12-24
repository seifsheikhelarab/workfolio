import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/account_store.dart';
import '../data/business_suite.dart';
import '../data/payment_data.dart';
import '../l10n/enum_labels.dart';
import '../widgets/common.dart';
import 'complete_profile_screen.dart';
import 'payments_screen.dart';

class CompanyAccessScreen extends StatefulWidget {
  const CompanyAccessScreen({
    super.key,
    required this.onLogout,
    this.autoOpenCheckout = true,
  });
  final VoidCallback onLogout;
  final bool autoOpenCheckout;
  @override
  State<CompanyAccessScreen> createState() => _CompanyAccessScreenState();
}

class _CompanyAccessScreenState extends State<CompanyAccessScreen> {
  bool _checkoutOpened = false;
  bool _checking = false;
  Future<void> _completeApplication() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CompleteProfileScreen(
          fullName:
              prefs.getString('company_representative') ??
              prefs.getString('profile_name') ??
              '',
          email: prefs.getString('profile_email') ?? '',
          initialType: 'Company',
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    setState(() => _checking = true);
    try {
      await AccountStore.instance.refreshFromServer();
      await AccountStore.instance.readVerification();
      if (AccountStore.instance.accountType == 'Company') {
        try {
          await AccountStore.instance.refreshCompanySubscription();
        } catch (_) {
          // A missing organization leaves the local subscription state.
        }
      }
    } catch (_) {
      await AccountStore.instance.initialize();
    }
    if (mounted) setState(() => _checking = false);
  }

  String? get _organizationId =>
      AccountStore.instance.activeOrganizationId ??
      AccountStore.instance.company?.id;

  void _openCheckout() {
    openPaymentCheckout(
      context,
      companyQuote(
        organizationId: _organizationId,
        amountMinor:
            AccountStore.instance.companySubscription.amountMinor ??
            businessSuiteAnnualMinor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = AccountStore.instance;
    return ListenableBuilder(
      listenable: account,
      builder: (context, _) {
        final stage = account.companyAccessStage;
        final rejected = account.verificationRejected;
        final approved = stage == CompanyAccessStage.paymentRequired;
        final incomplete =
            stage == CompanyAccessStage.applicationRequired && !rejected;
        if (approved && widget.autoOpenCheckout && !_checkoutOpened) {
          _checkoutOpened = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                account.companyAccessStage ==
                    CompanyAccessStage.paymentRequired) {
              _openCheckout();
            }
          });
        }
        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: AmbientBackground(
                  isDark: Theme.of(context).brightness == Brightness.dark,
                ),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: GlassSurface(
                        radius: 26,
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(child: BrandMark(size: 48)),
                            const SizedBox(height: 16),
                            Icon(
                              rejected
                                  ? Icons.error_outline
                                  : incomplete
                                  ? Icons.assignment_outlined
                                  : approved
                                  ? Icons.verified_rounded
                                  : Icons.hourglass_top_rounded,
                              size: 58,
                              color: sky,
                            ),
                            const SizedBox(height: 14),
                            AppText(
                              rejected
                                  ? 'Verification needs attention'
                                  : incomplete
                                  ? 'Complete your company application'
                                  : approved
                                  ? 'Review is done'
                                  : 'Account under review',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                                fontFamily: displayFont,
                              ),
                            ),
                            const SizedBox(height: 10),
                            AppText(
                              rejected
                                  ? 'Your verification was rejected. Review the note, update the legal documents and submit again.'
                                  : incomplete
                                  ? 'Complete company details, legal documents and the Company Terms & Conditions.'
                                  : approved
                                  ? 'Your company application has been approved. Activate Business Suite Pro to access your account.'
                                  : 'Your company application is awaiting approval. Account access and payment remain locked until the review is complete.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(height: 1.5),
                            ),
                            if (rejected &&
                                (account.verificationReviewNote ?? '')
                                    .isNotEmpty) ...[
                              const SizedBox(height: 12),
                              CardBox(
                                child: AppText(
                                  context.l10n.adminReviewNoteValue(
                                    account.verificationReviewNote!,
                                  ),
                                  style: const TextStyle(color: orange),
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            const Divider(),
                            _step('Company application and terms', !incomplete),
                            _step('Company verification review', approved),
                            _step(
                              'Business Suite Pro payment',
                              stage == CompanyAccessStage.active,
                            ),
                            const Divider(),
                            const SizedBox(height: 14),
                            if (approved) ...[
                              AppText(
                                context.l10n.navBusinessSuitePro,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              AppText(
                                context.l10n.perYear(
                                  egp(
                                    account.companySubscription.amountMinor ??
                                        businessSuiteAnnualMinor,
                                  ),
                                ),
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (account.companySubscriptionExpiresAt != null)
                                AppText(
                                  context.l10n.companyCurrentTermEnds(
                                    MaterialLocalizations.of(
                                      context,
                                    ).formatMediumDate(
                                      account.companySubscriptionExpiresAt!,
                                    ),
                                    localizedEnumLabel(
                                      context,
                                      account.companySubscription.status,
                                    ),
                                  ),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              const SizedBox(height: 10),
                              if (account.canManageCompany)
                                FilledButton.icon(
                                  key: const ValueKey(
                                    'company-access-checkout',
                                  ),
                                  onPressed: _openCheckout,
                                  icon: const Icon(Icons.payments_outlined),
                                  label: AppText(context.l10n.companyPayAnnual),
                                )
                              else
                                AppText(
                                  context.l10n.companyOnlyOwnersPay,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              const SizedBox(height: 8),
                              AppText(
                                context.l10n.companyPaymentOpensAccount,
                                style: const TextStyle(color: orange),
                              ),
                            ] else if (incomplete || rejected)
                              FilledButton(
                                onPressed: _completeApplication,
                                child: AppText(
                                  rejected
                                      ? 'Update company application'
                                      : 'Complete company application',
                                ),
                              )
                            else ...[
                              AppText(
                                context.l10n.companyReviewStatusPending,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              AppText(
                                context.l10n.companyNoReviewService,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: orange,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _checking ? null : _refresh,
                              icon: const Icon(Icons.refresh),
                              label: AppText(
                                _checking
                                    ? 'Checking…'
                                    : 'Check review / payment status',
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onLogout,
                              child: AppText(context.l10n.signOut),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _step(String label, bool complete) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Icon(
          complete ? Icons.check_circle : Icons.radio_button_unchecked,
          color: sky,
        ),
        const SizedBox(width: 10),
        Expanded(child: AppText(label)),
      ],
    ),
  );
}
