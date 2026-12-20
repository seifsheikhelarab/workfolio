import 'package:flutter/material.dart';

import '../data/api_client.dart';
import '../data/push_token.dart';
import '../widgets/common.dart';

/// Lists this account's registered push devices and can register the current
/// one through [PushTokenAdapter].
class PushDevicesDialog extends StatefulWidget {
  const PushDevicesDialog({super.key});

  @override
  State<PushDevicesDialog> createState() => _PushDevicesDialogState();
}

class _PushDevicesDialogState extends State<PushDevicesDialog> {
  List<Map<String, dynamic>>? _devices;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final devices = await ApiClient.instance.devices();
      if (!mounted) return;
      setState(() {
        _devices = devices;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load your devices.');
    }
  }

  Future<void> _register() async {
    final push = await PushTokenAdapter.instance.currentToken();
    if (!mounted) return;
    if (push == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText(
            'Push delivery is not configured in this build. Install a PushTokenAdapter to register this device.',
          ),
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await ApiClient.instance.registerDevice(
        token: push.token,
        platform: push.platform,
      );
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('This device is registered.')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(error.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(String token) async {
    setState(() => _busy = true);
    try {
      await ApiClient.instance.unregisterDevice(token);
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(error.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final devices = _devices;
    return AlertDialog(
      title: const AppText('Push devices'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppText(
              'Phones and tablets that receive Workfolio push notifications.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              AppText(_error!, style: const TextStyle(color: orange))
            else if (devices == null)
              const Padding(
                padding: EdgeInsets.all(18),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (devices.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: AppText('No devices registered yet.'),
              )
            else
              SizedBox(
                height: 260,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final device in devices)
                      ListTile(
                        leading: Icon(
                          device['platform'] == 'ios'
                              ? Icons.phone_iphone
                              : device['platform'] == 'web'
                              ? Icons.language
                              : Icons.phone_android,
                        ),
                        title: AppText(
                          '${device['platform'] ?? 'device'}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: AppText(
                          _shortToken(device['token'] as String? ?? ''),
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: IconButton(
                          tooltip: 'Unregister device',
                          onPressed: _busy
                              ? null
                              : () => _remove(device['token'] as String? ?? ''),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const AppText('Close'),
        ),
        FilledButton.icon(
          onPressed: _busy ? null : _register,
          icon: const Icon(Icons.add),
          label: const AppText('Register this device'),
        ),
      ],
    );
  }

  String _shortToken(String token) {
    if (token.length <= 18) return token;
    return '${token.substring(0, 8)}…${token.substring(token.length - 6)}';
  }
}
