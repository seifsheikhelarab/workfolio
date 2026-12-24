import 'package:material_ui/material_ui.dart';

import '../../data/profile_content_store.dart';
import '../../widgets/common.dart';

/// Media and portfolio section of the profile page.
class ProfilePortfolioSection extends StatelessWidget {
  const ProfilePortfolioSection({
    super.key,
    required this.projects,
    required this.mediaPhotos,
    required this.onMediaPhotosChanged,
    required this.onUpload,
    required this.onDownloadFile,
  });

  final List<Map<String, String>> projects;
  final bool mediaPhotos;
  final ValueChanged<bool> onMediaPhotosChanged;
  final VoidCallback onUpload;
  final Future<void> Function(ProfileContentEntry entry) onDownloadFile;

  static const _projectColors = [
    Color(0xffaad0d4),
    Color(0xffe5ad87),
    Color(0xffbcc9e9),
  ];

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            context.l10n.profilemediaPortfolio,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
            ),
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ChoiceChip(
                label: AppText(context.l10n.profilephotos),
                selected: mediaPhotos,
                onSelected: (_) => onMediaPhotosChanged(true),
              ),
              ChoiceChip(
                label: AppText(context.l10n.profilefiles),
                selected: !mediaPhotos,
                onSelected: (_) => onMediaPhotosChanged(false),
              ),
              OutlinedButton.icon(
                onPressed: onUpload,
                icon: const Icon(Icons.add),
                label: AppText(context.l10n.profileuploadMedia),
              ),
            ],
          ),
          const SizedBox(height: 13),
          if (mediaPhotos && projects.isNotEmpty)
            LayoutBuilder(
              builder: (context, constraints) {
                final isSmall = constraints.maxWidth < 500;

                return isSmall
                    ? Column(
                        children: List.generate(
                          projects.length,
                          (index) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _portfolioCard(context, index),
                          ),
                        ),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(
                          projects.length,
                          (index) => Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: index == 2 ? 0 : 10,
                              ),
                              child: _portfolioCard(context, index),
                            ),
                          ),
                        ),
                      );
              },
            ),
          AnimatedBuilder(
            animation: ProfileContentStore.instance,
            builder: (context, _) {
              final added = ProfileContentStore.instance.portfolioEntries
                  .where(
                    (entry) => mediaPhotos
                        ? entry.fileName == null
                        : entry.fileName != null,
                  )
                  .toList();
              if (added.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: AppText(
                    mediaPhotos
                        ? context.l10n.profileNoPhotosUploaded
                        : context.l10n.profileNoFilesUploaded,
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final tileWidth = constraints.maxWidth < 450
                        ? constraints.maxWidth
                        : (constraints.maxWidth - 20) / 3;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final entry in added)
                          SizedBox(
                            width: tileWidth,
                            child: _portfolioEntryTile(context, entry),
                          ),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _portfolioEntryTile(BuildContext context, ProfileContentEntry entry) =>
      CardBox(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: entry.imageBytes == null
                  ? Container(
                      height: 125,
                      color: const Color(0xffdcebf5),
                      child: Center(
                        child: Icon(
                          entry.fileName == null
                              ? Icons.work_outline_rounded
                              : Icons.insert_drive_file_outlined,
                          color: navy,
                          size: 35,
                        ),
                      ),
                    )
                  : Image.memory(
                      entry.imageBytes!,
                      height: 125,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: AppText(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  onSelected: (_) =>
                      ProfileContentStore.instance.togglePin(entry.id),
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
            if (entry.fileName != null) ...[
              Text(
                entry.fileName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              TextButton.icon(
                onPressed: () => onDownloadFile(entry),
                icon: const Icon(Icons.download_outlined),
                label: AppText(context.l10n.profiledownloadFile),
              ),
            ],
          ],
        ),
      );

  Widget _portfolioCard(BuildContext context, int index) {
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: () => _showProject(context, index),
      child: PortfolioTile(
        title: projects[index]['title']!,
        color: _projectColors[index % _projectColors.length],
      ),
    );
  }

  void _showProject(BuildContext context, int index) {
    final project = projects[index];

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _projectColors[index % _projectColors.length],
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Icon(
                  Icons.dashboard_customize_outlined,
                  color: (Theme.of(context).brightness == Brightness.dark
                      ? sky
                      : Colors.white),
                  size: 55,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              project['category']!,
              style: TextStyle(
                color: (Theme.of(context).brightness == Brightness.dark
                    ? orange
                    : ink.withValues(alpha: .72)),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              project['title']!,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: (Theme.of(context).brightness == Brightness.dark
                    ? canvas
                    : navy),
                fontFamily: displayFont,
              ),
            ),
            const SizedBox(height: 12),
            Text(project['description']!),
            const SizedBox(height: 12),
            AppText(
              context.l10n.profileTools('${project['tools']}'),
              style: TextStyle(
                fontSize: 12,
                color: (Theme.of(context).brightness == Brightness.dark
                    ? canvas
                    : ink),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: AppText(context.l10n.profileclose),
          ),
        ],
      ),
    );
  }
}

class PortfolioTile extends StatelessWidget {
  const PortfolioTile({super.key, required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 125,
          width: double.infinity,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Center(
            child: Icon(
              Icons.dashboard_customize_outlined,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? sky
                  : Colors.white),
              size: 40,
            ),
          ),
        ),
        const SizedBox(height: 7),
        AppText(
          title,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
