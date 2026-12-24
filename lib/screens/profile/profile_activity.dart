import 'package:material_ui/material_ui.dart';

import '../../data/profile_content_store.dart';
import '../../widgets/common.dart';
import '../../widgets/post_comments.dart';

/// One post, repost or portfolio entry on the profile activity list.
class ProfileActivityCard extends StatelessWidget {
  const ProfileActivityCard({
    super.key,
    required this.entry,
    required this.authorName,
    required this.onDownloadFile,
  });

  final ProfileContentEntry entry;
  final String authorName;
  final Future<void> Function(ProfileContentEntry entry) onDownloadFile;

  @override
  Widget build(BuildContext context) => CardBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              entry.kind == 'repost'
                  ? Icons.repeat_rounded
                  : entry.kind == 'portfolio'
                  ? Icons.work_outline_rounded
                  : Icons.person_outline_rounded,
              color: sky,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppText(
                entry.kind == 'repost'
                    ? context.l10n.profileRepostedPost(entry.author)
                    : entry.kind == 'portfolio'
                    ? entry.title
                    : context.l10n.profileYourPost,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'pin') {
                  ProfileContentStore.instance.togglePin(entry.id);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'pin',
                  child: AppText(
                    entry.pinned
                        ? context.l10n.profileUnpin
                        : context.l10n.profilePinToProfile,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (entry.imageBytes != null) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Image.memory(
              entry.imageBytes!,
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
        ],
        if (entry.fileName != null)
          TextButton.icon(
            onPressed: () => onDownloadFile(entry),
            icon: const Icon(Icons.download_outlined),
            label: Text(entry.fileName!, overflow: TextOverflow.ellipsis),
          ),
        if (entry.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          AppText(entry.text),
        ],
        if (entry.kind == 'post' ||
            (entry.kind == 'repost' && entry.sourceId.isNotEmpty)) ...[
          const SizedBox(height: 10),
          PostCommentsButton(
            postId: entry.kind == 'repost' ? entry.sourceId : entry.id,
            postAuthor: entry.author.isEmpty ? authorName : entry.author,
          ),
        ],
      ],
    ),
  );
}
