part of '../payments_screen.dart';

class _TransactionsCard extends StatelessWidget {
  const _TransactionsCard({
    required this.transactions,
    required this.nextCursor,
    required this.loadingMore,
    required this.onLoadMore,
  });

  final List<Map<String, dynamic>> transactions;
  final String? nextCursor;
  final bool loadingMore;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) => CardBox(
    key: const ValueKey('payment-transactions'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          context.l10n.paymentstransactionHistory,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (transactions.isEmpty)
          AppText(context.l10n.emptyNoConfirmedTransactions)
        else
          for (final transaction in transactions)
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
        if (nextCursor != null)
          TextButton(
            key: const ValueKey('load-more-transactions'),
            onPressed: loadingMore ? null : onLoadMore,
            child: AppText(
              loadingMore ? 'Loading...' : 'Load more transactions',
            ),
          ),
      ],
    ),
  );
}
