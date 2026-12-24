import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

import 'data/activity_store.dart';
import 'data/api_client.dart';
import 'data/error_reporter.dart';
import 'data/firebase_push.dart';
import 'data/post_comment_store.dart';
import 'data/account_store.dart';
import 'data/profile_content_store.dart';
import 'data/push_token.dart';
import 'data/realtime_service.dart';
import 'data/token_store.dart';
import 'widgets/common.dart';
import 'widgets/navigation.dart';
import 'screens/feed_screen.dart';
import 'screens/jobs_screen.dart';
import 'screens/search_screen.dart';
import 'screens/project_workspace_screen.dart';
import 'screens/hiring_screen.dart';
import 'screens/talent_profile_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/consultations_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/login_screen.dart';
import 'screens/company_access_screen.dart';
import 'screens/company_business_dashboard.dart';

String _defaultEnvironment() {
  if (kReleaseMode) return 'release';
  if (kProfileMode) return 'profile';
  return 'debug';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SentryFlutter.init(
    (options) {
      // An empty DSN disables the SDK: SentryFlutter still runs the app.
      options.dsn = sentryDsn;
      options.environment = sentryEnvironment.isEmpty
          ? _defaultEnvironment()
          : sentryEnvironment;
      if (sentryRelease.isNotEmpty) options.release = sentryRelease;
      // Full tracing while developing, a sample of it in release builds.
      options.tracesSampleRate = kReleaseMode ? 0.1 : 1.0;
    },
    appRunner: () async {
      ErrorReporter.instance = SentryErrorReporter(
        enabled: sentryDsn.isNotEmpty,
      );
      ErrorReporter.install();

      PushTokenAdapter.instance = createPushTokenAdapter();
      ApiClient.instance.tokenStore = TokenStore.platform();
      final prefs = await SharedPreferences.getInstance();
      await PostCommentStore.instance.initialize();
      await AccountStore.instance.initialize();
      await ProfileContentStore.instance.initialize();
      await ApiClient.instance.restoreSession();

      runApp(
        WorkfolioApp(
          initialTextScale: prefs.getDouble('app_text_scale') ?? 1.0,
          initialLanguage: prefs.getString('app_language') ?? 'English',
          initialDarkMode: prefs.getBool('app_dark_mode') ?? false,
        ),
      );
    },
  );
}

class WorkfolioApp extends StatefulWidget {
  const WorkfolioApp({
    super.key,
    required this.initialTextScale,
    required this.initialLanguage,
    this.initialDarkMode = false,
  });

  final double initialTextScale;
  final String initialLanguage;
  final bool initialDarkMode;

  @override
  State<WorkfolioApp> createState() => _WorkfolioAppState();
}

class _WorkfolioAppState extends State<WorkfolioApp> {
  late double _textScale = widget.initialTextScale;
  late String _language = widget.initialLanguage;
  late bool _darkMode = widget.initialDarkMode;

  void _setDarkMode(bool darkMode) {
    setState(() => _darkMode = darkMode);
    SharedPreferences.getInstance().then(
      (p) => p.setBool('app_dark_mode', darkMode),
    );
  }

  void _setTextScale(double scale) {
    setState(() => _textScale = scale);

    SharedPreferences.getInstance().then(
      (p) => p.setDouble('app_text_scale', scale),
    );
  }

  void _setLanguage(String language) {
    setState(() => _language = language);

    SharedPreferences.getInstance().then(
      (p) => p.setString('app_language', language),
    );
  }

  @override
  Widget build(BuildContext context) {
    Intl.defaultLocale = _language == 'العربية' ? 'ar' : 'en';
    return MaterialApp(
      title: 'Workfolio',
      debugShowCheckedModeBanner: false,
      themeAnimationDuration: Duration.zero,
      locale: Locale(_language == 'العربية' ? 'ar' : 'en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        dialogTheme: DialogThemeData(
          alignment: Alignment.center,
          backgroundColor: const Color(0xeaf7fbff),
          surfaceTintColor: Colors.transparent,
          elevation: 16,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: BorderSide(color: Colors.white.withValues(alpha: .94)),
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Color(0xeaf7fbff),
          modalBackgroundColor: Color(0xeaf7fbff),
          surfaceTintColor: Colors.transparent,
          elevation: 16,
          modalElevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: navy,
          secondary: orange,
          surface: const Color(0xfff5f9fd),
          onSurface: ink,
          onPrimary: Colors.white,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Roboto',
          bodyColor: ink,
          displayColor: navy,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        dialogTheme: DialogThemeData(
          alignment: Alignment.center,
          backgroundColor: const Color(0xe61b2a3e),
          surfaceTintColor: Colors.transparent,
          elevation: 16,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: BorderSide(color: Colors.white.withValues(alpha: .24)),
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Color(0xe61b2a3e),
          modalBackgroundColor: Color(0xe61b2a3e),
          surfaceTintColor: Colors.transparent,
          elevation: 16,
          modalElevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: canvas,
          secondary: orange,
          surface: const Color(0xff182536),
          brightness: Brightness.dark,
        ).copyWith(onSurface: canvas, onPrimary: const Color(0xff101722)),
        iconTheme: const IconThemeData(color: sky),
        listTileTheme: const ListTileThemeData(
          iconColor: sky,
          textColor: canvas,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: navy,
            foregroundColor: canvas,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: navy,
            foregroundColor: canvas,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(foregroundColor: canvas),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: sky),
        ),
        fontFamily: 'Roboto',
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Roboto',
          bodyColor: canvas,
          displayColor: canvas,
        ),
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(_textScale)),
        child: child ?? const SizedBox.shrink(),
      ),
      home: WorkfolioHome(
        textScale: _textScale,
        language: _language,
        onLanguageChanged: _setLanguage,
        onTextScaleChanged: _setTextScale,
        darkMode: _darkMode,
        onDarkModeChanged: _setDarkMode,
      ),
    );
  }
}

class WorkfolioHome extends StatefulWidget {
  const WorkfolioHome({
    super.key,
    required this.textScale,
    required this.language,
    required this.onLanguageChanged,
    required this.onTextScaleChanged,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  final double textScale;
  final String language;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<double> onTextScaleChanged;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<WorkfolioHome> createState() => WorkfolioHomeState();
}

class WorkfolioHomeState extends State<WorkfolioHome> {
  bool authenticated = ApiClient.instance.isAuthenticated;
  Section current = Section.feed;
  String? selectedTalentId;
  String? _messageConversationId;
  bool _searchProjects = false;

  @override
  void initState() {
    super.initState();
    ApiClient.instance.onUnauthorized = () {
      RealtimeService.instance.stop();
      AccountStore.instance.clearLocalData();
      _signedOut();
    };
    if (authenticated) {
      _startRealtime();
      _refreshAccount();
    }
  }

  /// Leaves the signed-in shell and resets its per-account state.
  void _signedOut() {
    if (!mounted) return;
    setState(() {
      authenticated = false;
      current = Section.feed;
      selectedTalentId = null;
      _searchProjects = false;
      searchController.clear();
    });
  }

  Future<void> _refreshAccount() async {
    try {
      await AccountStore.instance.refreshFromServer();
      if (mounted) setState(() {});
    } catch (error) {
      debugPrint('Session refresh failed: $error');
    }
  }

  void _startRealtime() {
    RealtimeService.instance.start();
    _seedUnread();
  }

  Future<void> _seedUnread() async {
    try {
      final data = await ApiClient.instance.notifications(limit: 1);
      ActivityStore.instance.setServerUnread(
        (data['unread'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      // The badge also refreshes from the notifications page and SSE.
    }
  }

  final searchController = TextEditingController();

  void navigate(Section section) {
    setState(() {
      current = section;
      selectedTalentId = null;
      if (section == Section.jobs) _searchProjects = false;
    });
  }

  void _onAuthenticated() {
    setState(() {
      authenticated = true;
      if (AccountStore.instance.accountRole == AccountRole.company) {
        current = Section.business;
      }
    });
    _startRealtime();
    _refreshAccount();
    if (AccountStore.instance.accountRole == AccountRole.company) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !AccountStore.instance.isVerified) {
        _showVerificationPending();
      }
    });
  }

  Future<void> _showVerificationPending() async {
    final account = AccountStore.instance;
    final goToProfile = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) {
          final foreground = Theme.of(context).colorScheme.onSurface;
          final isPerson = account.accountRole != AccountRole.company;
          Future<void> capture({required bool selfie}) async {
            try {
              final photo = await ImagePicker().pickImage(
                source: ImageSource.camera,
                imageQuality: 80,
                maxWidth: 1400,
              );
              if (photo == null) return;
              final bytes = await photo.readAsBytes();
              if (selfie) {
                await account.saveSelfiePhoto(bytes);
              } else {
                await account.saveIdentityPhoto(bytes);
              }
              refreshDialog(() {});
            } catch (_) {
              if (dialogContext.mounted) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: AppText(
                      'Allow camera access to take the verification photo.',
                    ),
                  ),
                );
              }
            }
          }

          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620, maxHeight: 680),
              child: GlassSurface(
                radius: 26,
                padding: const EdgeInsets.all(24),
                child: Material(
                  color: Colors.transparent,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.verified_user_outlined,
                              color: sky,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppText(
                                'Identity verification',
                                style: TextStyle(
                                  color: foreground,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: displayFont,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppText(
                          isPerson
                              ? 'Take a photo of your ID and a selfie. You can skip this for now; your profile will stay Pending and posting remains locked until approval.'
                              : 'Upload the legal company documents from your profile. The annual subscription remains locked until documents are approved.',
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                        if (isPerson) ...[
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => capture(selfie: false),
                                icon: Icon(
                                  account.identityPhotoBytes == null
                                      ? Icons.badge_outlined
                                      : Icons.check_circle_outline,
                                ),
                                label: AppText(
                                  account.identityPhotoBytes == null
                                      ? 'Take ID photo'
                                      : 'ID photo captured · retake',
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => capture(selfie: true),
                                icon: Icon(
                                  account.selfiePhotoBytes == null
                                      ? Icons.face_outlined
                                      : Icons.check_circle_outline,
                                ),
                                label: AppText(
                                  account.selfiePhotoBytes == null
                                      ? 'Take selfie'
                                      : 'Selfie captured · retake',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const AppText(
                            'Photos are uploaded securely and reviewed by the Workfolio team.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                        const SizedBox(height: 22),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (isPerson)
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: AppText(
                                    dialogContext.l10n.onboardingSkipForNow,
                                  ),
                                ),
                              if (!isPerson)
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  child: AppText(
                                    dialogContext.l10n.hiringviewProfile,
                                  ),
                                ),
                              FilledButton(
                                onPressed:
                                    isPerson &&
                                        (account.identityPhotoBytes == null ||
                                            account.selfiePhotoBytes == null)
                                    ? null
                                    : () async {
                                        if (isPerson) {
                                          await account.submitVerification();
                                        }
                                        if (dialogContext.mounted) {
                                          Navigator.pop(dialogContext, false);
                                        }
                                      },
                                child: AppText(
                                  isPerson ? 'Submit for review' : 'Continue',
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
            ),
          );
        },
      ),
    );
    if (goToProfile == true && mounted) navigate(Section.profile);
  }

  void searchForSkill(String skill) {
    setState(() {
      current = Section.search;
      selectedTalentId = null;
      searchController.text = skill;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    RealtimeService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!authenticated) {
      return LoginScreen(
        isDark: widget.darkMode,
        onAuthenticated: _onAuthenticated,
      );
    }
    return ListenableBuilder(
      listenable: AccountStore.instance,
      builder: (context, _) {
        if (!AccountStore.instance.canEnterAccount) {
          return CompanyAccessScreen(
            onLogout: () async {
              try {
                await AccountStore.instance.signOut();
              } finally {
                RealtimeService.instance.stop();
                _signedOut();
              }
            },
          );
        }
        return _authenticatedBody(context);
      },
    );
  }

  Widget _authenticatedBody(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 850;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(child: AmbientBackground(isDark: widget.darkMode)),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                TopBar(
                  compact: compact,
                  current: current,
                  onSelect: navigate,
                  search: searchController,
                ),
                Expanded(
                  child: ClipRect(
                    child: AnimatedSwitcher(
                      duration: Duration(
                        milliseconds: isPhone(context) ? 140 : 260,
                      ),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: isPhone(context)
                          ? (child, previous) =>
                                child ?? const SizedBox.shrink()
                          : AnimatedSwitcher.defaultLayoutBuilder,
                      transitionBuilder: (child, animation) {
                        if (isPhone(context)) {
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, .012),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          );
                        }
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, .012),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(
                          '${current.name}:${selectedTalentId ?? ''}',
                        ),
                        child: _body(width),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(double width) {
    if (selectedTalentId != null) {
      return TalentProfile(
        userId: selectedTalentId!,
        onMessage: () async {
          final targetId = selectedTalentId;
          if (targetId == null) return;
          try {
            final conversation = await ApiClient.instance.createConversation(
              targetId,
            );
            if (!mounted) return;
            setState(() {
              _messageConversationId = conversation['id'] as String?;
              selectedTalentId = null;
              current = Section.messages;
            });
          } on ApiException catch (error) {
            if (!mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error.message)));
          }
        },
        onBack: () => setState(() => selectedTalentId = null),
      );
    }

    switch (current) {
      case Section.feed:
        return FeedPage(
          foldableOpen: FoldableLayout.isOpen(context),
          onHire: (name) {
            setState(() => selectedTalentId = name);
          },
          onJobs: () => navigate(Section.jobs),
          onSkillTap: searchForSkill,
        );

      case Section.profile:
        return const ProfilePage();

      case Section.jobs:
        return JobsPage(
          search: searchController.text,
          initialProjects: _searchProjects,
        );

      case Section.search:
        return SearchPage(
          query: searchController.text,
          onProfile: (name) => setState(() => selectedTalentId = name),
          onJobs: (query, projects) {
            setState(() {
              searchController.text = query;
              current = Section.jobs;
              selectedTalentId = null;
              _searchProjects = projects;
            });
          },
        );

      case Section.hiring:
        return HiringPage(
          onWorkspace: () => navigate(Section.workspace),
          onChoose: (name) {
            setState(() => selectedTalentId = name);
          },
        );

      case Section.workspace:
        return const ProjectWorkspacePage();

      case Section.business:
        return CompanyBusinessDashboard(
          onTalent: (name) => setState(() => selectedTalentId = name),
          onWorkspace: () => navigate(Section.workspace),
        );

      case Section.messages:
        return MessagesPage(
          initialConversationId: _messageConversationId,
          onInitialConversationOpened: () {
            if (_messageConversationId != null) {
              setState(() => _messageConversationId = null);
            }
          },
          onWorkspace: () => navigate(Section.workspace),
        );

      case Section.notifications:
        return const NotificationsPage();

      case Section.settings:
        return SettingsPage(
          textScale: widget.textScale,
          language: widget.language,
          onLanguageChanged: widget.onLanguageChanged,
          onTextScaleChanged: widget.onTextScaleChanged,
          darkMode: widget.darkMode,
          onDarkModeChanged: widget.onDarkModeChanged,
          onLoggedOut: () {
            RealtimeService.instance.stop();
            _signedOut();
          },
        );

      case Section.consultations:
        return const ConsultationsPage();

      case Section.admin:
        return const AdminPage();
    }
  }
}
