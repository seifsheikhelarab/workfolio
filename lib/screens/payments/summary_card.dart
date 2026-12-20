part of '../payments_screen.dart';

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.summary,
    required this.config,
    required this.isFreelancer,
  });

  final Map<String, dynamic> summary;
  final Map<String, dynamic> config;
  final bool isFreelancer;

  int _minor(Map<String, dynamic>? owner, String key) =>
      (owner?[key] as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    final earnings = summary['earnings'] as Map<String, dynamic>?;
    final spending = summary['spending'] as Map<String, dynamic>?;
    final metrics = isFreelancer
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
            ('Platform fees', _minor(summary, 'platformFeeMinor')),
          ];
    return CardBox(
      key: const ValueKey('payment-summary'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            isFreelancer
                ? context.l10n.paymentsEarningsOverview
                : context.l10n.paymentsSpendingOverview,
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
            context.l10n.paymentsSummaryMeta(
              '${config['currency'] ?? summary['currency'] ?? 'EGP'}',
              '${((summary['commissionBps'] as num?)?.toInt() ?? 600) / 100}',
            ),
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
