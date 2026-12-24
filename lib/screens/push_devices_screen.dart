import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import '../data/push_token.dart';
import '../l10n/enum_labels.dart';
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
      setState(() => _error = context.l10n.noticeCouldNotLoadYourDevices);
    }
  }

  Future<void> _register() async {
    final push = await PushTokenAdapter.instance.currentToken();
    if (!mounted) return;
    if (push == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(
            context.l10n.notificationspushDeliveryIsNotConfigured,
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
        SnackBar(
          content: AppText(context.l10n.notificationsthisDeviceIsRegistered),
        ),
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
      title: AppText(context.l10n.settingsPushDevices),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              context.l10n.notificationsphonesAndTabletsThatReceive,
              style: const TextStyle(fontSize: 12),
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: AppText(
                  context.l10n.notificationsnoDevicesRegisteredYet,
                ),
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
                          device['platform'] == null
                              ? context.l10n.commonDevice
                              : localizedEnumLabel(context, device['platform']),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: AppText(
                          _shortToken(device['token'] as String? ?? ''),
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: IconButton(
                          tooltip: context.l10n.notificationsUnregisterDevice,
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
          child: AppText(context.l10n.profileclose),
        ),
        FilledButton.icon(
          onPressed: _busy ? null : _register,
          icon: const Icon(Icons.add),
          label: AppText(context.l10n.notificationsregisterThisDevice),
        ),
      ],
    );
  }

  String _shortToken(String token) {
    if (token.length <= 18) return token;
    return '${token.substring(0, 8)}…${token.substring(token.length - 6)}';
  }
}
