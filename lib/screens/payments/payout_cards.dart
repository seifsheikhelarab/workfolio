part of '../payments_screen.dart';

class _PayoutMethodsCard extends StatelessWidget {
  const _PayoutMethodsCard({
    required this.methods,
    required this.onAdd,
    required this.onDelete,
  });

  final List<Map<String, dynamic>> methods;
  final VoidCallback onAdd;
  final ValueChanged<Map<String, dynamic>> onDelete;

  @override
  Widget build(BuildContext context) => CardBox(
    key: const ValueKey('payout-methods-card'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          context.l10n.paymentspayoutMethods,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (methods.isEmpty)
          AppText(context.l10n.emptyNoPayoutMethod)
        else
          for (final method in methods)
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
                tooltip: context.l10n.commonRemove,
                onPressed: () => onDelete(method),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('add-payout-method'),
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: AppText(context.l10n.paymentsaddPayoutMethod),
        ),
      ],
    ),
  );
}

class _PayoutRequestsCard extends StatelessWidget {
  const _PayoutRequestsCard({
    required this.payouts,
    required this.hasMethods,
    required this.onRequest,
  });

  final List<Map<String, dynamic>> payouts;
  final bool hasMethods;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) => CardBox(
    key: const ValueKey('payout-requests-card'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          context.l10n.paymentspayoutRequests,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (payouts.isEmpty)
          AppText(context.l10n.emptyNoPayoutRequests)
        else
          for (final payout in payouts)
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
          onPressed: hasMethods ? onRequest : null,
          icon: const Icon(Icons.account_balance_wallet_outlined),
          label: AppText(context.l10n.paymentsrequestPayout),
        ),
        if (!hasMethods)
          AppText(
            context.l10n.paymentsaddAPayoutMethodTo,
            style: const TextStyle(fontSize: 12),
          ),
      ],
    ),
  );
}
