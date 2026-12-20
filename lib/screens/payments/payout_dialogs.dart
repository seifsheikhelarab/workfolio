part of '../payments_screen.dart';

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
    title: AppText(context.l10n.paymentsaddPayoutMethod),
    content: SizedBox(
      width: 460,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: InputDecoration(labelText: context.l10n.paymentsType),
              items: [
                DropdownMenuItem(
                  value: 'bank',
                  child: AppText(context.l10n.paymentsbank),
                ),
                DropdownMenuItem(
                  value: 'wallet',
                  child: AppText(context.l10n.paymentswallet),
                ),
              ],
              onChanged: (value) => setState(() => _type = value ?? 'bank'),
            ),
            TextField(
              key: const ValueKey('method-account-number'),
              controller: _accountNumber,
              decoration: InputDecoration(
                labelText: context.l10n.paymentsAccountNumber,
              ),
            ),
            TextField(
              controller: _accountName,
              decoration: InputDecoration(
                labelText: context.l10n.paymentsAccountName,
              ),
            ),
            TextField(
              controller: _type == 'wallet' ? _walletProvider : _bankName,
              decoration: InputDecoration(
                labelText: _type == 'wallet' ? 'Wallet provider' : 'Bank name',
              ),
            ),
            TextField(
              controller: _label,
              decoration: InputDecoration(
                labelText: context.l10n.paymentsLabel,
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _isDefault,
              onChanged: (value) => setState(() => _isDefault = value ?? false),
              title: AppText(context.l10n.paymentsmakeThisTheDefaultMethod),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: AppText(context.l10n.commonCancel),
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
        child: AppText(context.l10n.save),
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
      setState(() => _error = context.l10n.paymentsEnterPositiveAmount);
      return;
    }
    if (amount > widget.availableMinor) {
      setState(() => _error = context.l10n.paymentsAmountExceedsBalance);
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
    title: AppText(context.l10n.paymentsrequestPayout),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText(context.l10n.availableAmount(egp(widget.availableMinor))),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _methodId,
            decoration: InputDecoration(
              labelText: context.l10n.paymentsPayoutMethod,
            ),
            items: [
              for (final method in widget.methods)
                DropdownMenuItem(
                  value: method['id'] as String,
                  child: AppText(
                    context.l10n.paymentsPayoutMethodSummary(
                      localizedEnumLabel(context, method['type']),
                      '${method['accountLast4']}',
                    ),
                  ),
                ),
            ],
            onChanged: (value) => setState(() => _methodId = value),
          ),
          TextField(
            key: const ValueKey('payout-amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: context.l10n.paymentsAmountEgp,
            ),
          ),
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: context.l10n.paymentsNote),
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
        child: AppText(context.l10n.commonCancel),
      ),
      FilledButton(
        key: const ValueKey('submit-payout'),
        onPressed: _methodId == null ? null : _submit,
        child: AppText(context.l10n.paymentsrequest),
      ),
    ],
  );
}
