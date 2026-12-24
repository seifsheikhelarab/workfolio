import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/api_client.dart';
import '../data/feed_store.dart';
import 'common.dart';
import 'post_comments.dart';
import 'post_translation.dart';

String _timeAgo(BuildContext context, DateTime time) {
  final elapsed = DateTime.now().difference(time);
  if (elapsed.inMinutes < 1) return context.l10n.timeJustNow;
  if (elapsed.inHours < 1) return context.l10n.minutesAgo(elapsed.inMinutes);
  if (elapsed.inDays < 1) return context.l10n.hoursAgo(elapsed.inHours);
  if (elapsed.inDays < 7) return context.l10n.daysAgo(elapsed.inDays);
  return DateFormat.yMMMd(
    Localizations.localeOf(context).toString(),
  ).format(time.toLocal());
}

class ServerPostCard extends StatelessWidget {
  const ServerPostCard({
    super.key,
    required this.post,
    required this.onMessage,
  });

  final FeedPost post;
  final ValueChanged<String> onMessage;

  Future<void> _menu(BuildContext context, String value) async {
    final l10n = context.l10n;
    try {
      switch (value) {
        case 'save':
          await FeedStore.instance.toggleSave(post);
          onMessage(post.saved ? l10n.feedPostUnsaved : l10n.feedPostSaved);
        case 'share':
          await Clipboard.setData(
            ClipboardData(
              text: l10n.feedSharePostText(post.authorName, post.displayBody),
            ),
          );
          onMessage(l10n.feedPostCopied);
        case 'report':
          await FeedStore.instance.report(post, 'Reported from feed');
          onMessage(l10n.feedReportSubmitted);
      }
    } on ApiException catch (error) {
      onMessage(error.message);
    } catch (_) {
      onMessage(l10n.serverUnreachable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(initials: post.initials),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: displayFont,
                        fontFamilyFallback: const ['Roboto', 'Arial'],
                        color: dark ? canvas : navy,
                      ),
                    ),
                    AppText(
                      post.authorHeadline.isEmpty
                          ? _timeAgo(context, post.createdAt)
                          : context.l10n.metaPair(
                              post.authorHeadline,
                              _timeAgo(context, post.createdAt),
                            ),
                      style: TextStyle(
                        color: dark ? orange : Colors.black45,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) => _menu(context, value),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'save',
                    child: AppText(
                      post.saved
                          ? context.l10n.unsavePost
                          : context.l10n.savePost,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'share',
                    child: AppText(context.l10n.copyPostLink),
                  ),
                  PopupMenuItem(
                    value: 'report',
                    child: AppText(context.l10n.reportPost),
                  ),
                ],
              ),
            ],
          ),
          if (post.repostAuthor != null) ...[
            const SizedBox(height: 8),
            AppText(
              context.l10n.feedRepostedBy('${post.repostAuthor}'),
              style: TextStyle(
                fontSize: 12,
                color: dark ? orange : Colors.black45,
              ),
            ),
          ],
          const SizedBox(height: 15),
          PostTranslation(
            postId: post.id,
            text: post.displayBody,
            style: TextStyle(height: 1.5, color: dark ? canvas : ink),
          ),
          if (post.imageKey != null) ...[
            const SizedBox(height: 14),
            Container(
              height: 185,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: sky.withValues(alpha: .12),
              ),
              child: const Center(
                child: Icon(Icons.image_outlined, size: 52, color: sky),
              ),
            ),
          ],
          const SizedBox(height: 13),
          const Divider(),
          Row(
            children: [
              InkWell(
                onTap: () => FeedStore.instance
                    .toggleLike(post)
                    .catchError(
                      (_) => onMessage(l10n.noticeCouldNotUpdateLike),
                    ),
                child: Row(
                  children: [
                    Icon(
                      post.liked ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: post.liked ? Colors.red : orange,
                    ),
                    const SizedBox(width: 6),
                    AppText(
                      '${post.likes}',
                      style: TextStyle(color: dark ? orange : Colors.black54),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              InkWell(
                onTap: () => FeedStore.instance
                    .toggleRepost(post)
                    .catchError((_) => onMessage(l10n.noticeCouldNotRepost)),
                child: Row(
                  children: [
                    Icon(
                      post.reposted ? Icons.repeat_rounded : Icons.repeat,
                      size: 20,
                      color: post.reposted ? sky : Colors.black45,
                    ),
                    const SizedBox(width: 6),
                    AppText(
                      '${post.reposts}',
                      style: TextStyle(color: dark ? orange : Colors.black54),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: PostCommentsButton(
                    postId: post.id,
                    postAuthor: post.authorName,
                  ),
                ),
              ),
              IconButton(
                tooltip: post.saved
                    ? context.l10n.unsavePost
                    : context.l10n.savePost,
                onPressed: () => FeedStore.instance
                    .toggleSave(post)
                    .catchError((_) => onMessage(l10n.noticeCouldNotSavePost)),
                icon: Icon(
                  post.saved ? Icons.bookmark : Icons.bookmark_border,
                  color: post.saved ? navy : Colors.black45,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ServerProjectPost extends StatelessWidget {
  const ServerProjectPost({
    super.key,
    required this.post,
    required this.onHire,
    required this.onMessage,
  });

  final FeedPost post;
  final ValueChanged<String> onHire;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(initials: post.initials, color: const Color(0xffffe3d8)),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: displayFont,
                        color: dark ? canvas : navy,
                      ),
                    ),
                    Text(
                      context.l10n.metaPair(
                        post.authorHeadline.isEmpty
                            ? context.l10n.feedprojectOpportunity
                            : post.authorHeadline,
                        _timeAgo(context, post.createdAt),
                      ),
                      style: TextStyle(
                        color: dark ? orange : Colors.black45,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PostTranslation(
            postId: post.id,
            text: post.displayBody,
            style: const TextStyle(height: 1.5),
          ),
          if (post.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [for (final tag in post.tags) Tag(tag)],
            ),
          ],
          const SizedBox(height: 13),
          const Divider(),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => FeedStore.instance
                    .toggleLike(post)
                    .catchError(
                      (_) => onMessage(l10n.noticeCouldNotUpdateLike),
                    ),
                icon: Icon(
                  post.liked ? Icons.favorite_rounded : Icons.favorite_border,
                  color: post.liked ? orange : null,
                ),
                label: AppText(
                  post.liked ? context.l10n.liked : context.l10n.like,
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => FeedStore.instance
                    .toggleRepost(post)
                    .catchError((_) => onMessage(l10n.noticeCouldNotRepost)),
                icon: Icon(
                  Icons.repeat_rounded,
                  color: post.reposted ? sky : null,
                ),
                label: AppText(
                  post.reposted ? context.l10n.reposted : context.l10n.repost,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 2, bottom: 8),
            child: PostCommentsButton(
              postId: post.id,
              postAuthor: post.authorName,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: AppText(
                  context.l10n.feedprojectOpportunity,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: displayFont,
                    color: dark ? canvas : navy,
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: () => onHire(post.authorId),
                child: AppText(context.l10n.exploreTalent),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final l10n = context.l10n;
                try {
                  await FeedStore.instance.toggleInterest(post);
                  onMessage(
                    post.interested
                        ? l10n.feedInterestRemoved
                        : l10n.feedInterestExpressed,
                  );
                } on ApiException catch (error) {
                  onMessage(error.message);
                } catch (_) {
                  onMessage(l10n.serverUnreachable);
                }
              },
              icon: Icon(
                post.interested ? Icons.check_circle : Icons.person_add_alt_1,
              ),
              label: AppText(
                post.interested
                    ? context.l10n.interested
                    : context.l10n.imInterested,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
