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
          return 'Open escrow from a project workspace Payments tab.';
        }
        return null;
      case PaymentPurpose.subscription:
        if (account.companySubscriptionActive) {
          return 'Your Business Suite Pro subscription is already active.';
        }
        if (account.accountRole != AccountRole.company) {
          return 'Only company accounts can subscribe to Business Suite Pro.';
        }
        if (quote.organizationId == null) {
          return 'No company organization is connected to this account yet.';
        }
        if (account.companyAccessStage ==
                CompanyAccessStage.applicationRequired ||
            account.companyAccessStage == CompanyAccessStage.underReview) {
          return 'Legal company verification must be approved before payment.';
        }
        return null;
      case PaymentPurpose.sponsored:
        if (quote.jobId == null) {
          return 'Choose a published job before purchasing promotion.';
        }
        if (!account.canPublishOpportunities) {
          return 'A verified Hirer or active Business Suite Pro company account is required to promote a job.';
        }
        return null;
    }
  }

  Future<void> _startCheckout() async {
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
          'No checkout link returned.',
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
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            'Secure checkout',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              fontFamily: displayFont,
                            ),
                          ),
                          AppText(
                            'Payment is completed on the provider page',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: appString(context, 'Close'),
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
                          'Workfolio commission (6%)',
                          egp(quote.commissionMinor!),
                        ),
                        _amountRow(
                          'Freelancer net earnings (94%)',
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
                        ? 'Checkout opened in a new tab. Finish the payment with the provider.'
                        : 'This device cannot open links automatically. Copy the checkout link below.',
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
                    label: const AppText('Open checkout'),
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
                      child: const AppText('Close'),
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
                      label: const AppText('Continue to payment'),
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
        _error = 'Could not load your jobs.';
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
      title: const AppText('Sponsor a job'),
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
            ? const AppText('Publish a job first, then you can sponsor it.')
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final job in _jobs)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: AppText(job['title'] as String? ?? 'Job'),
                      subtitle: AppText(
                        sponsoredLabel(job) ?? 'Not sponsored',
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
                          : const Chip(label: AppText('Closed')),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const AppText('Close'),
        ),
      ],
    );
  }
}
