import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import 'localized_text.dart';

class FollowButton extends StatefulWidget {
  const FollowButton({
    super.key,
    required this.userId,
    required this.initiallyFollowing,
  });

  final String userId;
  final bool initiallyFollowing;

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  late bool _following = widget.initiallyFollowing;
  bool _busy = false;

  Future<void> _toggleFollow() async {
    if (_busy || widget.userId.isEmpty) return;
    setState(() => _busy = true);
    try {
      final data = await ApiClient.instance.toggleFollow(widget.userId);
      if (!mounted) return;
      setState(() {
        _following = data['following'] as bool? ?? !_following;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText(context.l10n.serverUnreachable)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_following) {
      return OutlinedButton.icon(
        onPressed: _busy ? null : _toggleFollow,
        icon: const Icon(Icons.check_rounded),
        label: AppText(context.l10n.following),
      );
    }

    return FilledButton.icon(
      onPressed: _busy ? null : _toggleFollow,
      icon: const Icon(Icons.person_add_alt_1_rounded),
      label: AppText(context.l10n.follow),
    );
  }
}
