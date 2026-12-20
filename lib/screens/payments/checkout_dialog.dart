part of '../payments_screen.dart';

class PaymentCheckoutDialog extends StatefulWidget {
  const PaymentCheckoutDialog({super.key, required this.quote, this.launcher});

  final PaymentQuote quote;
  final CheckoutLauncher? launcher;

  @override
  State<PaymentCheckoutDialog> createState() => _PaymentCheckoutDialogState();
}

class _PaymentCheckoutDialogState extends State<PaymentCheckoutDialog> {
  bool _busy = false;
  String? _error;
  String? _checkoutUrl;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    AccountStore.instance.addListener(_onPaymentConfirmed);
  }

  void _onPaymentConfirmed() {
    if (widget.quote.purpose == PaymentPurpose.subscription &&
        AccountStore.instance.companySubscriptionActive &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    AccountStore.instance.removeListener(_onPaymentConfirmed);
    super.dispose();
  }

  String? get restriction {
    final account = AccountStore.instance;
    final quote = widget.quote;
    switch (quote.purpose) {
      case PaymentPurpose.project:
        if (quote.workspaceId == null) {
          return context.l10n.workspaceOpenEscrowHint;
        }
        return null;
      case PaymentPurpose.subscription:
        if (account.companySubscriptionActive) {
          return context.l10n.companySubscriptionAlreadyActive;
        }
        if (account.accountRole != AccountRole.company) {
          return context.l10n.companyOnlyCompanyAccountsSubscribe;
        }
        if (quote.organizationId == null) {
          return 'No company organization is connected to this account yet.';
        }
        if (account.companyAccessStage ==
                CompanyAccessStage.applicationRequired ||
            account.companyAccessStage == CompanyAccessStage.underReview) {
          return context.l10n.companyLegalVerificationBeforePayment;
        }
        return null;
      case PaymentPurpose.sponsored:
        if (quote.jobId == null) {
          return context.l10n.paymentsChoosePublishedJob;
        }
        if (!account.canPublishOpportunities) {
          return context.l10n.paymentsPromoteJobRequiresVerified;
        }
        return null;
    }
  }

  Future<void> _startCheckout() async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final quote = widget.quote;
      final result = switch (quote.purpose) {
        PaymentPurpose.project =>
          await ApiClient.instance.startWorkspaceCheckout(quote.workspaceId!),
        PaymentPurpose.subscription =>
          await ApiClient.instance.startSubscriptionCheckout(
            quote.organizationId!,
          ),
        PaymentPurpose.sponsored => await ApiClient.instance.sponsorJob(
          quote.jobId!,
        ),
      };
      final url = result['checkoutUrl'] as String? ?? '';
      if (url.isEmpty) {
        throw ApiException(
          502,
          'invalid_response',
          l10n.paymentsNoCheckoutLink,
        );
      }
      final opened = (widget.launcher ?? openExternalUrl)(url);
      if (!mounted) return;
      setState(() {
        _checkoutUrl = url;
        _opened = opened;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not reach the server.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quote = widget.quote;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final blocker = restriction;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: ListenableBuilder(
            listenable: AccountStore.instance,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: sky.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        Icons.lock_outline,
                        color: dark ? sky : navy,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            context.l10n.paymentssecureCheckout,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              fontFamily: displayFont,
                            ),
                          ),
                          AppText(
                            context.l10n.paymentspaymentIsCompletedOnThe,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.commonClose,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: sky.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: sky.withValues(alpha: .20)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _amountRow(quote.title, quote.recipient),
                      const Divider(height: 15),
                      _amountRow(
                        'Amount',
                        quote.amountMinor == null
                            ? 'Priced by the server'
                            : egp(quote.amountMinor!),
                      ),
                      if (quote.commissionMinor != null) ...[
                        _amountRow(
                          context.l10n.paymentsCommission,
                          egp(quote.commissionMinor!),
                        ),
                        _amountRow(
                          context.l10n.paymentsFreelancerNet,
                          egp(quote.netMinor!),
                        ),
                      ],
                    ],
                  ),
                ),
                if (_checkoutUrl != null) ...[
                  const SizedBox(height: 14),
                  AppText(
                    _opened
                        ? context.l10n.paymentsCheckoutNewTab
                        : context.l10n.paymentsCannotOpenLink,
                    style: TextStyle(
                      color: _opened ? sky : orange,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    _checkoutUrl!,
                    key: const ValueKey('checkout-url'),
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('open-checkout-again'),
                    onPressed: () =>
                        (widget.launcher ?? openExternalUrl)(_checkoutUrl!),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: AppText(context.l10n.paymentsopenCheckout),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  AppText(
                    _error!,
                    key: const ValueKey('checkout-error'),
                    style: const TextStyle(color: orange),
                  ),
                ],
                if (blocker != null) ...[
                  const SizedBox(height: 12),
                  AppText(
                    blocker,
                    style: const TextStyle(color: orange, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _busy ? null : () => Navigator.pop(context),
                      child: AppText(context.l10n.profileclose),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      key: const ValueKey('confirm-checkout'),
                      onPressed: _busy || blocker != null
                          ? null
                          : _startCheckout,
                      icon: _busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.lock_outline, size: 18),
                      label: AppText(context.l10n.paymentscontinueToPayment),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _amountRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: AppText(label, style: const TextStyle(fontSize: 12))),
        const SizedBox(width: 10),
        Flexible(
          child: AppText(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

class _SponsorJobDialog extends StatefulWidget {
  const _SponsorJobDialog({this.launcher});

  final CheckoutLauncher? launcher;

  @override
  State<_SponsorJobDialog> createState() => _SponsorJobDialogState();
}

class _SponsorJobDialogState extends State<_SponsorJobDialog> {
  List<Map<String, dynamic>> _jobs = const [];
  bool _loading = true;
  String? _error;
  String? _busyId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final jobs = await ApiClient.instance.myJobs();
      if (!mounted) return;
      setState(() {
        _jobs = jobs;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.noticeCouldNotLoadYourJobs;
        _loading = false;
      });
    }
  }

  Future<void> _sponsor(Map<String, dynamic> job) async {
    setState(() => _busyId = job['id'] as String?);
    final result = await startJobSponsorship(
      context,
      job,
      launcher: widget.launcher,
    );
    if (!mounted) return;
    setState(() => _busyId = null);
    if (result != null) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: AppText(context.l10n.paymentssponsorAJob),
      content: SizedBox(
        width: 520,
        child: _loading
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            : _error != null
            ? AppText(_error!)
            : _jobs.isEmpty
            ? AppText(context.l10n.paymentspublishAJobFirstThen)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final job in _jobs)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: AppText(job['title'] as String? ?? 'Job'),
                      subtitle: AppText(
                        sponsoredLabel(context, job) ??
                            context.l10n.jobsNotSponsored,
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: job['status'] == 'open'
                          ? FilledButton(
                              key: ValueKey('sponsor-job-${job['id']}'),
                              onPressed: _busyId == null
                                  ? () => _sponsor(job)
                                  : null,
                              child: AppText(
                                _busyId == job['id'] ? 'Starting…' : 'Sponsor',
                              ),
                            )
                          : Chip(label: AppText(context.l10n.paymentsclosed)),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: AppText(context.l10n.profileclose),
        ),
      ],
    );
  }
}
