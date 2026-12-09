import 'package:flutter/material.dart';

import '../data/activity_store.dart';
import 'localized_text.dart';

class FollowButton extends StatefulWidget {
  const FollowButton({super.key, required this.profileName});

  final String profileName;

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  bool _following = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadFollowState();
  }

  Future<void> _loadFollowState() async {
    if (!mounted) return;
    setState(() {
      _following = ActivityStore.instance.isFollowing(widget.profileName);
      _loaded = true;
    });
  }

  Future<void> _toggleFollow() async {
    if (!_loaded) return;
    final nextState = !_following;
    setState(() => _following = nextState);

    await ActivityStore.instance.setFollowing(widget.profileName, nextState);
  }

  @override
  Widget build(BuildContext context) {
    if (_following) {
      return OutlinedButton.icon(
        onPressed: _loaded ? _toggleFollow : null,
        icon: const Icon(Icons.check_rounded),
        label: const AppText('Following'),
      );
    }

    return FilledButton.icon(
      onPressed: _loaded ? _toggleFollow : null,
      icon: const Icon(Icons.person_add_alt_1_rounded),
      label: const AppText('Follow'),
    );
  }
}
