part of '../admin_screen.dart';

// ---------------------------------------------------------------------------
// Shared pieces.
// ---------------------------------------------------------------------------

String _adminDate(Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  if (date == null) return '—';
  final local = date.toLocal();
  return '${local.day.toString().padLeft(2, '0')}/'
      '${local.month.toString().padLeft(2, '0')}/${local.year}';
}

String _adminTitle(String value) => value.isEmpty
    ? 'Unknown'
    : value
          .split('_')
          .map(
            (part) => part.isEmpty
                ? part
                : '${part[0].toUpperCase()}${part.substring(1)}',
          )
          .join(' ');

String _adminError(BuildContext context, Object error) {
  if (error is ApiException) {
    return switch (error.statusCode) {
      401 => context.l10n.authSessionExpired,
      403 => context.l10n.adminAccessRequired403(error.message),
      _ => error.message,
    };
  }
  return context.l10n.serverUnreachable;
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final String status;

  @override
  Widget build(BuildContext context) {
    final value = status.toLowerCase();
    final positive =
        value.contains('approved') ||
        value.contains('resolved') ||
        value == 'reviewed' ||
        value == 'paid' ||
        value == 'answered';
    final negative = value == 'rejected' || value == 'dismissed';
    final background = positive
        ? const Color(0xffe8f4ec)
        : negative
        ? const Color(0xffeceff3)
        : const Color(0xfffff0e8);
    final foreground = positive
        ? Colors.green
        : negative
        ? Colors.blueGrey
        : const Color(0xffb95026);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: AppText(
        _adminTitle(status),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
      ),
    );
  }
}

class _QueueFilters extends StatelessWidget {
  const _QueueFilters({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(String, String?)> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final option in options)
        ChoiceChip(
          label: AppText(option.$1),
          selected: selected == option.$2,
          onSelected: (_) => onSelected(option.$2),
        ),
    ],
  );
}

class _QueueBody extends StatelessWidget {
  const _QueueBody({
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.empty,
    required this.children,
  });

  final bool loading;
  final String? error;
  final VoidCallback onRetry;
  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(error!),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onRetry,
              child: AppText(context.l10n.commonRetry),
            ),
          ],
        ),
      );
    }
    if (children.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: AppText(empty),
      );
    }
    return Column(
      children: [
        for (final child in children)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: child),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 130, child: AppText(label)),
        const SizedBox(width: 8),
        Expanded(
          child: AppText(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

/// Shows a signed document URL inline when the server returned one.
class _SignedPreview extends StatelessWidget {
  const _SignedPreview({required this.label, this.url, this.fileKey});
  final String label;
  final String? url;
  final String? fileKey;

  @override
  Widget build(BuildContext context) {
    final signed = url ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          if (signed.isEmpty)
            AppText(
              fileKey == null || fileKey!.isEmpty
                  ? 'Not provided'
                  : 'No signed preview link · $fileKey',
              style: const TextStyle(fontSize: 12),
            )
          else ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                signed,
                height: 150,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stack) => Row(
                  children: [
                    const Icon(Icons.image_not_supported_outlined, size: 18),
                    const SizedBox(width: 6),
                    AppText(context.l10n.adminpreviewUnavailableForThisFile),
                  ],
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: signed));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: AppText(context.l10n.adminsignedLinkCopied),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.link, size: 17),
              label: AppText(context.l10n.admincopySignedLink),
            ),
          ],
        ],
      ),
    );
  }
}

Future<bool> _confirmAdminAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: AppText(title),
      content: AppText(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: AppText(context.l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('admin-confirm-action'),
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: orange)
              : null,
          onPressed: () => Navigator.pop(dialogContext, true),
          child: AppText(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
