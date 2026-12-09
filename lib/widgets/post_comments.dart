import 'package:flutter/material.dart';

import '../data/post_comment_store.dart';
import 'common.dart';

class PostCommentsButton extends StatelessWidget {
  const PostCommentsButton({
    super.key,
    required this.postId,
    required this.postAuthor,
  });

  final String postId;
  final String postAuthor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final store = PostCommentStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => _PostCommentsSheet(
            postId: postId,
            postAuthor: postAuthor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.mode_comment_outlined,
              size: 19,
              color: dark ? sky : Colors.black45,
            ),
            const SizedBox(width: 6),
            AppText(
              '${store.commentsFor(postId).length} comments',
              style: TextStyle(
                color: dark ? orange : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostCommentsSheet extends StatefulWidget {
  const _PostCommentsSheet({required this.postId, required this.postAuthor});

  final String postId;
  final String postAuthor;

  @override
  State<_PostCommentsSheet> createState() => _PostCommentsSheetState();
}

class _PostCommentsSheetState extends State<_PostCommentsSheet> {
  final _controller = TextEditingController();
  static const _reactionChoices = <(String, String)>[
    ('Like', '👍'),
    ('Love', '❤️'),
    ('Appreciate', '👏'),
    ('Laugh', '😂'),
  ];

  @override
  void initState() {
    super.initState();
    PostCommentStore.instance.loadComments(widget.postId);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    await PostCommentStore.instance.addComment(
      postId: widget.postId,
      postAuthor: widget.postAuthor,
      text: text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final store = PostCommentStore.instance;
    return SafeArea(
      top: false,
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: GlassSurface(
          radius: 22,
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .68,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 17, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppText(
                          'Comments',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: dark ? canvas : navy,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: appString(context, 'Close comments'),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Divider(
                    height: 1,
                    color: dark ? Colors.white24 : navy.withValues(alpha: .12)),
                Expanded(
                  child: AnimatedBuilder(
                    animation: store,
                    builder: (context, _) {
                      final comments = store.commentsFor(widget.postId);
                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: comments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          final comment = comments[index];
                          return _CommentTile(
                            comment: comment,
                            postId: widget.postId,
                            postAuthor: widget.postAuthor,
                            choices: _reactionChoices,
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            hintText: appString(context, 'Write a comment...'),
                            filled: true,
                            fillColor: dark
                                ? const Color(0xff202b3a).withValues(alpha: .62)
                                : Colors.white.withValues(alpha: .48),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 11),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: appString(context, 'Add comment'),
                        onPressed: _submit,
                        icon: const Icon(Icons.send_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: dark ? sky : navy,
                          foregroundColor:
                              dark ? const Color(0xff101722) : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.postId,
    required this.postAuthor,
    required this.choices,
  });

  final PostComment comment;
  final String postId;
  final String postAuthor;
  final List<(String, String)> choices;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final store = PostCommentStore.instance;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          tileColor: Colors.transparent,
          leading: Avatar(
            initials: comment.author == 'Hanna N.'
                ? 'HN'
                : comment.author
                    .split(' ')
                    .take(2)
                    .map((part) => part[0])
                    .join()
                    .toUpperCase(),
            size: 38,
          ),
          title: Text(comment.author,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(comment.text,
                    style: TextStyle(color: dark ? canvas : ink)),
                if (comment.reactions.isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 5,
                    children: [
                      for (final (reaction, emoji) in choices)
                        if ((comment.reactions[reaction] ?? 0) > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: sky.withValues(alpha: .16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: AppText(
                              '$emoji ${comment.reactions[reaction]}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          trailing: PopupMenuButton<String>(
            tooltip: appString(context, 'React to comment'),
            icon: AppText(
              _emojiFor(comment.myReaction) ?? '☺',
              style: TextStyle(
                fontSize: 22,
                color: dark ? sky : navy,
              ),
            ),
            itemBuilder: (_) => [
              for (final (reaction, emoji) in choices)
                PopupMenuItem(
                  value: reaction,
                  child: AppText('$emoji  $reaction'),
                ),
            ],
            onSelected: (reaction) => store.setReaction(
              postId: postId,
              postAuthor: postAuthor,
              commentId: comment.id,
              reaction: reaction,
            ),
          ),
        ),
      ),
    );
  }

  String? _emojiFor(String? reaction) {
    if (reaction == null) return null;
    for (final (name, emoji) in choices) {
      if (name == reaction) return emoji;
    }
    return null;
  }
}
