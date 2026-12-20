part of '../payments_screen.dart';

class PaymentCenterScreen extends StatelessWidget {
  const PaymentCenterScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: AppText(context.l10n.paymentspayments)),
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
        _error = context.l10n.noticeCouldNotLoadYourPayments;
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
      _snack(context.l10n.noticeCouldNotLoadMoreTransactions);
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
      if (mounted) _snack(context.l10n.paymentsPayoutMethodAdded);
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
      if (mounted) _snack(context.l10n.paymentsPayoutMethodRemoved);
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
      if (mounted) _snack(context.l10n.paymentsPayoutRequested);
    } on ApiException catch (error) {
      _snack(error.message);
    } catch (_) {
      _snack('Could not reach the server.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = AccountStore.instance;
    return ListenableBuilder(
      listenable: account,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            context.l10n.paymentspaymentCenter,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          AppText(context.l10n.paymentsbalancesSubscriptionsPayoutsAndReceipts),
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
                  TextButton(
                    onPressed: _load,
                    child: AppText(context.l10n.commonRetry),
                  ),
                ],
              ),
            )
          else ...[
            _SummaryCard(
              summary: _summary,
              config: _config,
              isFreelancer: _isFreelancer,
            ),
            const SizedBox(height: 16),
            if (_isCompany) ...[
              _SubscriptionCard(
                subscription: _subscription,
                organizationId: _organizationId,
                onCheckout: _openCheckout,
              ),
              const SizedBox(height: 16),
            ],
            if (!_isFreelancer) ...[
              _SponsoredJobsCard(launcher: widget.launcher),
              const SizedBox(height: 16),
            ],
            if (_isFreelancer) ...[
              _PayoutMethodsCard(
                methods: _methods,
                onAdd: _addMethod,
                onDelete: _deleteMethod,
              ),
              const SizedBox(height: 16),
              _PayoutRequestsCard(
                payouts: _payouts,
                hasMethods: _methods.isNotEmpty,
                onRequest: _requestPayout,
              ),
              const SizedBox(height: 16),
            ],
            _TransactionsCard(
              transactions: _transactions,
              nextCursor: _transactionsCursor,
              loadingMore: _loadingTransactions,
              onLoadMore: _loadMoreTransactions,
            ),
          ],
        ],
      ),
    );
  }
}
