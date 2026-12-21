import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/account_store.dart';
import '../data/api_client.dart';
import '../widgets/common.dart';
import 'settings/settings_detail_screens.dart';
import 'saved_lists_screen.dart';
import 'push_devices_screen.dart';
import '../data/individual_terms.dart';
import 'individual_terms_screen.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.textScale,
    required this.onTextScaleChanged,
    required this.language,
    required this.onLanguageChanged,
    required this.darkMode,
    required this.onDarkModeChanged,
    this.onLoggedOut,
  });

  final double textScale;
  final ValueChanged<double> onTextScaleChanged;

  final String language;
  final ValueChanged<String> onLanguageChanged;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final VoidCallback? onLoggedOut;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool emailUpdates = true;
  bool pushNotifications = true;
  bool messagesOnly = false;

  bool profileVisible = true;
  bool showAvailability = true;

  bool _loading = true;

  String get fontSizeValue {
    if (widget.textScale < .95) return 'Small';
    if (widget.textScale > 1.05) return 'Large';
    return 'Medium';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      emailUpdates = p.getBool('settings_email_updates') ?? true;
      pushNotifications = p.getBool('settings_push_notifications') ?? true;
      messagesOnly = p.getBool('settings_messages_only') ?? false;

      profileVisible = p.getBool('settings_profile_visible') ?? true;
      showAvailability = p.getBool('settings_show_availability') ?? true;

      _loading = false;
    });
  }

  static const Map<String, String> _serverFields = {
    'settings_email_updates': 'emailUpdates',
    'settings_push_notifications': 'pushNotifications',
    'settings_messages_only': 'messagesOnly',
    'settings_profile_visible': 'profileVisible',
    'settings_show_availability': 'showAvailability',
  };

  Future<void> _saveBool(String key, bool value, VoidCallback update) async {
    setState(update);

    final p = await SharedPreferences.getInstance();
    await p.setBool(key, value);

    final field = _serverFields[key];
    if (field == null) return;
    try {
      await ApiClient.instance.updateSettings({field: value});
    } catch (_) {
      // Local value stays; only the toggled field is synced.
    }
  }

  void _open(Widget page) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => page,
    );
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return PageFrame(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          final isWide = availableWidth >= 850;
          const spacing = 22.0;

          final sectionWidth = isWide
              ? (availableWidth - spacing) / 2
              : availableWidth;

          return SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  l10n.settingsTitle,
                  style: TextStyle(
                    fontSize: 28,
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? canvas
                        : navy),
                    fontWeight: FontWeight.w800,
                    fontFamily: displayFont,
                    fontFamilyFallback: const ['Roboto', 'Arial'],
                  ),
                ),
                const SizedBox(height: 7),
                AppText(
                  l10n.settingsDescription,
                  style: TextStyle(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? orange
                        : Colors.black54),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 26),
                Wrap(
                  spacing: spacing,
                  runSpacing: 25,
                  children: [
                    SizedBox(
                      width: sectionWidth,
                      child: _section(
                        l10n.settingsAccount,
                        l10n.settingsAccountSub,
                        Column(
                          children: [
                            _tile(
                              Icons.person_outline,
                              l10n.settingsPersonal,
                              l10n.settingsPersonalSub,
                              () => _open(PersonalInfoScreen(arabic: arabic)),
                            ),
                            _divider(),
                            _tile(
                              Icons.lock_outline,
                              l10n.settingsSecurity,
                              l10n.settingsSecuritySub,
                              () => _open(SecurityScreen(arabic: arabic)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: sectionWidth,
                      child: _section(
                        l10n.settingsNotifications,
                        l10n.settingsNotificationsSub,
                        Column(
                          children: [
                            _switch(
                              Icons.notifications_active_outlined,
                              l10n.settingsPush,
                              l10n.settingsPushSub,
                              pushNotifications,
                              (v) => _saveBool(
                                'settings_push_notifications',
                                v,
                                () => pushNotifications = v,
                              ),
                            ),
                            _divider(),
                            _switch(
                              Icons.email_outlined,
                              l10n.settingsEmail,
                              l10n.settingsEmailSub,
                              emailUpdates,
                              (v) => _saveBool(
                                'settings_email_updates',
                                v,
                                () => emailUpdates = v,
                              ),
                            ),
                            _divider(),
                            _switch(
                              Icons.chat_bubble_outline,
                              l10n.settingsMessagesOnly,
                              l10n.settingsMessagesOnlySub,
                              messagesOnly,
                              (v) => _saveBool(
                                'settings_messages_only',
                                v,
                                () => messagesOnly = v,
                              ),
                            ),
                            _divider(),
                            _tile(
                              Icons.devices_other,
                              l10n.settingsPushDevices,
                              l10n.settingsPushDevicesSub,
                              () => _open(const PushDevicesDialog()),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: sectionWidth,
                      child: _section(
                        l10n.settingsPrivacy,
                        l10n.settingsPrivacySub,
                        Column(
                          children: [
                            _switch(
                              Icons.visibility_outlined,
                              l10n.settingsPublicProfile,
                              l10n.settingsPublicProfileSub,
                              profileVisible,
                              (v) => _saveBool(
                                'settings_profile_visible',
                                v,
                                () => profileVisible = v,
                              ),
                            ),
                            _divider(),
                            _switch(
                              Icons.work_outline,
                              l10n.settingsAvailability,
                              l10n.settingsAvailabilitySub,
                              showAvailability,
                              (v) => _saveBool(
                                'settings_show_availability',
                                v,
                                () => showAvailability = v,
                              ),
                            ),
                            _divider(),
                            _tile(
                              Icons.block,
                              l10n.settingsBlockedUsers,
                              l10n.settingsBlockedUsersSub,
                              () => _push(const BlockedUsersScreen()),
                            ),
                            _divider(),
                            _tile(
                              Icons.bookmark_outline,
                              l10n.settingsSavedTalent,
                              l10n.settingsSavedTalentSub,
                              () => _push(const SavedTalentScreen()),
                            ),
                            _divider(),
                            _tile(
                              Icons.bookmarks_outlined,
                              l10n.settingsSavedPosts,
                              l10n.settingsSavedPostsSub,
                              () => _push(const SavedPostsScreen()),
                            ),
                            _divider(),
                            _tile(
                              Icons.privacy_tip_outlined,
                              l10n.settingsPrivacyPolicy,
                              l10n.settingsPrivacyPolicySub,
                              () => _open(
                                SettingsPopup(
                                  title: l10n.settingsPrivacyPolicyTitle,
                                  child: const TermsSections(chatPrivacyTerms),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: sectionWidth,
                      child: _section(
                        l10n.settingsPreferences,
                        l10n.settingsPreferencesSub,
                        Column(
                          children: [
                            SwitchListTile(
                              secondary: Icon(
                                widget.darkMode
                                    ? Icons.dark_mode_outlined
                                    : Icons.light_mode_outlined,
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? sky
                                    : navy),
                              ),
                              title: AppText(l10n.settingsDarkMode),
                              subtitle: AppText(
                                widget.darkMode
                                    ? l10n.settingsDarkAppearance
                                    : l10n.settingsLightAppearance,
                              ),
                              value: widget.darkMode,
                              onChanged: widget.onDarkModeChanged,
                            ),
                            _divider(),
                            ListTile(
                              leading: Icon(
                                Icons.language,
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? sky
                                    : navy),
                              ),
                              title: AppText(l10n.settingsLanguage),
                              subtitle: AppText(widget.language),
                              trailing: DropdownButton<String>(
                                value: widget.language,
                                underline: const SizedBox.shrink(),
                                items: [
                                  DropdownMenuItem(
                                    value: 'English',
                                    child: AppText(l10n.languageEnglish),
                                  ),
                                  DropdownMenuItem(
                                    value: 'العربية',
                                    child: AppText(l10n.languageArabic),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v != null) {
                                    widget.onLanguageChanged(v);
                                  }
                                },
                              ),
                            ),
                            _divider(),
                            ListTile(
                              leading: Icon(
                                Icons.format_size,
                                color:
                                    (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? sky
                                    : navy),
                              ),
                              title: AppText(l10n.settingsFontSize),
                              subtitle: AppText(l10n.settingsFontSizeSub),
                              trailing: DropdownButton<String>(
                                value: fontSizeValue,
                                underline: const SizedBox.shrink(),
                                items: [
                                  DropdownMenuItem(
                                    value: 'Small',
                                    child: AppText(l10n.settingsSmall),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Medium',
                                    child: AppText(l10n.settingsMedium),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Large',
                                    child: AppText(l10n.settingsLarge),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v == null) return;

                                  const scales = {
                                    'Small': .9,
                                    'Medium': 1.0,
                                    'Large': 1.15,
                                  };

                                  widget.onTextScaleChanged(scales[v]!);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: sectionWidth,
                      child: _section(
                        l10n.settingsSupport,
                        l10n.settingsSupportSub,
                        Column(
                          children: [
                            _tile(
                              Icons.help_outline,
                              l10n.settingsHelp,
                              l10n.settingsHelpSub,
                              () => _open(HelpCenterScreen(arabic: arabic)),
                            ),
                            _divider(),
                            _tile(
                              Icons.feedback_outlined,
                              l10n.settingsFeedback,
                              l10n.settingsFeedbackSub,
                              () => _open(FeedbackScreen(arabic: arabic)),
                            ),
                            _divider(),
                            _tile(
                              Icons.info_outline,
                              l10n.settingsAbout,
                              l10n.versionValue,
                              () => _open(AboutScreen(arabic: arabic)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                Wrap(
                  spacing: 15,
                  runSpacing: 5,
                  children: [
                    TextButton.icon(
                      onPressed: () => _confirm(
                        title: l10n.settingsLogoutTitle,
                        message: l10n.settingsLogoutMessage,
                        confirm: l10n.settingsLogout,
                        action: () async {
                          try {
                            await AccountStore.instance.signOut();
                          } finally {
                            widget.onLoggedOut?.call();
                          }
                        },
                      ),
                      icon: Icon(
                        Icons.logout,
                        color: (Theme.of(context).brightness == Brightness.dark
                            ? sky
                            : orange),
                      ),
                      label: AppText(
                        l10n.settingsLogout,
                        style: const TextStyle(color: orange),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _open(
                        DeleteAccountScreen(
                          arabic: arabic,
                          onDeleted: widget.onLoggedOut,
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      label: AppText(
                        l10n.settingsDeleteAccount,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _section(String title, String subtitle, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsHeading(title, subtitle),
        CardBox(padding: EdgeInsets.zero, child: content),
      ],
    );
  }

  Widget _divider() {
    return const Divider(height: 1, indent: 16, endIndent: 16);
  }

  Widget _tile(IconData icon, String title, String subtitle, VoidCallback tap) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        leading: Icon(
          icon,
          color: (Theme.of(context).brightness == Brightness.dark ? sky : navy),
        ),
        title: AppText(title),
        subtitle: AppText(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: tap,
      ),
    );
  }

  Widget _switch(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> changed,
  ) {
    return SwitchListTile(
      secondary: Icon(
        icon,
        color: (Theme.of(context).brightness == Brightness.dark ? sky : navy),
      ),
      title: AppText(title),
      subtitle: AppText(subtitle),
      value: value,
      onChanged: changed,
      activeThumbColor: navy,
    );
  }

  void _confirm({
    required String title,
    required String message,
    required String confirm,
    required VoidCallback action,
  }) {
    showDialog<void>(
      context: context,
      builder: (c) => SettingsPopup(
        title: title,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: AppText(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              action();
            },
            child: AppText(confirm, style: const TextStyle(color: orange)),
          ),
        ],
        child: AppText(message),
      ),
    );
  }
}

// SETTINGS HEADINGS

class SettingsHeading extends StatelessWidget {
  const SettingsHeading(this.title, this.subtitle, {super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? canvas
                  : navy),
              fontFamily: displayFont,
              fontFamilyFallback: const ['Roboto', 'Arial'],
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: (Theme.of(context).brightness == Brightness.dark
                  ? orange
                  : Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}
