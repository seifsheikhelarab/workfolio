import 'package:material_ui/material_ui.dart';

import '../../widgets/common.dart';

/// Work-mode filter bottom sheet. Pops the chosen mode, or `null` on close.
class JobFiltersSheet extends StatefulWidget {
  const JobFiltersSheet({super.key, required this.initialMode});

  final String initialMode;

  @override
  State<JobFiltersSheet> createState() => _JobFiltersSheetState();
}

class _JobFiltersSheetState extends State<JobFiltersSheet> {
  late String _mode = widget.initialMode;

  @override
  Widget build(BuildContext context) => GlassSurface(
    radius: 24,
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                context.l10n.jobsfilter,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppText(
            context.l10n.jobsworkMode,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: ['All', 'Remote', 'On-site', 'Hybrid'].map((mode) {
              final selected = _mode == mode;
              return ChoiceChip(
                label: AppText(mode),
                selected: selected,
                onSelected: (_) => setState(() => _mode = mode),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, 'All'),
                  child: AppText(context.l10n.jobsreset),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, _mode),
                  child: AppText(context.l10n.jobsapplyFilters),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );
}
