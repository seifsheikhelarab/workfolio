import 'package:flutter/material.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../data/business_suite.dart';
import '../data/checkout_launcher.dart';
import '../data/payment_data.dart';
import '../widgets/common.dart';

Future<void> openPaymentCheckout(
  BuildContext context,
  PaymentQuote quote, {
  CheckoutLauncher? launcher,
}) => showDialog<void>(
  context: context,
  builder: (_) => PaymentCheckoutDialog(quote: quote, launcher: launcher),
);

PaymentQuote companyQuote({String? organizationId, int? amountMinor}) =>
    PaymentQuote(
      purpose: PaymentPurpose.subscription,
      title: businessSuiteName,
      recipient: 'Workfolio',
      amountMinor: amountMinor ?? businessSuiteAnnualMinor,
      organizationId: organizationId,
    );

PaymentQuote sponsoredQuote({String? jobId}) => PaymentQuote(
  purpose: PaymentPurpose.sponsored,
  title: 'Sponsored job advertisement',
  recipient: 'Workfolio',
  jobId: jobId,
);

PaymentQuote projectQuote({
  required String workspaceId,
  required String title,
  required String recipient,
  int? amountMinor,
}) => PaymentQuote(
  purpose: PaymentPurpose.project,
  title: title,
  recipient: recipient,
  amountMinor: amountMinor,
  workspaceId: workspaceId,
);

/// Starts the sponsored-ad checkout for [job] and opens the provider URL.
/// Returns the checkout response when the server accepted the request.
Future<Map<String, dynamic>?> startJobSponsorship(
  BuildContext context,
  Map<String, dynamic> job, {
  CheckoutLauncher? launcher,
}) async {
  final id = job['id'] as String? ?? '';
  if (id.isEmpty) return null;
  try {
    final checkout = await ApiClient.instance.sponsorJob(id);
    final url = checkout['checkoutUrl'] as String? ?? '';
    final opened = url.isNotEmpty && (launcher ?? openExternalUrl)(url);
    if (!context.mounted) return checkout;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: AppText(
            opened
                ? 'Checkout opened in your browser.'
                : 'Open this checkout link to finish payment: $url',
          ),
        ),
      );
    return checkout;
  } on ApiException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: AppText(error.message)));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: AppText('Could not reach the server.')),
        );
    }
  }
  return null;
}

/// Lets a hirer pick one of their open jobs and buy a sponsorship for it.
Future<void> showSponsorJobPicker(
  BuildContext context, {
  CheckoutLauncher? launcher,
}) => showDialog<void>(
  context: context,
  builder: (_) => _SponsorJobDialog(launcher: launcher),
);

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

class PaymentCenterScreen extends StatelessWidget {
  const PaymentCenterScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppText('Payments')),
    body: Stack(
      children: [
        Positioned.fill(
          child: AmbientBackground(
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
        const PageFrame(child: PaymentCenter()),
      ],
    ),
  );
}

class PaymentCenter extends StatefulWidget {
  const PaymentCenter({super.key, this.launcher});

  final CheckoutLauncher? launcher;

  @override
  State<PaymentCenter> createState() => _PaymentCenterState();
}

class _PaymentCenterState extends State<PaymentCenter> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _config = const {};
  Map<String, dynamic> _summary = const {};
  List<Map<String, dynamic>> _transactions = const [];
  String? _transactionsCursor;
  bool _loadingTransactions = false;
  List<Map<String, dynamic>> _methods = const [];
  List<Map<String, dynamic>> _payouts = const [];
  Map<String, dynamic>? _subscription;

  bool get _isFreelancer =>
      AccountStore.instance.accountRole == AccountRole.freelancer;
  bool get _isCompany =>
      AccountStore.instance.accountRole == AccountRole.company;

  String? get _organizationId =>
      AccountStore.instance.activeOrganizationId ??
      AccountStore.instance.company?.id;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final config = await ApiClient.instance.paymentConfig();
      final summary = await ApiClient.instance.paymentSummary();
      final transactions = await ApiClient.instance.paymentTransactions();
      final methods = _isFreelancer
          ? await ApiClient.instance.payoutMethods()
          : <Map<String, dynamic>>[];
      final payouts = _isFreelancer
          ? await ApiClient.instance.payouts()
          : <Map<String, dynamic>>[];
      Map<String, dynamic>? subscription;
      final organizationId = _organizationId;
      if (_isCompany && organizationId != null) {
        subscription = await ApiClient.instance.organizationSubscription(
          organizationId,
        );
      }
      if (!mounted) return;
      setState(() {
        _config = config;
        _summary = summary;
        _transactions = (transactions['items'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
        _transactionsCursor = transactions['nextCursor'] as String?;
        _methods = methods;
        _payouts = payouts;
        _subscription = subscription;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load your payments. Check your connection.';
      });
    }
  }

  Future<void> _loadMoreTransactions() async {
    final cursor = _transactionsCursor;
    if (cursor == null || _loadingTransactions) return;
    setState(() => _loadingTransactions = true);
    try {
      final page = await ApiClient.instance.paymentTransactions(cursor: cursor);
      if (!mounted) return;
      setState(() {
        _transactions = [
          ..._transactions,
          ...(page['items'] as List<dynamic>? ?? const [])
              .cast<Map<String, dynamic>>(),
        ];
        _transactionsCursor = page['nextCursor'] as String?;
        _loadingTransactions = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingTransactions = false);
      _snack('Could not load more transactions.');
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: AppText(message)));
  }

  Future<void> _openCheckout(PaymentQuote quote) async {
    await openPaymentCheckout(context, quote, launcher: widget.launcher);
    if (mounted) await _load();
  }

  Future<void> _addMethod() async {
    final body = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const _PayoutMethodDialog(),
    );
    if (body == null) return;
    try {
      await ApiClient.instance.createPayoutMethod(body);
      await _load();
      _snack('Payout method added.');
    } on ApiException catch (error) {
      _snack(error.message);
    } catch (_) {
      _snack('Could not reach the server.');
    }
  }

  Future<void> _deleteMethod(Map<String, dynamic> method) async {
    try {
      await ApiClient.instance.deletePayoutMethod(method['id'] as String);
      await _load();
      _snack('Payout method removed.');
    } on ApiException catch (error) {
      _snack(error.message);
    } catch (_) {
      _snack('Could not reach the server.');
    }
  }

  Future<void> _requestPayout() async {
    final body = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _PayoutRequestDialog(
        methods: _methods,
        availableMinor:
            ((_summary['earnings'] as Map<String, dynamic>? ??
                        const {})['availableMinor']
                    as num?)
                ?.toInt() ??
            0,
      ),
    );
    if (body == null) return;
    try {
      await ApiClient.instance.requestPayout(
        methodId: body['methodId'] as String,
        amountMinor: body['amountMinor'] as int,
        note: body['note'] as String? ?? '',
      );
      await _load();
      _snack('Payout requested.');
    } on ApiException catch (error) {
      _snack(error.message);
    } catch (_) {
      _snack('Could not reach the server.');
    }
  }

  int _minor(Map<String, dynamic>? owner, String key) =>
      (owner?[key] as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    final account = AccountStore.instance;
    return ListenableBuilder(
      listenable: account,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Payment center',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          const AppText(
            'Balances, subscriptions, payouts and receipts from the server.',
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(_error!),
                  const SizedBox(height: 8),
                  TextButton(onPressed: _load, child: const AppText('Retry')),
                ],
              ),
            )
          else ...[
            _summaryCard(),
            const SizedBox(height: 16),
            if (_isCompany) ...[
              _subscriptionCard(),
              const SizedBox(height: 16),
            ],
            if (!_isFreelancer) ...[
              _sponsoredCard(),
              const SizedBox(height: 16),
            ],
            if (_isFreelancer) ...[
              _payoutMethodsCard(),
              const SizedBox(height: 16),
              _payoutRequestsCard(),
              const SizedBox(height: 16),
            ],
            _transactionsCard(),
          ],
        ],
      ),
    );
  }

  Widget _summaryCard() {
    final earnings = _summary['earnings'] as Map<String, dynamic>?;
    final spending = _summary['spending'] as Map<String, dynamic>?;
    final metrics = _isFreelancer
        ? [
            ('Total earnings', _minor(earnings, 'creditedMinor')),
            ('Pending', _minor(earnings, 'reservedMinor')),
            ('Available balance', _minor(earnings, 'availableMinor')),
            ('Paid out', _minor(earnings, 'paidOutMinor')),
          ]
        : [
            ('Total spending', _minor(spending, 'fundedMinor')),
            ('Held in escrow', _minor(spending, 'heldMinor')),
            ('Refunds', _minor(spending, 'refundedMinor')),
            ('Platform fees', _minor(_summary, 'platformFeeMinor')),
          ];
    return CardBox(
      key: const ValueKey('payment-summary'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            _isFreelancer ? 'Earnings overview' : 'Spending overview',
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 18,
            runSpacing: 15,
            children: [
              for (final metric in metrics)
                SizedBox(
                  width: 155,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(metric.$1),
                      AppText(
                        egp(metric.$2),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AppText(
            'Currency ${_config['currency'] ?? _summary['currency'] ?? 'EGP'} · '
            'Commission ${((_summary['commissionBps'] as num?)?.toInt() ?? 600) / 100}%',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _subscriptionCard() {
    final active = _subscription?['active'] == true;
    final status = _subscription?['status'] as String? ?? 'none';
    final expiresAt = DateTime.tryParse(
      _subscription?['expiresAt'] as String? ?? '',
    );
    final amount =
        (_subscription?['amountMinor'] as num?)?.toInt() ??
        businessSuiteAnnualMinor;
    final canManage = AccountStore.instance.canManageCompany;
    return CardBox(
      key: const ValueKey('company-subscription-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.business_outlined, color: sky, size: 30),
              SizedBox(width: 12),
              Expanded(
                child: AppText(
                  businessSuiteName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppText('${egp(amount)} / year'),
          AppText(
            active
                ? 'Active until ${expiresAt == null ? 'the server term end' : MaterialLocalizations.of(context).formatMediumDate(expiresAt)}'
                : status == 'none'
                ? 'Not subscribed'
                : 'Status: $status',
            style: TextStyle(color: active ? sky : orange),
          ),
          if (!canManage) ...[
            const SizedBox(height: 6),
            const AppText(
              'Only company owners and admins can manage the subscription.',
              style: TextStyle(fontSize: 12),
            ),
          ] else ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const ValueKey('subscription-checkout'),
              onPressed: active || _organizationId == null
                  ? null
                  : () => _openCheckout(
                      companyQuote(
                        organizationId: _organizationId,
                        amountMinor: amount,
                      ),
                    ),
              icon: const Icon(Icons.payments_outlined),
              label: AppText(
                active ? 'Subscription active' : 'Pay annual subscription',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _sponsoredCard() => CardBox(
    key: const ValueKey('sponsored-jobs-card'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.campaign_outlined, color: sky, size: 30),
            SizedBox(width: 12),
            Expanded(
              child: AppText(
                'Sponsored job advertisements',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const AppText(
          'Feature an open job in the feed. Sponsorship is purchased per job and activated after the provider confirms payment.',
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const ValueKey('sponsor-jobs'),
          onPressed: () =>
              showSponsorJobPicker(context, launcher: widget.launcher),
          icon: const Icon(Icons.campaign_outlined),
          label: const AppText('Sponsor a job'),
        ),
      ],
    ),
  );

  Widget _payoutMethodsCard() => CardBox(
    key: const ValueKey('payout-methods-card'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'Payout methods',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (_methods.isEmpty)
          const AppText('No payout method yet.')
        else
          for (final method in _methods)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                method['type'] == 'wallet'
                    ? Icons.account_balance_wallet_outlined
                    : Icons.account_balance_outlined,
                color: sky,
              ),
              title: AppText(
                (method['label'] as String? ?? '').isEmpty
                    ? '${method['type']} account'
                    : method['label'] as String,
              ),
              subtitle: AppText(
                '•••• ${method['accountLast4'] ?? ''}'
                '${method['isDefault'] == true ? ' · Default' : ''}',
              ),
              trailing: IconButton(
                key: ValueKey('delete-method-${method['id']}'),
                tooltip: appString(context, 'Remove'),
                onPressed: () => _deleteMethod(method),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('add-payout-method'),
          onPressed: _addMethod,
          icon: const Icon(Icons.add),
          label: const AppText('Add payout method'),
        ),
      ],
    ),
  );

  Widget _payoutRequestsCard() => CardBox(
    key: const ValueKey('payout-requests-card'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'Payout requests',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (_payouts.isEmpty)
          const AppText('No payout requests yet.')
        else
          for (final payout in _payouts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.payments_outlined, color: sky),
              title: AppText(
                egp((payout['amountMinor'] as num?)?.toInt() ?? 0),
              ),
              subtitle: AppText(
                '${payout['status'] ?? 'pending'}'
                '${(payout['note'] as String? ?? '').isEmpty ? '' : ' · ${payout['note']}'}',
              ),
            ),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const ValueKey('request-payout'),
          onPressed: _methods.isEmpty ? null : _requestPayout,
          icon: const Icon(Icons.account_balance_wallet_outlined),
          label: const AppText('Request payout'),
        ),
        if (_methods.isEmpty)
          const AppText(
            'Add a payout method to request a withdrawal.',
            style: TextStyle(fontSize: 12),
          ),
      ],
    ),
  );

  Widget _transactionsCard() => CardBox(
    key: const ValueKey('payment-transactions'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'Transaction history',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (_transactions.isEmpty)
          const AppText('No confirmed transactions yet.')
        else
          for (final transaction in _transactions)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    transaction['direction'] == 'in'
                        ? Icons.south_west
                        : Icons.north_east,
                    size: 18,
                    color: transaction['direction'] == 'in' ? sky : orange,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          (transaction['workspaceTitle'] as String? ??
                              transaction['type'] as String? ??
                              'Transaction'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        AppText(
                          [
                            (transaction['type'] as String? ?? '').replaceAll(
                              '_',
                              ' ',
                            ),
                            if ((transaction['note'] as String? ?? '')
                                .isNotEmpty)
                              transaction['note'] as String,
                          ].join(' · '),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppText(
                    '${transaction['direction'] == 'in' ? '+' : '-'}'
                    '${egp((transaction['amountMinor'] as num?)?.toInt() ?? 0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: transaction['direction'] == 'in' ? sky : orange,
                    ),
                  ),
                ],
              ),
            ),
        if (_transactionsCursor != null)
          TextButton(
            key: const ValueKey('load-more-transactions'),
            onPressed: _loadingTransactions ? null : _loadMoreTransactions,
            child: AppText(
              _loadingTransactions ? 'Loading...' : 'Load more transactions',
            ),
          ),
      ],
    ),
  );
}

class _PayoutMethodDialog extends StatefulWidget {
  const _PayoutMethodDialog();

  @override
  State<_PayoutMethodDialog> createState() => _PayoutMethodDialogState();
}

class _PayoutMethodDialogState extends State<_PayoutMethodDialog> {
  final _accountNumber = TextEditingController();
  final _accountName = TextEditingController();
  final _bankName = TextEditingController();
  final _walletProvider = TextEditingController();
  final _label = TextEditingController();
  String _type = 'bank';
  bool _isDefault = false;

  @override
  void dispose() {
    for (final controller in [
      _accountNumber,
      _accountName,
      _bankName,
      _walletProvider,
      _label,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const AppText('Add payout method'),
    content: SizedBox(
      width: 460,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: 'bank', child: AppText('Bank')),
                DropdownMenuItem(value: 'wallet', child: AppText('Wallet')),
              ],
              onChanged: (value) => setState(() => _type = value ?? 'bank'),
            ),
            TextField(
              key: const ValueKey('method-account-number'),
              controller: _accountNumber,
              decoration: const InputDecoration(labelText: 'Account number'),
            ),
            TextField(
              controller: _accountName,
              decoration: const InputDecoration(labelText: 'Account name'),
            ),
            TextField(
              controller: _type == 'wallet' ? _walletProvider : _bankName,
              decoration: InputDecoration(
                labelText: _type == 'wallet' ? 'Wallet provider' : 'Bank name',
              ),
            ),
            TextField(
              controller: _label,
              decoration: const InputDecoration(labelText: 'Label'),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _isDefault,
              onChanged: (value) => setState(() => _isDefault = value ?? false),
              title: const AppText('Make this the default method'),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const AppText('Cancel'),
      ),
      FilledButton(
        key: const ValueKey('save-payout-method'),
        onPressed: () {
          if (_accountNumber.text.trim().length < 4) return;
          Navigator.pop(context, {
            'type': _type,
            'accountNumber': _accountNumber.text.trim(),
            'accountName': _accountName.text.trim(),
            'bankName': _type == 'bank' ? _bankName.text.trim() : '',
            'walletProvider': _type == 'wallet'
                ? _walletProvider.text.trim()
                : '',
            'label': _label.text.trim(),
            'isDefault': _isDefault,
          });
        },
        child: const AppText('Save'),
      ),
    ],
  );
}

class _PayoutRequestDialog extends StatefulWidget {
  const _PayoutRequestDialog({
    required this.methods,
    required this.availableMinor,
  });

  final List<Map<String, dynamic>> methods;
  final int availableMinor;

  @override
  State<_PayoutRequestDialog> createState() => _PayoutRequestDialogState();
}

class _PayoutRequestDialogState extends State<_PayoutRequestDialog> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _methodId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _methodId = widget.methods.first['id'] as String?;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = parseEgpMinor(_amount.text);
    if (amount == null) {
      setState(() => _error = 'Enter a positive amount.');
      return;
    }
    if (amount > widget.availableMinor) {
      setState(() => _error = 'The amount exceeds your available balance.');
      return;
    }
    Navigator.pop(context, {
      'methodId': _methodId,
      'amountMinor': amount,
      'note': _note.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const AppText('Request payout'),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText('Available: ${egp(widget.availableMinor)}'),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _methodId,
            decoration: const InputDecoration(labelText: 'Payout method'),
            items: [
              for (final method in widget.methods)
                DropdownMenuItem(
                  value: method['id'] as String,
                  child: AppText(
                    '${method['type']} •••• ${method['accountLast4']}',
                  ),
                ),
            ],
            onChanged: (value) => setState(() => _methodId = value),
          ),
          TextField(
            key: const ValueKey('payout-amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Amount (EGP)'),
          ),
          TextField(
            controller: _note,
            decoration: const InputDecoration(labelText: 'Note'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            AppText(_error!, style: const TextStyle(color: orange)),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const AppText('Cancel'),
      ),
      FilledButton(
        key: const ValueKey('submit-payout'),
        onPressed: _methodId == null ? null : _submit,
        child: const AppText('Request'),
      ),
    ],
  );
}
