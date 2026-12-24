import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../data/activity_store.dart';
import '../data/api_client.dart';
import '../widgets/common.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<ActivityNotification>? _items;
  String? _nextCursor;
  int _unread = 0;
  String? _error;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? cursor, bool append = false}) async {
    if (append) setState(() => _loadingMore = true);
    try {
      final data = await ApiClient.instance.notifications(cursor: cursor);
      final items = (data['items'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(ActivityNotification.fromServerJson)
          .toList();
      final unread =
          (data['unread'] as num?)?.toInt() ??
          items.where((item) => item.unread).length;
      if (!mounted) return;
      setState(() {
        _items = append ? [...?_items, ...items] : items;
        _nextCursor = data['nextCursor'] as String?;
        _unread = unread;
        _loadingMore = false;
        _error = null;
      });
      ActivityStore.instance.replaceAll(_items!);
      ActivityStore.instance.setServerUnread(unread);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingMore = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingMore = false;
        _error = context.l10n.noticeCouldNotLoadNotifications;
      });
    }
  }

  Future<void> _markRead(ActivityNotification item) async {
    if (!item.unread) return;
    try {
      final data = await ApiClient.instance.markNotificationRead(item.id);
      if (!mounted) return;
      setState(() {
        _items = [
          for (final entry in _items ?? const <ActivityNotification>[])
            entry.id == item.id ? entry.copyWith(unread: false) : entry,
        ];
        _unread = (data['unread'] as num?)?.toInt() ?? _unread - 1;
      });
      ActivityStore.instance.replaceAll(_items!);
      ActivityStore.instance.setServerUnread(_unread);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(error.message)));
    }
  }

  Future<void> _markAllRead() async {
    final items = _items;
    if (items == null) return;
    try {
      await ApiClient.instance.markNotificationsRead();
      if (!mounted) return;
      setState(() {
        _items = [for (final item in items) item.copyWith(unread: false)];
        _unread = 0;
      });
      ActivityStore.instance.replaceAll(_items!);
      ActivityStore.instance.setServerUnread(0);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(
            context.l10n.notificationscouldNotMarkNotificationsRead,
          ),
        ),
      );
    }
  }

  IconData _iconFor(String kind) => switch (kind) {
    'like' => Icons.favorite_rounded,
    'repost' => Icons.repeat_rounded,
    'follow' => Icons.person_add_alt_1_rounded,
    'comment' => Icons.mode_comment_rounded,
    'comment_reply' => Icons.reply_rounded,
    'comment_reaction' => Icons.add_reaction_rounded,
    'message' => Icons.chat_bubble_outline_rounded,
    _ => Icons.notifications_rounded,
  };

  String _timeAgo(DateTime time) {
    final elapsed = DateTime.now().difference(time);
    if (elapsed.inMinutes < 1) return context.l10n.timeJustNow;
    if (elapsed.inHours < 1) {
      return context.l10n.timeShortMinutes(elapsed.inMinutes);
    }
    if (elapsed.inDays < 1) {
      return context.l10n.timeShortHours(elapsed.inHours);
    }
    if (elapsed.inDays < 7) {
      return context.l10n.timeShortDays(elapsed.inDays);
    }
    return DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    ).format(time.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final items = _items;

    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  _unread > 0 ? 'Notifications ($_unread)' : 'Notifications',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                    color: dark ? canvas : navy,
                  ),
                ),
              ),
              TextButton(
                onPressed: items == null ? null : _markAllRead,
                child: AppText(context.l10n.notificationsmarkAllRead),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppText(
            context.l10n.notificationslikesRepostsCommentsReactionsFollows,
            style: TextStyle(color: dark ? orange : Colors.black54),
          ),
          const SizedBox(height: 18),
          if (_error != null)
            CardBox(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(child: AppText(_error!)),
              ),
            )
          else if (items == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (items.isEmpty)
            CardBox(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(child: AppText(context.l10n.emptyAllCaughtUp)),
              ),
            )
          else
            Column(
              children: [
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassSurface(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: ListTile(
                          tileColor: Colors.transparent,
                          onTap: item.unread ? () => _markRead(item) : null,
                          leading: CircleAvatar(
                            backgroundColor: item.kind == 'like'
                                ? orange.withValues(alpha: .14)
                                : sky.withValues(alpha: .2),
                            child: Icon(
                              _iconFor(item.kind),
                              color: item.kind == 'like' ? orange : navy,
                            ),
                          ),
                          title: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: item.actor,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(text: ' ${item.message}'),
                              ],
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: AppText(_timeAgo(item.createdAt)),
                          ),
                          trailing: item.unread
                              ? Container(
                                  width: 9,
                                  height: 9,
                                  decoration: const BoxDecoration(
                                    color: sky,
                                    shape: BoxShape.circle,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                if (_nextCursor != null)
                  TextButton(
                    onPressed: _loadingMore
                        ? null
                        : () => _load(cursor: _nextCursor, append: true),
                    child: AppText(
                      _loadingMore ? 'Loading...' : 'Load more notifications',
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
