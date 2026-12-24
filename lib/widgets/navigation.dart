import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../data/account_store.dart';
import '../data/activity_store.dart';
import 'common.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.compact,
    required this.current,
    required this.onSelect,
    required this.search,
  });

  final bool compact;
  final Section current;
  final ValueChanged<Section> onSelect;
  final TextEditingController search;

  static const _items =
      <
        (
          Section,
          String Function(AppLocalizations),
          String Function(AppLocalizations),
          IconData,
        )
      >[
        (Section.feed, _feedLabel, _homeTooltip, Icons.grid_view_rounded),
        (Section.jobs, _jobsLabel, _jobsLabel, Icons.business_center_outlined),
        (
          Section.hiring,
          _hireLabel,
          _hireTalentTooltip,
          Icons.people_alt_outlined,
        ),
        (
          Section.messages,
          _messagesLabel,
          _messagesLabel,
          Icons.chat_bubble_outline_rounded,
        ),
        (
          Section.consultations,
          _consultLabel,
          _consultationsTooltip,
          Icons.support_agent_rounded,
        ),
      ];

  static String _feedLabel(AppLocalizations l) => l.navFeed;
  static String _homeTooltip(AppLocalizations l) => l.navHome;
  static String _jobsLabel(AppLocalizations l) => l.navJobs;
  static String _hireLabel(AppLocalizations l) => l.navHire;
  static String _hireTalentTooltip(AppLocalizations l) => l.navHireTalent;
  static String _messagesLabel(AppLocalizations l) => l.navMessages;
  static String _consultLabel(AppLocalizations l) => l.navConsult;
  static String _consultationsTooltip(AppLocalizations l) => l.navConsultations;
  static String _businessLabel(AppLocalizations l) => l.navBusinessSuite;
  static String _businessProTooltip(AppLocalizations l) =>
      l.navBusinessSuitePro;
  static String _adminLabel(AppLocalizations l) => l.navAdmin;
  static String _adminConsoleTooltip(AppLocalizations l) => l.navAdminConsole;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 24,
        12,
        compact ? 12 : 24,
        10,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          enabled: !isPhone(context),
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            height: compact ? 112 : 76,
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: dark
                    ? [
                        const Color(0xfff4f8ff).withValues(alpha: .19),
                        const Color(0xff182536).withValues(alpha: .48),
                        const Color(0xff182536).withValues(alpha: .34),
                      ]
                    : [
                        Colors.white.withValues(alpha: .52),
                        const Color(0xffe8f5ff).withValues(alpha: .20),
                        Colors.white.withValues(alpha: .32),
                      ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: Colors.white.withValues(alpha: dark ? .30 : .85),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x100f357d),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                compact
                    ? Column(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const BrandMark(size: 35),
                                const SizedBox(width: 9),
                                AppText(
                                  context.l10n.authworkfolio,
                                  style: TextStyle(
                                    color: dark ? canvas : navy,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 19,
                                    letterSpacing: -.6,
                                    fontFamily: displayFont,
                                  ),
                                ),
                                const Spacer(),
                                _action(
                                  context,
                                  Icons.search_rounded,
                                  context.l10n.navSearch,
                                  () => onSelect(Section.search),
                                  dark,
                                ),
                                _notificationAction(context, dark),
                                _action(
                                  context,
                                  Icons.settings_outlined,
                                  context.l10n.navSettings,
                                  () => onSelect(Section.settings),
                                  dark,
                                ),
                                const SizedBox(width: 5),
                                _profileAction(context, 34),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 48,
                            child: _navigation(context, dark, compact: true),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          const BrandMark(size: 36),
                          const SizedBox(width: 9),
                          AppText(
                            context.l10n.authworkfolio,
                            style: TextStyle(
                              color: dark ? canvas : navy,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.7,
                              fontFamily: displayFont,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(child: _navigation(context, dark)),
                          if (width >= 1120) ...[
                            const SizedBox(width: 10),
                            _searchField(context, dark),
                          ] else
                            _action(
                              context,
                              Icons.search_rounded,
                              context.l10n.navSearch,
                              () => onSelect(Section.search),
                              dark,
                            ),
                          const SizedBox(width: 5),
                          _notificationAction(context, dark),
                          _action(
                            context,
                            Icons.settings_outlined,
                            context.l10n.navSettings,
                            () => onSelect(Section.settings),
                            dark,
                          ),
                          const SizedBox(width: 7),
                          _profileAction(context, 36),
                        ],
                      ),
                Positioned(
                  top: 0,
                  left: 26,
                  right: 26,
                  child: IgnorePointer(
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0),
                            Colors.white.withValues(alpha: dark ? .55 : .95),
                            Colors.white.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navigation(BuildContext context, bool dark, {bool compact = false}) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item
                in [
                  if (AccountStore.instance.rolePolicy.allowedSections.contains(
                    Section.business,
                  ))
                    (
                      Section.business,
                      _businessLabel,
                      _businessProTooltip,
                      Icons.dashboard_outlined,
                    ),
                  if (AccountStore.instance.rolePolicy.allowedSections.contains(
                    Section.admin,
                  ))
                    (
                      Section.admin,
                      _adminLabel,
                      _adminConsoleTooltip,
                      Icons.admin_panel_settings_outlined,
                    ),
                  ..._items,
                ].where(
                  (item) => AccountStore.instance.rolePolicy.allowedSections
                      .contains(item.$1),
                ))
              _TopNavLink(
                icon: item.$4,
                label: item.$2(context.l10n),
                tooltip: item.$3(context.l10n),
                active: current == item.$1,
                dark: dark,
                compact: compact,
                onTap: () => onSelect(item.$1),
              ),
          ],
        ),
      );

  Widget _searchField(BuildContext context, bool dark) => Container(
    width: 190,
    height: 40,
    decoration: BoxDecoration(
      color: (dark ? const Color(0xff101722) : Colors.white).withValues(
        alpha: .28,
      ),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(
        color: (dark ? Colors.white : navy).withValues(alpha: .09),
      ),
    ),
    child: TextField(
      controller: search,
      onSubmitted: (_) => onSelect(Section.search),
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 19,
          color: dark ? sky : navy.withValues(alpha: .62),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 48,
          minHeight: 40,
        ),
        hintText: context.l10n.navSearchWorkfolio,
        hintStyle: TextStyle(
          fontSize: 12,
          color: dark
              ? canvas.withValues(alpha: .6)
              : ink.withValues(alpha: .6),
        ),
        border: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
      ),
    ),
  );

  Widget _action(
    BuildContext context,
    IconData icon,
    String tooltip,
    VoidCallback onTap,
    bool dark,
  ) => IconButton(
    tooltip: tooltip,
    visualDensity: VisualDensity.compact,
    onPressed: onTap,
    icon: Icon(icon, size: 20, color: dark ? sky : navy),
  );

  Widget _profileAction(BuildContext context, double size) => Tooltip(
    message: context.l10n.navMyProfile,
    child: Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: () => onSelect(Section.profile),
        customBorder: const CircleBorder(),
        child: Avatar(
          initials: AccountStore.instance.name.trim().isEmpty
              ? 'HN'
              : AccountStore.instance.name
                    .trim()
                    .split(RegExp(r'\s+'))
                    .where((part) => part.isNotEmpty)
                    .take(2)
                    .map((part) => part[0].toUpperCase())
                    .join(),
          size: size,
        ),
      ),
    ),
  );

  Widget _notificationAction(BuildContext context, bool dark) =>
      ValueListenableBuilder<int>(
        valueListenable: ActivityStore.instance.unreadCount,
        builder: (context, unread, _) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              _action(
                context,
                Icons.notifications_none_rounded,
                unread > 0
                    ? context.l10n.navNotificationsUnread(unread)
                    : context.l10n.navNotifications,
                () => onSelect(Section.notifications),
                dark,
              ),
              if (unread > 0)
                Positioned(
                  top: 6,
                  right: 7,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          );
        },
      );
}

class _TopNavLink extends StatelessWidget {
  const _TopNavLink({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.active,
    required this.dark,
    required this.compact,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final bool active;
  final bool dark;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: AnimatedScale(
        scale: active ? 1.03 : 1,
        duration: const Duration(milliseconds: 190),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(15),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: label.isEmpty
                    ? (compact ? 12 : 11)
                    : compact
                    ? 10
                    : 9,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: active
                    ? (dark
                          ? sky.withValues(alpha: .16)
                          : navy.withValues(alpha: .08))
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: compact ? 16 : 15,
                    color: active
                        ? (dark ? sky : navy)
                        : (dark
                              ? canvas.withValues(alpha: .78)
                              : ink.withValues(alpha: .76)),
                  ),
                  if (label.isNotEmpty) ...[
                    const SizedBox(width: 5),
                    AppText(
                      label,
                      style: TextStyle(
                        fontSize: compact ? 11 : 10.5,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active
                            ? (dark ? canvas : navy)
                            : (dark
                                  ? canvas.withValues(alpha: .78)
                                  : ink.withValues(alpha: .82)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
