import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import '../data/feed_store.dart';
import '../widgets/common.dart';
import '../widgets/post_translation.dart';
import 'talent_profile_screen.dart';

class _ListScaffold extends StatelessWidget {
  const _ListScaffold({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: SafeArea(
      bottom: false,
      child: PageFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back),
              label: AppText(context.l10n.workspaceback),
            ),
            const SizedBox(height: 4),
            AppText(
              title,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    ),
  );
}

Widget _messageCard(String message) => CardBox(
  child: Padding(padding: const EdgeInsets.all(20), child: AppText(message)),
);

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: AppText(message)));
}

String _initials(String name) {
  final initials = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
  return initials.isEmpty ? 'WF' : initials;
}

/// Users the signed-in account blocked, with an unblock action.
class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await ApiClient.instance.blockedUsers();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.noticeCouldNotLoadBlockedUsers;
        _loading = false;
      });
    }
  }

  Future<void> _unblock(Map<String, dynamic> item) async {
    final id = item['id'] as String? ?? '';
    try {
      await ApiClient.instance.unblockProfile(id);
      if (!mounted) return;
      setState(
        () => _items = [
          for (final entry in _items)
            if (entry['id'] != id) entry,
        ],
      );
      _snack(context, 'User unblocked');
    } on ApiException catch (error) {
      if (mounted) _snack(context, error.message);
    } catch (_) {
      if (mounted) _snack(context, 'Could not reach the server.');
    }
  }

  @override
  Widget build(BuildContext context) => _ListScaffold(
    title: context.l10n.settingsBlockedUsers,
    child: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? _messageCard(_error!)
        : _items.isEmpty
        ? _messageCard(context.l10n.settingsNoBlockedUsers)
        : Column(
            children: [
              for (final item in _items)
                CardBox(
                  child: ListTile(
                    leading: Avatar(
                      initials: _initials(item['name'] as String? ?? ''),
                    ),
                    title: AppText(
                      item['name'] as String? ?? context.l10n.enumUser,
                    ),
                    subtitle: AppText(item['headline'] as String? ?? ''),
                    trailing: TextButton(
                      onPressed: () => _unblock(item),
                      child: AppText(context.l10n.workspaceunblock),
                    ),
                  ),
                ),
            ],
          ),
  );
}

/// Talent profiles the signed-in account saved.
class SavedTalentScreen extends StatefulWidget {
  const SavedTalentScreen({super.key});

  @override
  State<SavedTalentScreen> createState() => _SavedTalentScreenState();
}

class _SavedTalentScreenState extends State<SavedTalentScreen> {
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await ApiClient.instance.savedProfiles();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.noticeCouldNotLoadSavedTalent;
        _loading = false;
      });
    }
  }

  void _open(Map<String, dynamic> item) {
    final person = item['user'] as Map<String, dynamic>? ?? const {};
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (routeContext) => TalentProfile(
          userId: person['id'] as String? ?? '',
          onMessage: () =>
              _snack(routeContext, context.l10n.messagesOpenToStart),
          onBack: () => Navigator.pop(routeContext),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _ListScaffold(
    title: context.l10n.settingsSavedTalent,
    child: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? _messageCard(_error!)
        : _items.isEmpty
        ? _messageCard('No saved talent yet.')
        : Column(
            children: [
              for (final item in _items)
                Builder(
                  builder: (context) {
                    final person =
                        item['user'] as Map<String, dynamic>? ?? const {};
                    final profile =
                        item['profile'] as Map<String, dynamic>? ?? const {};
                    final name = person['name'] as String? ?? 'Talent';
                    return CardBox(
                      child: ListTile(
                        leading: Avatar(initials: _initials(name)),
                        title: AppText(name),
                        subtitle: AppText(
                          [
                            profile['headline'] as String? ?? '',
                            (profile['skills'] as List<dynamic>? ?? const [])
                                .cast<String>()
                                .take(3)
                                .join(', '),
                          ].where((value) => value.isNotEmpty).join(' · '),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(item),
                      ),
                    );
                  },
                ),
            ],
          ),
  );
}

/// Posts the signed-in account saved, from `GET /me/saved-posts`.
class SavedPostsScreen extends StatefulWidget {
  const SavedPostsScreen({super.key});

  @override
  State<SavedPostsScreen> createState() => _SavedPostsScreenState();
}

class _SavedPostsScreenState extends State<SavedPostsScreen> {
  List<FeedPost> _items = const [];
  String? _nextCursor;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = true}) async {
    setState(() => _loading = true);
    try {
      final data = await ApiClient.instance.savedPosts(
        cursor: refresh ? null : _nextCursor,
      );
      final items = (data['items'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(FeedPost.fromJson)
          .toList();
      if (!mounted) return;
      setState(() {
        _items = refresh ? items : [..._items, ...items];
        _nextCursor = data['nextCursor'] as String?;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.noticeCouldNotLoadSavedPosts;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => _ListScaffold(
    title: context.l10n.settingsSavedPosts,
    child: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? _messageCard(_error!)
        : _items.isEmpty
        ? _messageCard('No saved posts yet.')
        : Column(
            children: [
              for (final post in _items)
                CardBox(
                  child: ListTile(
                    leading: Avatar(initials: post.initials),
                    title: AppText(post.authorName),
                    subtitle: PostTranslation(
                      postId: post.id,
                      text: post.displayBody,
                      style: const TextStyle(height: 1.4),
                    ),
                  ),
                ),
              if (_nextCursor != null)
                TextButton(
                  onPressed: () => _load(refresh: false),
                  child: AppText(context.l10n.feedloadMore),
                ),
            ],
          ),
  );
}
