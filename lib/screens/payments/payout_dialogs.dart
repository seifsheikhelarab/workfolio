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
