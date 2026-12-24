import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @navFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get navFeed;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get navJobs;

  /// No description provided for @navHire.
  ///
  /// In en, this message translates to:
  /// **'Hire'**
  String get navHire;

  /// No description provided for @navHireTalent.
  ///
  /// In en, this message translates to:
  /// **'Hire talent'**
  String get navHireTalent;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navConsult.
  ///
  /// In en, this message translates to:
  /// **'Consult'**
  String get navConsult;

  /// No description provided for @navConsultations.
  ///
  /// In en, this message translates to:
  /// **'Consultations'**
  String get navConsultations;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navBusinessSuite.
  ///
  /// In en, this message translates to:
  /// **'Business Suite'**
  String get navBusinessSuite;

  /// No description provided for @navBusinessSuitePro.
  ///
  /// In en, this message translates to:
  /// **'Business Suite Pro'**
  String get navBusinessSuitePro;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @navAdminConsole.
  ///
  /// In en, this message translates to:
  /// **'Admin console'**
  String get navAdminConsole;

  /// No description provided for @navSearchWorkfolio.
  ///
  /// In en, this message translates to:
  /// **'Search Workfolio'**
  String get navSearchWorkfolio;

  /// No description provided for @navMyProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get navMyProfile;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navNotificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Notifications} one{Notifications, {count} unread} other{Notifications, {count} unread}}'**
  String navNotificationsUnread(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage your account, preferences, and privacy.'**
  String get settingsDescription;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsAccountSub.
  ///
  /// In en, this message translates to:
  /// **'Your Workfolio account details'**
  String get settingsAccountSub;

  /// No description provided for @settingsPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get settingsPersonal;

  /// No description provided for @settingsPersonalSub.
  ///
  /// In en, this message translates to:
  /// **'Edit your profile details'**
  String get settingsPersonalSub;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Password and security'**
  String get settingsSecurity;

  /// No description provided for @settingsSecuritySub.
  ///
  /// In en, this message translates to:
  /// **'Manage your password and sign-in options'**
  String get settingsSecuritySub;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Choose what you hear about'**
  String get settingsNotificationsSub;

  /// No description provided for @settingsPush.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get settingsPush;

  /// No description provided for @settingsPushSub.
  ///
  /// In en, this message translates to:
  /// **'Updates about messages, jobs, and activity'**
  String get settingsPushSub;

  /// No description provided for @settingsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email updates'**
  String get settingsEmail;

  /// No description provided for @settingsEmailSub.
  ///
  /// In en, this message translates to:
  /// **'Recommendations and product news'**
  String get settingsEmailSub;

  /// No description provided for @settingsMessagesOnly.
  ///
  /// In en, this message translates to:
  /// **'Messages only'**
  String get settingsMessagesOnly;

  /// No description provided for @settingsMessagesOnlySub.
  ///
  /// In en, this message translates to:
  /// **'Limit push alerts to direct messages'**
  String get settingsMessagesOnlySub;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacySub.
  ///
  /// In en, this message translates to:
  /// **'Control what other people can see'**
  String get settingsPrivacySub;

  /// No description provided for @settingsAvailability.
  ///
  /// In en, this message translates to:
  /// **'Show availability'**
  String get settingsAvailability;

  /// No description provided for @settingsAvailabilitySub.
  ///
  /// In en, this message translates to:
  /// **'Let clients know you are open to opportunities'**
  String get settingsAvailabilitySub;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsPreferencesSub.
  ///
  /// In en, this message translates to:
  /// **'Customize your Workfolio experience'**
  String get settingsPreferencesSub;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsFontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get settingsFontSize;

  /// No description provided for @settingsFontSizeSub.
  ///
  /// In en, this message translates to:
  /// **'Adjust text size across the app'**
  String get settingsFontSizeSub;

  /// No description provided for @settingsSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get settingsSmall;

  /// No description provided for @settingsMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get settingsMedium;

  /// No description provided for @settingsLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get settingsLarge;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupport;

  /// No description provided for @settingsSupportSub.
  ///
  /// In en, this message translates to:
  /// **'We are here if you need a hand'**
  String get settingsSupportSub;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get settingsHelp;

  /// No description provided for @settingsHelpSub.
  ///
  /// In en, this message translates to:
  /// **'Find answers to common questions'**
  String get settingsHelpSub;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsFeedbackSub.
  ///
  /// In en, this message translates to:
  /// **'Tell us what we can improve'**
  String get settingsFeedbackSub;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About Workfolio'**
  String get settingsAbout;

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsLogout;

  /// No description provided for @settingsLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get settingsLogoutTitle;

  /// No description provided for @settingsLogoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of Workfolio?'**
  String get settingsLogoutMessage;

  /// No description provided for @settingsLogoutBackend.
  ///
  /// In en, this message translates to:
  /// **'Authentication is not connected yet. Connect the logout action to your backend to end the real session.'**
  String get settingsLogoutBackend;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsPushDevices.
  ///
  /// In en, this message translates to:
  /// **'Push devices'**
  String get settingsPushDevices;

  /// No description provided for @settingsPushDevicesSub.
  ///
  /// In en, this message translates to:
  /// **'Phones and tablets registered for notifications'**
  String get settingsPushDevicesSub;

  /// No description provided for @settingsBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get settingsBlockedUsers;

  /// No description provided for @settingsBlockedUsersSub.
  ///
  /// In en, this message translates to:
  /// **'People you blocked'**
  String get settingsBlockedUsersSub;

  /// No description provided for @settingsSavedTalent.
  ///
  /// In en, this message translates to:
  /// **'Saved talent'**
  String get settingsSavedTalent;

  /// No description provided for @settingsSavedTalentSub.
  ///
  /// In en, this message translates to:
  /// **'Profiles you saved'**
  String get settingsSavedTalentSub;

  /// No description provided for @settingsSavedPosts.
  ///
  /// In en, this message translates to:
  /// **'Saved posts'**
  String get settingsSavedPosts;

  /// No description provided for @settingsSavedPostsSub.
  ///
  /// In en, this message translates to:
  /// **'Posts you saved'**
  String get settingsSavedPostsSub;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPrivacyPolicySub.
  ///
  /// In en, this message translates to:
  /// **'Private messages, reports and safety alerts'**
  String get settingsPrivacyPolicySub;

  /// No description provided for @settingsPrivacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy — Private Messages & Safety'**
  String get settingsPrivacyPolicyTitle;

  /// No description provided for @settingsDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingsDarkMode;

  /// No description provided for @settingsDarkAppearance.
  ///
  /// In en, this message translates to:
  /// **'Dark appearance is on'**
  String get settingsDarkAppearance;

  /// No description provided for @settingsLightAppearance.
  ///
  /// In en, this message translates to:
  /// **'Light appearance is on'**
  String get settingsLightAppearance;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get commonGoBack;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get commonPleaseWait;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server.'**
  String get serverUnreachable;

  /// No description provided for @serverUnreachableTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Try again.'**
  String get serverUnreachableTryAgain;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @pleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get pleaseTryAgain;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @platformLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get platformLabel;

  /// No description provided for @versionValue.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0'**
  String get versionValue;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @professionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional title'**
  String get professionalTitle;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYou;

  /// No description provided for @profileSavedOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Profile details saved on this device'**
  String get profileSavedOnDevice;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @enterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get enterCurrentPassword;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get passwordUpdated;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get updatePassword;

  /// No description provided for @accountSecurityStatus.
  ///
  /// In en, this message translates to:
  /// **'Account security status'**
  String get accountSecurityStatus;

  /// No description provided for @localSecuritySettings.
  ///
  /// In en, this message translates to:
  /// **'Local security settings are available. No sign-in provider is connected yet.'**
  String get localSecuritySettings;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get faqTitle;

  /// No description provided for @faqEditProfileQ.
  ///
  /// In en, this message translates to:
  /// **'How do I edit my profile?'**
  String get faqEditProfileQ;

  /// No description provided for @faqEditProfileA.
  ///
  /// In en, this message translates to:
  /// **'Open Settings → Account → Personal information, edit your details, then tap Save.'**
  String get faqEditProfileA;

  /// No description provided for @faqFontSizeQ.
  ///
  /// In en, this message translates to:
  /// **'How do I change font size?'**
  String get faqFontSizeQ;

  /// No description provided for @faqFontSizeA.
  ///
  /// In en, this message translates to:
  /// **'Open Preferences → Font size and choose your preferred size.'**
  String get faqFontSizeA;

  /// No description provided for @faqNotificationsQ.
  ///
  /// In en, this message translates to:
  /// **'Can I turn off notifications?'**
  String get faqNotificationsQ;

  /// No description provided for @faqNotificationsA.
  ///
  /// In en, this message translates to:
  /// **'Use the switches in Notifications to control push and email updates.'**
  String get faqNotificationsA;

  /// No description provided for @faqDeleteAccountQ.
  ///
  /// In en, this message translates to:
  /// **'Can I delete my account?'**
  String get faqDeleteAccountQ;

  /// No description provided for @faqDeleteAccountA.
  ///
  /// In en, this message translates to:
  /// **'The confirmation flow is present, but permanent deletion requires a backend connection.'**
  String get faqDeleteAccountA;

  /// No description provided for @improveWorkfolio.
  ///
  /// In en, this message translates to:
  /// **'Help us improve Workfolio'**
  String get improveWorkfolio;

  /// No description provided for @feedbackType.
  ///
  /// In en, this message translates to:
  /// **'Feedback type'**
  String get feedbackType;

  /// No description provided for @feedbackSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get feedbackSuggestion;

  /// No description provided for @feedbackBug.
  ///
  /// In en, this message translates to:
  /// **'Bug report'**
  String get feedbackBug;

  /// No description provided for @feedbackOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackOther;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @yourFeedback.
  ///
  /// In en, this message translates to:
  /// **'Your feedback'**
  String get yourFeedback;

  /// No description provided for @subjectAndMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a subject and message'**
  String get subjectAndMessageRequired;

  /// No description provided for @feedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Feedback sent. Thank you!'**
  String get feedbackSent;

  /// No description provided for @feedbackSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Feedback saved on this device.'**
  String get feedbackSavedLocally;

  /// No description provided for @submitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Submit feedback'**
  String get submitFeedback;

  /// No description provided for @aboutPlatformDescription.
  ///
  /// In en, this message translates to:
  /// **'A platform that helps freelancers showcase their work and connect with opportunities.'**
  String get aboutPlatformDescription;

  /// No description provided for @confirmDeletionRequest.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion request'**
  String get confirmDeletionRequest;

  /// No description provided for @deletionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. Your account data will be permanently deleted.'**
  String get deletionCannotBeUndone;

  /// No description provided for @passwordToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Password to confirm'**
  String get passwordToConfirm;

  /// No description provided for @deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get deleting;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @permanentAccountDeletion.
  ///
  /// In en, this message translates to:
  /// **'Permanent account deletion'**
  String get permanentAccountDeletion;

  /// No description provided for @deletionAfterReauth.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. Your account and data are permanently deleted after re-authentication.'**
  String get deletionAfterReauth;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @savePost.
  ///
  /// In en, this message translates to:
  /// **'Save post'**
  String get savePost;

  /// No description provided for @unsavePost.
  ///
  /// In en, this message translates to:
  /// **'Unsave post'**
  String get unsavePost;

  /// No description provided for @copyPostLink.
  ///
  /// In en, this message translates to:
  /// **'Copy post link'**
  String get copyPostLink;

  /// No description provided for @reportPost.
  ///
  /// In en, this message translates to:
  /// **'Report post'**
  String get reportPost;

  /// No description provided for @liked.
  ///
  /// In en, this message translates to:
  /// **'Liked'**
  String get liked;

  /// No description provided for @like.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// No description provided for @reposted.
  ///
  /// In en, this message translates to:
  /// **'Reposted'**
  String get reposted;

  /// No description provided for @repost.
  ///
  /// In en, this message translates to:
  /// **'Repost'**
  String get repost;

  /// No description provided for @exploreTalent.
  ///
  /// In en, this message translates to:
  /// **'Explore talent'**
  String get exploreTalent;

  /// No description provided for @interested.
  ///
  /// In en, this message translates to:
  /// **'Interested'**
  String get interested;

  /// No description provided for @imInterested.
  ///
  /// In en, this message translates to:
  /// **'I’m interested'**
  String get imInterested;

  /// No description provided for @addCustomSkill.
  ///
  /// In en, this message translates to:
  /// **'Add custom skill'**
  String get addCustomSkill;

  /// No description provided for @selectSkillsCount.
  ///
  /// In en, this message translates to:
  /// **'Select skills ({count})'**
  String selectSkillsCount(int count);

  /// No description provided for @searchSkills.
  ///
  /// In en, this message translates to:
  /// **'Search skills'**
  String get searchSkills;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @closeComments.
  ///
  /// In en, this message translates to:
  /// **'Close comments'**
  String get closeComments;

  /// No description provided for @cancelReply.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get cancelReply;

  /// No description provided for @reactToComment.
  ///
  /// In en, this message translates to:
  /// **'React to comment'**
  String get reactToComment;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @replyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String replyingTo(String name);

  /// No description provided for @writeComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment...'**
  String get writeComment;

  /// No description provided for @couldNotSaveComment.
  ///
  /// In en, this message translates to:
  /// **'Could not save your comment. Try again.'**
  String get couldNotSaveComment;

  /// No description provided for @commentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No comments} one{{count} comment} other{{count} comments}}'**
  String commentsCount(int count);

  /// No description provided for @post.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get post;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get sendMessage;

  /// No description provided for @startConversation.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get startConversation;

  /// No description provided for @showTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show translation'**
  String get showTranslation;

  /// No description provided for @hideTranslation.
  ///
  /// In en, this message translates to:
  /// **'Hide translation'**
  String get hideTranslation;

  /// No description provided for @translationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Translation is unavailable for this post.'**
  String get translationUnavailable;

  /// No description provided for @addComment.
  ///
  /// In en, this message translates to:
  /// **'Add comment'**
  String get addComment;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @authCreateYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authCreateYourAccount;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authStartProfile.
  ///
  /// In en, this message translates to:
  /// **'Start building your Workfolio profile.'**
  String get authStartProfile;

  /// No description provided for @authSignInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to your Workfolio.'**
  String get authSignInToContinue;

  /// No description provided for @authYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get authYourName;

  /// No description provided for @authEnterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get authEnterYourName;

  /// No description provided for @authEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailAddress;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get authEmailHint;

  /// No description provided for @authEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authEnterValidEmail;

  /// No description provided for @authEnterValidEmailDot.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authEnterValidEmailDot;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authAtLeast8Characters.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authAtLeast8Characters;

  /// No description provided for @authUseAtLeast8.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get authUseAtLeast8;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authRepeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat your password'**
  String get authRepeatPassword;

  /// No description provided for @authRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get authRememberMe;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authOrContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get authOrContinueWith;

  /// No description provided for @authGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get authGoogle;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get authAlreadyHaveAccount;

  /// No description provided for @authNewToWorkfolio.
  ///
  /// In en, this message translates to:
  /// **'New to Workfolio? '**
  String get authNewToWorkfolio;

  /// No description provided for @authCreateAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authCreateAnAccount;

  /// No description provided for @authTermsNotice.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our Terms and Privacy Policy.'**
  String get authTermsNotice;

  /// No description provided for @authResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authResetPassword;

  /// No description provided for @authResetCodeFromEmail.
  ///
  /// In en, this message translates to:
  /// **'Reset code from email'**
  String get authResetCodeFromEmail;

  /// No description provided for @authSetNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get authSetNewPassword;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authSendResetLink;

  /// No description provided for @authResetCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If that email exists, a reset code was sent. Enter it below with a new password.'**
  String get authResetCodeSent;

  /// No description provided for @authResetCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the reset code and a password of at least 8 characters.'**
  String get authResetCodeRequired;

  /// No description provided for @authPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Sign in with the new password.'**
  String get authPasswordUpdated;

  /// No description provided for @authGoogleNeedsClientId.
  ///
  /// In en, this message translates to:
  /// **'Google sign in needs GOOGLE_CLIENT_ID at build time.'**
  String get authGoogleNeedsClientId;

  /// No description provided for @authGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign in failed. Try again.'**
  String get authGoogleFailed;

  /// No description provided for @authGoogleNoIdToken.
  ///
  /// In en, this message translates to:
  /// **'Google did not return an ID token'**
  String get authGoogleNoIdToken;

  /// No description provided for @authBetterPlace.
  ///
  /// In en, this message translates to:
  /// **'A better place to build your next chapter.'**
  String get authBetterPlace;

  /// No description provided for @authCommunityCreativeWork.
  ///
  /// In en, this message translates to:
  /// **'A community for creative work'**
  String get authCommunityCreativeWork;

  /// No description provided for @authEveryoneStartsSomewhere.
  ///
  /// In en, this message translates to:
  /// **'Everyone starts\nsomewhere.'**
  String get authEveryoneStartsSomewhere;

  /// No description provided for @authMeetTalentedPeople.
  ///
  /// In en, this message translates to:
  /// **'Meet talented people, find meaningful opportunities, and show the world what you do best.'**
  String get authMeetTalentedPeople;

  /// No description provided for @companyTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Terms & Conditions'**
  String get companyTermsTitle;

  /// No description provided for @companyTermsAgree.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the Company Terms & Conditions.'**
  String get companyTermsAgree;

  /// No description provided for @companyTermsSubmit.
  ///
  /// In en, this message translates to:
  /// **'Accept and submit for review'**
  String get companyTermsSubmit;

  /// No description provided for @freelancerTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Freelancer Terms & Conditions'**
  String get freelancerTermsTitle;

  /// No description provided for @recruiterTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recruiter Terms & Conditions'**
  String get recruiterTermsTitle;

  /// No description provided for @termsReadBefore.
  ///
  /// In en, this message translates to:
  /// **'Please read the terms and privacy policy before continuing.'**
  String get termsReadBefore;

  /// No description provided for @termsAgree.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the Terms & Conditions and acknowledge the Privacy Policy.'**
  String get termsAgree;

  /// No description provided for @termsAgreeContinue.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get termsAgreeContinue;

  /// No description provided for @companyVerificationAttention.
  ///
  /// In en, this message translates to:
  /// **'Verification needs attention'**
  String get companyVerificationAttention;

  /// No description provided for @companyCompleteApplication.
  ///
  /// In en, this message translates to:
  /// **'Complete your company application'**
  String get companyCompleteApplication;

  /// No description provided for @companyReviewDone.
  ///
  /// In en, this message translates to:
  /// **'Review is done'**
  String get companyReviewDone;

  /// No description provided for @companyAccountUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Account under review'**
  String get companyAccountUnderReview;

  /// No description provided for @companyRejectedNote.
  ///
  /// In en, this message translates to:
  /// **'Your verification was rejected. Review the note, update the legal documents and submit again.'**
  String get companyRejectedNote;

  /// No description provided for @companyCompleteDetails.
  ///
  /// In en, this message translates to:
  /// **'Complete company details, legal documents and the Company Terms & Conditions.'**
  String get companyCompleteDetails;

  /// No description provided for @companyApproved.
  ///
  /// In en, this message translates to:
  /// **'Your company application has been approved. Activate Business Suite Pro to access your account.'**
  String get companyApproved;

  /// No description provided for @companyAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Your company application is awaiting approval. Account access and payment remain locked until the review is complete.'**
  String get companyAwaitingApproval;

  /// No description provided for @companyApplicationAndTerms.
  ///
  /// In en, this message translates to:
  /// **'Company application and terms'**
  String get companyApplicationAndTerms;

  /// No description provided for @companyVerificationReview.
  ///
  /// In en, this message translates to:
  /// **'Company verification review'**
  String get companyVerificationReview;

  /// No description provided for @companySuitePayment.
  ///
  /// In en, this message translates to:
  /// **'Business Suite Pro payment'**
  String get companySuitePayment;

  /// No description provided for @companyPayAnnual.
  ///
  /// In en, this message translates to:
  /// **'Pay annual subscription'**
  String get companyPayAnnual;

  /// No description provided for @companyOnlyOwnersPay.
  ///
  /// In en, this message translates to:
  /// **'Only company owners and admins can pay for the subscription.'**
  String get companyOnlyOwnersPay;

  /// No description provided for @companyPaymentOpensAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account opens after the provider confirms payment. Checkout is completed on the secure provider page.'**
  String get companyPaymentOpensAccount;

  /// No description provided for @companyUpdateApplication.
  ///
  /// In en, this message translates to:
  /// **'Update company application'**
  String get companyUpdateApplication;

  /// No description provided for @companyReviewStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Review status: Pending Review'**
  String get companyReviewStatusPending;

  /// No description provided for @companyNoReviewService.
  ///
  /// In en, this message translates to:
  /// **'This frontend has no connected review service; a real approval must come from the backend.'**
  String get companyNoReviewService;

  /// No description provided for @companyChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get companyChecking;

  /// No description provided for @companyCheckStatus.
  ///
  /// In en, this message translates to:
  /// **'Check review / payment status'**
  String get companyCheckStatus;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @emptyNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get emptyNoNotifications;

  /// No description provided for @emptyAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You’re all caught up.'**
  String get emptyAllCaughtUp;

  /// No description provided for @emptyAllCaughtUpPlain.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get emptyAllCaughtUpPlain;

  /// No description provided for @emptyNoJobs.
  ///
  /// In en, this message translates to:
  /// **'No jobs found'**
  String get emptyNoJobs;

  /// No description provided for @emptyNoMatchingJobs.
  ///
  /// In en, this message translates to:
  /// **'No matching jobs found'**
  String get emptyNoMatchingJobs;

  /// No description provided for @emptyNoMatchingPeople.
  ///
  /// In en, this message translates to:
  /// **'No matching people found'**
  String get emptyNoMatchingPeople;

  /// No description provided for @emptyNoProfessionals.
  ///
  /// In en, this message translates to:
  /// **'No professionals found.'**
  String get emptyNoProfessionals;

  /// No description provided for @emptyNoCompanies.
  ///
  /// In en, this message translates to:
  /// **'No companies found.'**
  String get emptyNoCompanies;

  /// No description provided for @emptyNoProjects.
  ///
  /// In en, this message translates to:
  /// **'No projects found.'**
  String get emptyNoProjects;

  /// No description provided for @emptyNoPosts.
  ///
  /// In en, this message translates to:
  /// **'No posts found.'**
  String get emptyNoPosts;

  /// No description provided for @emptyNoOpenJobs.
  ///
  /// In en, this message translates to:
  /// **'No open jobs right now.'**
  String get emptyNoOpenJobs;

  /// No description provided for @emptyNoConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet.'**
  String get emptyNoConversations;

  /// No description provided for @emptyNoSavedPosts.
  ///
  /// In en, this message translates to:
  /// **'No saved posts yet.'**
  String get emptyNoSavedPosts;

  /// No description provided for @emptyNoSavedTalent.
  ///
  /// In en, this message translates to:
  /// **'No saved talent yet.'**
  String get emptyNoSavedTalent;

  /// No description provided for @emptyNoApplications.
  ///
  /// In en, this message translates to:
  /// **'No applications yet.'**
  String get emptyNoApplications;

  /// No description provided for @emptyNoActiveProjects.
  ///
  /// In en, this message translates to:
  /// **'No active projects yet'**
  String get emptyNoActiveProjects;

  /// No description provided for @emptyNoOfficialOffers.
  ///
  /// In en, this message translates to:
  /// **'No official offers yet'**
  String get emptyNoOfficialOffers;

  /// No description provided for @emptyNoProjectProposals.
  ///
  /// In en, this message translates to:
  /// **'No project proposals yet'**
  String get emptyNoProjectProposals;

  /// No description provided for @emptyNoProjectPayments.
  ///
  /// In en, this message translates to:
  /// **'No project payments yet'**
  String get emptyNoProjectPayments;

  /// No description provided for @emptyNoDisputes.
  ///
  /// In en, this message translates to:
  /// **'No disputes'**
  String get emptyNoDisputes;

  /// No description provided for @emptyNoReceipts.
  ///
  /// In en, this message translates to:
  /// **'No receipts yet.'**
  String get emptyNoReceipts;

  /// No description provided for @emptyNoDeliverables.
  ///
  /// In en, this message translates to:
  /// **'No deliverables submitted yet.'**
  String get emptyNoDeliverables;

  /// No description provided for @emptyNoExtensionRequests.
  ///
  /// In en, this message translates to:
  /// **'No extension requests yet.'**
  String get emptyNoExtensionRequests;

  /// No description provided for @emptyNoTeamContracts.
  ///
  /// In en, this message translates to:
  /// **'No team contracts assigned to you yet.'**
  String get emptyNoTeamContracts;

  /// No description provided for @emptyNoFreelancers.
  ///
  /// In en, this message translates to:
  /// **'No freelancers found yet'**
  String get emptyNoFreelancers;

  /// No description provided for @emptyNoRecommendedJobs.
  ///
  /// In en, this message translates to:
  /// **'No recommended jobs found'**
  String get emptyNoRecommendedJobs;

  /// No description provided for @emptyNoRecommendedFreelancers.
  ///
  /// In en, this message translates to:
  /// **'No recommended freelancers yet.'**
  String get emptyNoRecommendedFreelancers;

  /// No description provided for @emptyNoPayoutMethod.
  ///
  /// In en, this message translates to:
  /// **'No payout method yet.'**
  String get emptyNoPayoutMethod;

  /// No description provided for @emptyNoPayoutRequests.
  ///
  /// In en, this message translates to:
  /// **'No payout requests yet.'**
  String get emptyNoPayoutRequests;

  /// No description provided for @emptyNoConfirmedTransactions.
  ///
  /// In en, this message translates to:
  /// **'No confirmed transactions yet.'**
  String get emptyNoConfirmedTransactions;

  /// No description provided for @emptyNoPortfolioWork.
  ///
  /// In en, this message translates to:
  /// **'No portfolio work yet.'**
  String get emptyNoPortfolioWork;

  /// No description provided for @emptyNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get emptyNoReviews;

  /// No description provided for @emptyNoBio.
  ///
  /// In en, this message translates to:
  /// **'No bio yet.'**
  String get emptyNoBio;

  /// No description provided for @emptyNoFollowedPosts.
  ///
  /// In en, this message translates to:
  /// **'No posts from followed accounts yet. Explore and follow people to see their updates here.'**
  String get emptyNoFollowedPosts;

  /// No description provided for @emptyNoPeople.
  ///
  /// In en, this message translates to:
  /// **'No people found.'**
  String get emptyNoPeople;

  /// No description provided for @emptyNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description provided.'**
  String get emptyNoDescription;

  /// No description provided for @errorLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not load profile. Please try again.'**
  String get errorLoadProfile;

  /// No description provided for @adminadminAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Admin access required'**
  String get adminadminAccessRequired;

  /// No description provided for @adminthisAreaIsRestrictedTo.
  ///
  /// In en, this message translates to:
  /// **'This area is restricted to platform administrators. '**
  String get adminthisAreaIsRestrictedTo;

  /// No description provided for @adminmoderationQueuesSensitiveActionsAsk.
  ///
  /// In en, this message translates to:
  /// **'Moderation queues. Sensitive actions ask for confirmation '**
  String get adminmoderationQueuesSensitiveActionsAsk;

  /// No description provided for @companynoCompanyOrganizationIsConnected.
  ///
  /// In en, this message translates to:
  /// **'No company organization is connected to this account yet.'**
  String get companynoCompanyOrganizationIsConnected;

  /// No description provided for @companyanActiveBusinessSuitePro.
  ///
  /// In en, this message translates to:
  /// **'An active Business Suite Pro subscription is required for the recruitment dashboard, team requests and team contracts.'**
  String get companyanActiveBusinessSuitePro;

  /// No description provided for @companytheServerCheckedThisCompany.
  ///
  /// In en, this message translates to:
  /// **'The server checked this company organization and did not find an active term.'**
  String get companytheServerCheckedThisCompany;

  /// No description provided for @companysubscribeToBusinessSuitePro.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to Business Suite Pro'**
  String get companysubscribeToBusinessSuitePro;

  /// No description provided for @companyonlyCompanyOwnersAndAdmins.
  ///
  /// In en, this message translates to:
  /// **'Only company owners and admins can manage the subscription.'**
  String get companyonlyCompanyOwnersAndAdmins;

  /// No description provided for @companycheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get companycheckAgain;

  /// No description provided for @companyrequestAFullTeam.
  ///
  /// In en, this message translates to:
  /// **'Request a full team'**
  String get companyrequestAFullTeam;

  /// No description provided for @companyhiringWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Hiring workspace'**
  String get companyhiringWorkspace;

  /// No description provided for @companyrecruitmentPipeline.
  ///
  /// In en, this message translates to:
  /// **'Recruitment pipeline'**
  String get companyrecruitmentPipeline;

  /// No description provided for @companywithdrawnApplicationsAreExcludedFrom.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn applications are excluded from the pipeline and its counts.'**
  String get companywithdrawnApplicationsAreExcludedFrom;

  /// No description provided for @companytalentRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Talent recommendations'**
  String get companytalentRecommendations;

  /// No description provided for @companyrankedVerifiedFreelancersFromThe.
  ///
  /// In en, this message translates to:
  /// **'Ranked verified freelancers from the Business Suite directory.'**
  String get companyrankedVerifiedFreelancersFromThe;

  /// No description provided for @companyteamRequests.
  ///
  /// In en, this message translates to:
  /// **'Team requests'**
  String get companyteamRequests;

  /// No description provided for @companycreateTeamRequest.
  ///
  /// In en, this message translates to:
  /// **'Create team request'**
  String get companycreateTeamRequest;

  /// No description provided for @companyuploadAProjectBriefSelect.
  ///
  /// In en, this message translates to:
  /// **'Upload a project brief, select the roles you need and ask for a recommended team.'**
  String get companyuploadAProjectBriefSelect;

  /// No description provided for @companynoTeamRequestsYet.
  ///
  /// In en, this message translates to:
  /// **'No team requests yet.'**
  String get companynoTeamRequestsYet;

  /// No description provided for @companyteamContracts.
  ///
  /// In en, this message translates to:
  /// **'Team contracts'**
  String get companyteamContracts;

  /// No description provided for @companycreateContract.
  ///
  /// In en, this message translates to:
  /// **'Create contract'**
  String get companycreateContract;

  /// No description provided for @companycontractsAreCreatedAsDrafts.
  ///
  /// In en, this message translates to:
  /// **'Contracts are created as drafts, then sent to each participant for acceptance.'**
  String get companycontractsAreCreatedAsDrafts;

  /// No description provided for @companynoTeamContractsYet.
  ///
  /// In en, this message translates to:
  /// **'No team contracts yet.'**
  String get companynoTeamContractsYet;

  /// No description provided for @companysendToParticipants.
  ///
  /// In en, this message translates to:
  /// **'Send to participants'**
  String get companysendToParticipants;

  /// No description provided for @companycancelContract.
  ///
  /// In en, this message translates to:
  /// **'Cancel contract'**
  String get companycancelContract;

  /// No description provided for @companyprojectTeamRequest.
  ///
  /// In en, this message translates to:
  /// **'Project team request'**
  String get companyprojectTeamRequest;

  /// No description provided for @companyrolesNeeded.
  ///
  /// In en, this message translates to:
  /// **'Roles needed'**
  String get companyrolesNeeded;

  /// No description provided for @companyattachProjectBrief.
  ///
  /// In en, this message translates to:
  /// **'Attach project brief'**
  String get companyattachProjectBrief;

  /// No description provided for @companybriefDocumentsAreUploadedTo.
  ///
  /// In en, this message translates to:
  /// **'Brief documents are uploaded to Workfolio before the request is sent.'**
  String get companybriefDocumentsAreUploadedTo;

  /// No description provided for @companysendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get companysendRequest;

  /// No description provided for @companyfullTeamContract.
  ///
  /// In en, this message translates to:
  /// **'Full team contract'**
  String get companyfullTeamContract;

  /// No description provided for @companyparticipantsAndShares.
  ///
  /// In en, this message translates to:
  /// **'Participants and shares'**
  String get companyparticipantsAndShares;

  /// No description provided for @companytheContractIsADraft.
  ///
  /// In en, this message translates to:
  /// **'The contract is a draft until you send it. Each participant accepts or declines their share.'**
  String get companytheContractIsADraft;

  /// No description provided for @authcompanyTermsConditionsEgp25.
  ///
  /// In en, this message translates to:
  /// **'Company Terms & Conditions · EGP 25,000 / year'**
  String get authcompanyTermsConditionsEgp25;

  /// No description provided for @onboardingcouldNotOpenDocumentPicker.
  ///
  /// In en, this message translates to:
  /// **'Could not open document picker.'**
  String get onboardingcouldNotOpenDocumentPicker;

  /// No description provided for @onboardingenterAValidBusinessEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid business email.'**
  String get onboardingenterAValidBusinessEmail;

  /// No description provided for @onboardingeducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get onboardingeducation;

  /// No description provided for @onboardingprofessionalLinks.
  ///
  /// In en, this message translates to:
  /// **'Professional links'**
  String get onboardingprofessionalLinks;

  /// No description provided for @onboardingcompleteYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get onboardingcompleteYourProfile;

  /// No description provided for @onboardingchooseYourAccountTypeAnd.
  ///
  /// In en, this message translates to:
  /// **'Choose your account type and add your professional details.'**
  String get onboardingchooseYourAccountTypeAnd;

  /// No description provided for @onboardingemailVerificationNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verification: Not verified'**
  String get onboardingemailVerificationNotVerified;

  /// No description provided for @onboardingverificationEmailSentCheckYour.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent. Check your inbox.'**
  String get onboardingverificationEmailSentCheckYour;

  /// No description provided for @onboardingcouldNotSendTheVerification.
  ///
  /// In en, this message translates to:
  /// **'Could not send the verification email.'**
  String get onboardingcouldNotSendTheVerification;

  /// No description provided for @onboardingresendVerificationEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend verification email'**
  String get onboardingresendVerificationEmail;

  /// No description provided for @onboardinglegalDocumentation.
  ///
  /// In en, this message translates to:
  /// **'Legal documentation'**
  String get onboardinglegalDocumentation;

  /// No description provided for @onboardingbothDocumentCategoriesAreRequired.
  ///
  /// In en, this message translates to:
  /// **'Both document categories are required before accepting the company terms.'**
  String get onboardingbothDocumentCategoriesAreRequired;

  /// No description provided for @onboardingselectLegalDocuments.
  ///
  /// In en, this message translates to:
  /// **'Select legal documents'**
  String get onboardingselectLegalDocuments;

  /// No description provided for @onboardingfrontendPreviewSelectSampleDocuments.
  ///
  /// In en, this message translates to:
  /// **'Frontend preview: select sample documents only. Secure legal document upload and real review require the backend.'**
  String get onboardingfrontendPreviewSelectSampleDocuments;

  /// No description provided for @onboardingidentityAndSelfieVerificationAre.
  ///
  /// In en, this message translates to:
  /// **'Identity and selfie verification are required before restricted features are unlocked.'**
  String get onboardingidentityAndSelfieVerificationAre;

  /// No description provided for @onboardingprofileDetailsAreStoredOn.
  ///
  /// In en, this message translates to:
  /// **'Your profile details are saved to your Workfolio account when you continue.'**
  String get onboardingprofileDetailsAreStoredOn;

  /// No description provided for @onboardingcompleteTheHighlightedField.
  ///
  /// In en, this message translates to:
  /// **'Complete the highlighted field to continue.'**
  String get onboardingcompleteTheHighlightedField;

  /// No description provided for @onboardingselectBothCategoriesOf.
  ///
  /// In en, this message translates to:
  /// **'Select both categories of company documents.'**
  String get onboardingselectBothCategoriesOf;

  /// No description provided for @onboardingselectAnAccountType.
  ///
  /// In en, this message translates to:
  /// **'Select an account type'**
  String get onboardingselectAnAccountType;

  /// No description provided for @onboardingenterAValidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get onboardingenterAValidPhoneNumber;

  /// No description provided for @onboardingenterAValidEgyptianPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Egyptian phone number'**
  String get onboardingenterAValidEgyptianPhone;

  /// No description provided for @onboardingCompanyLogo.
  ///
  /// In en, this message translates to:
  /// **'Company logo'**
  String get onboardingCompanyLogo;

  /// No description provided for @onboardingProfilePicture.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get onboardingProfilePicture;

  /// No description provided for @profileAvailableForWork.
  ///
  /// In en, this message translates to:
  /// **'Available for work'**
  String get profileAvailableForWork;

  /// No description provided for @chatYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatYou;

  /// No description provided for @chatReactToMessage.
  ///
  /// In en, this message translates to:
  /// **'React to message'**
  String get chatReactToMessage;

  /// No description provided for @chatReplyToMessage.
  ///
  /// In en, this message translates to:
  /// **'Reply to message'**
  String get chatReplyToMessage;

  /// No description provided for @chatRemoveReaction.
  ///
  /// In en, this message translates to:
  /// **'Remove reaction'**
  String get chatRemoveReaction;

  /// No description provided for @chatReactionWow.
  ///
  /// In en, this message translates to:
  /// **'Wow'**
  String get chatReactionWow;

  /// No description provided for @chatReactionSad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get chatReactionSad;

  /// No description provided for @chatReactionApplause.
  ///
  /// In en, this message translates to:
  /// **'Applause'**
  String get chatReactionApplause;

  /// No description provided for @chatReactionCount.
  ///
  /// In en, this message translates to:
  /// **'{emoji} {count}'**
  String chatReactionCount(String emoji, int count);

  /// No description provided for @consultmyConsultations.
  ///
  /// In en, this message translates to:
  /// **'My consultations'**
  String get consultmyConsultations;

  /// No description provided for @consultnewConsultation.
  ///
  /// In en, this message translates to:
  /// **'New consultation'**
  String get consultnewConsultation;

  /// No description provided for @consultteamResponse.
  ///
  /// In en, this message translates to:
  /// **'Team response'**
  String get consultteamResponse;

  /// No description provided for @consultwriteAResponse.
  ///
  /// In en, this message translates to:
  /// **'Write a response'**
  String get consultwriteAResponse;

  /// No description provided for @consultsubmitResponse.
  ///
  /// In en, this message translates to:
  /// **'Submit response'**
  String get consultsubmitResponse;

  /// No description provided for @consultattachmentsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Attachments coming soon'**
  String get consultattachmentsComingSoon;

  /// No description provided for @consultsubmitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get consultsubmitRequest;

  /// No description provided for @workspaceaddEvidence.
  ///
  /// In en, this message translates to:
  /// **'Add evidence'**
  String get workspaceaddEvidence;

  /// No description provided for @workspaceattachEvidence.
  ///
  /// In en, this message translates to:
  /// **'Attach evidence'**
  String get workspaceattachEvidence;

  /// No description provided for @workspacedispute.
  ///
  /// In en, this message translates to:
  /// **'Dispute'**
  String get workspacedispute;

  /// No description provided for @workspaceresolutionIsHandledByPlatform.
  ///
  /// In en, this message translates to:
  /// **'Resolution is handled by platform administrators.'**
  String get workspaceresolutionIsHandledByPlatform;

  /// No description provided for @workspaceevidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence'**
  String get workspaceevidence;

  /// No description provided for @workspacenoEvidenceAttachedYet.
  ///
  /// In en, this message translates to:
  /// **'No evidence attached yet.'**
  String get workspacenoEvidenceAttachedYet;

  /// No description provided for @workspacecopyDownloadLink.
  ///
  /// In en, this message translates to:
  /// **'Copy download link'**
  String get workspacecopyDownloadLink;

  /// No description provided for @feedexplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get feedexplore;

  /// No description provided for @feedloadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get feedloadMore;

  /// No description provided for @feedcreateAPost.
  ///
  /// In en, this message translates to:
  /// **'Create a post'**
  String get feedcreateAPost;

  /// No description provided for @feedmeetYourCommunityFindYour.
  ///
  /// In en, this message translates to:
  /// **'Meet your community. Find your next opportunity.'**
  String get feedmeetYourCommunityFindYour;

  /// No description provided for @feedexploreJobs.
  ///
  /// In en, this message translates to:
  /// **'Explore jobs'**
  String get feedexploreJobs;

  /// No description provided for @feedpeopleToKnow.
  ///
  /// In en, this message translates to:
  /// **'People to know'**
  String get feedpeopleToKnow;

  /// No description provided for @feednoFreelancersLoadedYet.
  ///
  /// In en, this message translates to:
  /// **'No freelancers loaded yet.'**
  String get feednoFreelancersLoadedYet;

  /// No description provided for @feedseeAllTalent.
  ///
  /// In en, this message translates to:
  /// **'See all talent →'**
  String get feedseeAllTalent;

  /// No description provided for @feedtrendingSkills.
  ///
  /// In en, this message translates to:
  /// **'Trending skills'**
  String get feedtrendingSkills;

  /// No description provided for @feednoSkillsYet.
  ///
  /// In en, this message translates to:
  /// **'No skills yet.'**
  String get feednoSkillsYet;

  /// No description provided for @hiringsponsoredJobAdvertisements.
  ///
  /// In en, this message translates to:
  /// **'Sponsored job advertisements'**
  String get hiringsponsoredJobAdvertisements;

  /// No description provided for @hiringhiringProjects.
  ///
  /// In en, this message translates to:
  /// **'Hiring & projects'**
  String get hiringhiringProjects;

  /// No description provided for @hiringmyOpportunities.
  ///
  /// In en, this message translates to:
  /// **'My opportunities'**
  String get hiringmyOpportunities;

  /// No description provided for @hiringfindTheRightCreative.
  ///
  /// In en, this message translates to:
  /// **'Find the right creative'**
  String get hiringfindTheRightCreative;

  /// No description provided for @hiringbringYourIdeasToLife.
  ///
  /// In en, this message translates to:
  /// **'Bring your ideas to life with talented people ready to make them happen.'**
  String get hiringbringYourIdeasToLife;

  /// No description provided for @hiringmakeYourNextIdeaReal.
  ///
  /// In en, this message translates to:
  /// **'Make your next idea real.'**
  String get hiringmakeYourNextIdeaReal;

  /// No description provided for @hiringbrowseBySpecialty.
  ///
  /// In en, this message translates to:
  /// **'Browse by specialty'**
  String get hiringbrowseBySpecialty;

  /// No description provided for @hiringchooseACategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get hiringchooseACategory;

  /// No description provided for @hiringrecommendedFreelancers.
  ///
  /// In en, this message translates to:
  /// **'Recommended freelancers'**
  String get hiringrecommendedFreelancers;

  /// No description provided for @hiringviewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get hiringviewProfile;

  /// No description provided for @hiringshowAllFreelancers.
  ///
  /// In en, this message translates to:
  /// **'Show all freelancers'**
  String get hiringshowAllFreelancers;

  /// No description provided for @jobsfindYourNextOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Find your next opportunity'**
  String get jobsfindYourNextOpportunity;

  /// No description provided for @jobscuratedRolesWhereYourIdeas.
  ///
  /// In en, this message translates to:
  /// **'Curated roles where your ideas can make a difference.'**
  String get jobscuratedRolesWhereYourIdeas;

  /// No description provided for @jobsbrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get jobsbrowse;

  /// No description provided for @jobsmanage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get jobsmanage;

  /// No description provided for @jobsjobVacancies.
  ///
  /// In en, this message translates to:
  /// **'Job vacancies'**
  String get jobsjobVacancies;

  /// No description provided for @jobsfreelanceProjects.
  ///
  /// In en, this message translates to:
  /// **'Freelance projects'**
  String get jobsfreelanceProjects;

  /// No description provided for @jobsfilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get jobsfilters;

  /// No description provided for @jobsnoOpportunitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No opportunities found'**
  String get jobsnoOpportunitiesFound;

  /// No description provided for @jobstryChangingYourSearchOr.
  ///
  /// In en, this message translates to:
  /// **'Try changing your search or filters.'**
  String get jobstryChangingYourSearchOr;

  /// No description provided for @authworkfolio.
  ///
  /// In en, this message translates to:
  /// **'workfolio'**
  String get authworkfolio;

  /// No description provided for @messagescouldNotSendTheMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not send the message.'**
  String get messagescouldNotSendTheMessage;

  /// No description provided for @messagesreportConversation.
  ///
  /// In en, this message translates to:
  /// **'Report conversation'**
  String get messagesreportConversation;

  /// No description provided for @messagesreportASuspectedViolationHarassment.
  ///
  /// In en, this message translates to:
  /// **'Report a suspected violation, harassment, payment issue, or project dispute.'**
  String get messagesreportASuspectedViolationHarassment;

  /// No description provided for @messagesreport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get messagesreport;

  /// No description provided for @messagescouldNotSubmitTheReport.
  ///
  /// In en, this message translates to:
  /// **'Could not submit the report.'**
  String get messagescouldNotSubmitTheReport;

  /// No description provided for @messagescouldNotStartTheConversation.
  ///
  /// In en, this message translates to:
  /// **'Could not start the conversation.'**
  String get messagescouldNotStartTheConversation;

  /// No description provided for @messagespickUpWhereYourNext.
  ///
  /// In en, this message translates to:
  /// **'Pick up where your next great collaboration starts.'**
  String get messagespickUpWhereYourNext;

  /// No description provided for @messagesofficialOffer.
  ///
  /// In en, this message translates to:
  /// **'Official offer'**
  String get messagesofficialOffer;

  /// No description provided for @messagesprojectWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Project workspace'**
  String get messagesprojectWorkspace;

  /// No description provided for @messagespreviewThisLooksLikeIt.
  ///
  /// In en, this message translates to:
  /// **'Preview: this looks like it contains contact or payment details. Workfolio checks it on send.'**
  String get messagespreviewThisLooksLikeIt;

  /// No description provided for @messagesnewConversation.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get messagesnewConversation;

  /// No description provided for @notificationscouldNotMarkNotificationsRead.
  ///
  /// In en, this message translates to:
  /// **'Could not mark notifications read.'**
  String get notificationscouldNotMarkNotificationsRead;

  /// No description provided for @notificationsmarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsmarkAllRead;

  /// No description provided for @notificationslikesRepostsCommentsReactionsFollows.
  ///
  /// In en, this message translates to:
  /// **'Likes, reposts, comments, reactions, follows, and more.'**
  String get notificationslikesRepostsCommentsReactionsFollows;

  /// No description provided for @workspaceopportunityPublished.
  ///
  /// In en, this message translates to:
  /// **'Opportunity published.'**
  String get workspaceopportunityPublished;

  /// No description provided for @workspaceunlimitedOffersBusinessSuitePro.
  ///
  /// In en, this message translates to:
  /// **'Unlimited offers · Business Suite Pro'**
  String get workspaceunlimitedOffersBusinessSuitePro;

  /// No description provided for @workspacejobVacancy.
  ///
  /// In en, this message translates to:
  /// **'Job vacancy'**
  String get workspacejobVacancy;

  /// No description provided for @workspacefreelanceProject.
  ///
  /// In en, this message translates to:
  /// **'Freelance project'**
  String get workspacefreelanceProject;

  /// No description provided for @workspaceonlyVerifiedIndividualHirersAnd.
  ///
  /// In en, this message translates to:
  /// **'Only verified individual Hirers and active Business Suite Pro companies can post opportunities.'**
  String get workspaceonlyVerifiedIndividualHirersAnd;

  /// No description provided for @workspaceback.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get workspaceback;

  /// No description provided for @workspacedeleteThisOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Delete this opportunity?'**
  String get workspacedeleteThisOpportunity;

  /// No description provided for @workspacedelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get workspacedelete;

  /// No description provided for @workspacemyJobs.
  ///
  /// In en, this message translates to:
  /// **'My jobs'**
  String get workspacemyJobs;

  /// No description provided for @workspacemyProjects.
  ///
  /// In en, this message translates to:
  /// **'My projects'**
  String get workspacemyProjects;

  /// No description provided for @workspaceedit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get workspaceedit;

  /// No description provided for @workspaceapplications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get workspaceapplications;

  /// No description provided for @profileuploadPortfolioWork.
  ///
  /// In en, this message translates to:
  /// **'Upload portfolio work'**
  String get profileuploadPortfolioWork;

  /// No description provided for @profilephotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get profilephotos;

  /// No description provided for @profilefiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get profilefiles;

  /// No description provided for @profilephotosOrFilesUpTo.
  ///
  /// In en, this message translates to:
  /// **'Photos or files • Up to 2 MB per attachment for local storage.'**
  String get profilephotosOrFilesUpTo;

  /// No description provided for @profileaddToPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Add to portfolio'**
  String get profileaddToPortfolio;

  /// No description provided for @profileclose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get profileclose;

  /// No description provided for @profileprofessionalInformation.
  ///
  /// In en, this message translates to:
  /// **'Professional information'**
  String get profileprofessionalInformation;

  /// No description provided for @profilepinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get profilepinned;

  /// No description provided for @profilepostsAndReposts.
  ///
  /// In en, this message translates to:
  /// **'Posts and reposts'**
  String get profilepostsAndReposts;

  /// No description provided for @workspaceofficialOffersLiveProjectsDeliverables.
  ///
  /// In en, this message translates to:
  /// **'Official offers, live projects, deliverables, extensions and disputes.'**
  String get workspaceofficialOffersLiveProjectsDeliverables;

  /// No description provided for @workspacemyTeamContracts.
  ///
  /// In en, this message translates to:
  /// **'My team contracts'**
  String get workspacemyTeamContracts;

  /// No description provided for @workspaceopenDispute.
  ///
  /// In en, this message translates to:
  /// **'Open dispute'**
  String get workspaceopenDispute;

  /// No description provided for @workspaceopenWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Open workspace'**
  String get workspaceopenWorkspace;

  /// No description provided for @workspacefundEscrow.
  ///
  /// In en, this message translates to:
  /// **'Fund escrow'**
  String get workspacefundEscrow;

  /// No description provided for @workspacesend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get workspacesend;

  /// No description provided for @workspacewithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get workspacewithdraw;

  /// No description provided for @workspaceaccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get workspaceaccept;

  /// No description provided for @workspacedecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get workspacedecline;

  /// No description provided for @workspacethisProfileHasNoServer.
  ///
  /// In en, this message translates to:
  /// **'This profile has no server account to hire.'**
  String get workspacethisProfileHasNoServer;

  /// No description provided for @workspacesaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get workspacesaveDraft;

  /// No description provided for @workspacesaveSend.
  ///
  /// In en, this message translates to:
  /// **'Save & send'**
  String get workspacesaveSend;

  /// No description provided for @notificationspushDeliveryIsNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Push delivery is not configured in this build. Install a PushTokenAdapter to register this device.'**
  String get notificationspushDeliveryIsNotConfigured;

  /// No description provided for @notificationsthisDeviceIsRegistered.
  ///
  /// In en, this message translates to:
  /// **'This device is registered.'**
  String get notificationsthisDeviceIsRegistered;

  /// No description provided for @notificationsphonesAndTabletsThatReceive.
  ///
  /// In en, this message translates to:
  /// **'Phones and tablets that receive Workfolio push notifications.'**
  String get notificationsphonesAndTabletsThatReceive;

  /// No description provided for @notificationsnoDevicesRegisteredYet.
  ///
  /// In en, this message translates to:
  /// **'No devices registered yet.'**
  String get notificationsnoDevicesRegisteredYet;

  /// No description provided for @notificationsregisterThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Register this device'**
  String get notificationsregisterThisDevice;

  /// No description provided for @workspaceunblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get workspaceunblock;

  /// No description provided for @searchsearchDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Search & discovery'**
  String get searchsearchDiscovery;

  /// No description provided for @searchopenJobs.
  ///
  /// In en, this message translates to:
  /// **'Open jobs'**
  String get searchopenJobs;

  /// No description provided for @searchsearchAllJobs.
  ///
  /// In en, this message translates to:
  /// **'Search all jobs'**
  String get searchsearchAllJobs;

  /// No description provided for @searchdescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get searchdescription;

  /// No description provided for @profilereportThisProfile.
  ///
  /// In en, this message translates to:
  /// **'Report this profile'**
  String get profilereportThisProfile;

  /// No description provided for @profilerateThisTalent.
  ///
  /// In en, this message translates to:
  /// **'Rate this talent'**
  String get profilerateThisTalent;

  /// No description provided for @profilesubmitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get profilesubmitReview;

  /// No description provided for @profilebackToTalent.
  ///
  /// In en, this message translates to:
  /// **'Back to talent'**
  String get profilebackToTalent;

  /// No description provided for @profileabout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get profileabout;

  /// No description provided for @profileskills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get profileskills;

  /// No description provided for @profilerate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get profilerate;

  /// No description provided for @profileselectedWork.
  ///
  /// In en, this message translates to:
  /// **'Selected work'**
  String get profileselectedWork;

  /// No description provided for @workspaceteamContractsAssignedToYou.
  ///
  /// In en, this message translates to:
  /// **'Team contracts assigned to you. Accept or decline your share when a company sends one.'**
  String get workspaceteamContractsAssignedToYou;

  /// No description provided for @workspaceauthorizedDownloadLink.
  ///
  /// In en, this message translates to:
  /// **'Authorized download link'**
  String get workspaceauthorizedDownloadLink;

  /// No description provided for @workspacecopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get workspacecopyLink;

  /// No description provided for @workspaceopenADispute.
  ///
  /// In en, this message translates to:
  /// **'Open a dispute'**
  String get workspaceopenADispute;

  /// No description provided for @workspaceanOpenDisputeFreezesDeliverable.
  ///
  /// In en, this message translates to:
  /// **'An open dispute freezes deliverable and extension actions.'**
  String get workspaceanOpenDisputeFreezesDeliverable;

  /// No description provided for @workspacesubmitDeliverable.
  ///
  /// In en, this message translates to:
  /// **'Submit deliverable'**
  String get workspacesubmitDeliverable;

  /// No description provided for @workspacerequestExtension.
  ///
  /// In en, this message translates to:
  /// **'Request extension'**
  String get workspacerequestExtension;

  /// No description provided for @workspacedeliverables.
  ///
  /// In en, this message translates to:
  /// **'Deliverables'**
  String get workspacedeliverables;

  /// No description provided for @workspaceapprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get workspaceapprove;

  /// No description provided for @workspacerequestRevision.
  ///
  /// In en, this message translates to:
  /// **'Request revision'**
  String get workspacerequestRevision;

  /// No description provided for @workspacedeadlineExtensions.
  ///
  /// In en, this message translates to:
  /// **'Deadline extensions'**
  String get workspacedeadlineExtensions;

  /// No description provided for @workspacereject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get workspacereject;

  /// No description provided for @adminquestionsSentToTheWorkfolio.
  ///
  /// In en, this message translates to:
  /// **'Questions sent to the Workfolio team.'**
  String get adminquestionsSentToTheWorkfolio;

  /// No description provided for @adminsendAnswer.
  ///
  /// In en, this message translates to:
  /// **'Send answer'**
  String get adminsendAnswer;

  /// No description provided for @adminworkspaceDisputesResolvingSettlesHeld.
  ///
  /// In en, this message translates to:
  /// **'Workspace disputes. Resolving settles held escrow.'**
  String get adminworkspaceDisputesResolvingSettlesHeld;

  /// No description provided for @admininspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect'**
  String get admininspect;

  /// No description provided for @adminnoEvidenceAttached.
  ///
  /// In en, this message translates to:
  /// **'No evidence attached.'**
  String get adminnoEvidenceAttached;

  /// No description provided for @adminresolveDispute.
  ///
  /// In en, this message translates to:
  /// **'Resolve dispute'**
  String get adminresolveDispute;

  /// No description provided for @adminreleaseToFreelancer.
  ///
  /// In en, this message translates to:
  /// **'Release to freelancer'**
  String get adminreleaseToFreelancer;

  /// No description provided for @adminrefundToClient.
  ///
  /// In en, this message translates to:
  /// **'Refund to client'**
  String get adminrefundToClient;

  /// No description provided for @adminpartialSplit.
  ///
  /// In en, this message translates to:
  /// **'Partial split'**
  String get adminpartialSplit;

  /// No description provided for @adminresolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get adminresolve;

  /// No description provided for @adminproductFeedbackSubmittedByUsers.
  ///
  /// In en, this message translates to:
  /// **'Product feedback submitted by users.'**
  String get adminproductFeedbackSubmittedByUsers;

  /// No description provided for @admintriage.
  ///
  /// In en, this message translates to:
  /// **'Triage'**
  String get admintriage;

  /// No description provided for @adminopen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get adminopen;

  /// No description provided for @admintriaged.
  ///
  /// In en, this message translates to:
  /// **'Triaged'**
  String get admintriaged;

  /// No description provided for @adminresolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get adminresolved;

  /// No description provided for @admindismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get admindismissed;

  /// No description provided for @adminsaveTriage.
  ///
  /// In en, this message translates to:
  /// **'Save triage'**
  String get adminsaveTriage;

  /// No description provided for @adminwithdrawalRequestsPayingWritesA.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal requests. Paying writes a ledger entry.'**
  String get adminwithdrawalRequestsPayingWritesA;

  /// No description provided for @adminprocess.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get adminprocess;

  /// No description provided for @adminprocessPayout.
  ///
  /// In en, this message translates to:
  /// **'Process payout'**
  String get adminprocessPayout;

  /// No description provided for @adminthisRequestHasAlreadyBeen.
  ///
  /// In en, this message translates to:
  /// **'This request has already been finalized.'**
  String get adminthisRequestHasAlreadyBeen;

  /// No description provided for @adminapply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get adminapply;

  /// No description provided for @adminuserReportsWithOptionalTakedown.
  ///
  /// In en, this message translates to:
  /// **'User reports with optional takedown or author ban.'**
  String get adminuserReportsWithOptionalTakedown;

  /// No description provided for @adminresolveReport.
  ///
  /// In en, this message translates to:
  /// **'Resolve report'**
  String get adminresolveReport;

  /// No description provided for @adminreviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get adminreviewed;

  /// No description provided for @adminnoAction.
  ///
  /// In en, this message translates to:
  /// **'No action'**
  String get adminnoAction;

  /// No description provided for @admintakeDownContent.
  ///
  /// In en, this message translates to:
  /// **'Take down content'**
  String get admintakeDownContent;

  /// No description provided for @adminbanAuthor.
  ///
  /// In en, this message translates to:
  /// **'Ban author'**
  String get adminbanAuthor;

  /// No description provided for @adminflaggedConversationsMessageInspectionIs.
  ///
  /// In en, this message translates to:
  /// **'Flagged conversations. Message inspection is written to the audit log.'**
  String get adminflaggedConversationsMessageInspectionIs;

  /// No description provided for @adminparticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants: '**
  String get adminparticipants;

  /// No description provided for @admininspectMessages.
  ///
  /// In en, this message translates to:
  /// **'Inspect messages'**
  String get admininspectMessages;

  /// No description provided for @adminconversationMessages.
  ///
  /// In en, this message translates to:
  /// **'Conversation messages'**
  String get adminconversationMessages;

  /// No description provided for @adminaccessToTheseMessagesIs.
  ///
  /// In en, this message translates to:
  /// **'Access to these messages is recorded in the moderation '**
  String get adminaccessToTheseMessagesIs;

  /// No description provided for @adminnoMessagesFound.
  ///
  /// In en, this message translates to:
  /// **'No messages found.'**
  String get adminnoMessagesFound;

  /// No description provided for @adminflaggedMessage.
  ///
  /// In en, this message translates to:
  /// **'Flagged message'**
  String get adminflaggedMessage;

  /// No description provided for @adminresolveSafetyAlert.
  ///
  /// In en, this message translates to:
  /// **'Resolve safety alert'**
  String get adminresolveSafetyAlert;

  /// No description provided for @adminpreviewUnavailableForThisFile.
  ///
  /// In en, this message translates to:
  /// **'Preview unavailable for this file type'**
  String get adminpreviewUnavailableForThisFile;

  /// No description provided for @adminsignedLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Signed link copied.'**
  String get adminsignedLinkCopied;

  /// No description provided for @admincopySignedLink.
  ///
  /// In en, this message translates to:
  /// **'Copy signed link'**
  String get admincopySignedLink;

  /// No description provided for @adminbanSuspendOrUnbanA.
  ///
  /// In en, this message translates to:
  /// **'Ban, suspend or unban a user'**
  String get adminbanSuspendOrUnbanA;

  /// No description provided for @admintheServerModeratesByUser.
  ///
  /// In en, this message translates to:
  /// **'The server moderates by user id: open a profile, a report or a '**
  String get admintheServerModeratesByUser;

  /// No description provided for @adminbanSuspend.
  ///
  /// In en, this message translates to:
  /// **'Ban / suspend'**
  String get adminbanSuspend;

  /// No description provided for @adminunban.
  ///
  /// In en, this message translates to:
  /// **'Unban'**
  String get adminunban;

  /// No description provided for @adminapplyModeration.
  ///
  /// In en, this message translates to:
  /// **'Apply moderation'**
  String get adminapplyModeration;

  /// No description provided for @adminidentityAndCompanyDocumentsAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Identity and company documents awaiting review.'**
  String get adminidentityAndCompanyDocumentsAwaiting;

  /// No description provided for @adminsignedDocumentPreviews.
  ///
  /// In en, this message translates to:
  /// **'Signed document previews'**
  String get adminsignedDocumentPreviews;

  /// No description provided for @jobsmyApplications.
  ///
  /// In en, this message translates to:
  /// **'My applications'**
  String get jobsmyApplications;

  /// No description provided for @jobsjobApplications.
  ///
  /// In en, this message translates to:
  /// **'Job applications'**
  String get jobsjobApplications;

  /// No description provided for @jobsnoJobApplications.
  ///
  /// In en, this message translates to:
  /// **'No job applications.'**
  String get jobsnoJobApplications;

  /// No description provided for @jobsprojectProposals.
  ///
  /// In en, this message translates to:
  /// **'Project proposals'**
  String get jobsprojectProposals;

  /// No description provided for @jobsnoProjectProposals.
  ///
  /// In en, this message translates to:
  /// **'No project proposals.'**
  String get jobsnoProjectProposals;

  /// No description provided for @jobsaboutThisOpportunity.
  ///
  /// In en, this message translates to:
  /// **'About this opportunity'**
  String get jobsaboutThisOpportunity;

  /// No description provided for @jobswithdrawApplication.
  ///
  /// In en, this message translates to:
  /// **'Withdraw application'**
  String get jobswithdrawApplication;

  /// No description provided for @jobsapplyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply Now'**
  String get jobsapplyNow;

  /// No description provided for @jobsfilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get jobsfilter;

  /// No description provided for @jobsworkMode.
  ///
  /// In en, this message translates to:
  /// **'Work Mode'**
  String get jobsworkMode;

  /// No description provided for @jobsreset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get jobsreset;

  /// No description provided for @jobsapplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get jobsapplyFilters;

  /// No description provided for @jobsremoveFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get jobsremoveFromSaved;

  /// No description provided for @jobssavedOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Saved opportunities'**
  String get jobssavedOpportunities;

  /// No description provided for @jobssavedJobs.
  ///
  /// In en, this message translates to:
  /// **'Saved jobs'**
  String get jobssavedJobs;

  /// No description provided for @jobsnoSavedJobs.
  ///
  /// In en, this message translates to:
  /// **'No saved jobs.'**
  String get jobsnoSavedJobs;

  /// No description provided for @jobssavedProjects.
  ///
  /// In en, this message translates to:
  /// **'Saved projects'**
  String get jobssavedProjects;

  /// No description provided for @jobsnoSavedProjects.
  ///
  /// In en, this message translates to:
  /// **'No saved projects.'**
  String get jobsnoSavedProjects;

  /// No description provided for @paymentssecureCheckout.
  ///
  /// In en, this message translates to:
  /// **'Secure checkout'**
  String get paymentssecureCheckout;

  /// No description provided for @paymentspaymentIsCompletedOnThe.
  ///
  /// In en, this message translates to:
  /// **'Payment is completed on the provider page'**
  String get paymentspaymentIsCompletedOnThe;

  /// No description provided for @paymentsopenCheckout.
  ///
  /// In en, this message translates to:
  /// **'Open checkout'**
  String get paymentsopenCheckout;

  /// No description provided for @paymentscontinueToPayment.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get paymentscontinueToPayment;

  /// No description provided for @paymentssponsorAJob.
  ///
  /// In en, this message translates to:
  /// **'Sponsor a job'**
  String get paymentssponsorAJob;

  /// No description provided for @paymentspublishAJobFirstThen.
  ///
  /// In en, this message translates to:
  /// **'Publish a job first, then you can sponsor it.'**
  String get paymentspublishAJobFirstThen;

  /// No description provided for @paymentsclosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get paymentsclosed;

  /// No description provided for @paymentspayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentspayments;

  /// No description provided for @paymentspaymentCenter.
  ///
  /// In en, this message translates to:
  /// **'Payment center'**
  String get paymentspaymentCenter;

  /// No description provided for @paymentsbalancesSubscriptionsPayoutsAndReceipts.
  ///
  /// In en, this message translates to:
  /// **'Balances, subscriptions, payouts and receipts from the server.'**
  String get paymentsbalancesSubscriptionsPayoutsAndReceipts;

  /// No description provided for @paymentspayoutMethods.
  ///
  /// In en, this message translates to:
  /// **'Payout methods'**
  String get paymentspayoutMethods;

  /// No description provided for @paymentsaddPayoutMethod.
  ///
  /// In en, this message translates to:
  /// **'Add payout method'**
  String get paymentsaddPayoutMethod;

  /// No description provided for @paymentspayoutRequests.
  ///
  /// In en, this message translates to:
  /// **'Payout requests'**
  String get paymentspayoutRequests;

  /// No description provided for @paymentsrequestPayout.
  ///
  /// In en, this message translates to:
  /// **'Request payout'**
  String get paymentsrequestPayout;

  /// No description provided for @paymentsaddAPayoutMethodTo.
  ///
  /// In en, this message translates to:
  /// **'Add a payout method to request a withdrawal.'**
  String get paymentsaddAPayoutMethodTo;

  /// No description provided for @paymentsbank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get paymentsbank;

  /// No description provided for @paymentswallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get paymentswallet;

  /// No description provided for @paymentsmakeThisTheDefaultMethod.
  ///
  /// In en, this message translates to:
  /// **'Make this the default method'**
  String get paymentsmakeThisTheDefaultMethod;

  /// No description provided for @paymentsrequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get paymentsrequest;

  /// No description provided for @paymentsfeatureAnOpenJobIn.
  ///
  /// In en, this message translates to:
  /// **'Feature an open job in the feed. Sponsorship is purchased per job and activated after the provider confirms payment.'**
  String get paymentsfeatureAnOpenJobIn;

  /// No description provided for @paymentstransactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get paymentstransactionHistory;

  /// No description provided for @profileeditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileeditProfile;

  /// No description provided for @profileuploadProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload profile photo'**
  String get profileuploadProfilePhoto;

  /// No description provided for @profilecreatePost.
  ///
  /// In en, this message translates to:
  /// **'Create post'**
  String get profilecreatePost;

  /// No description provided for @profileuploadPortfolioMedia.
  ///
  /// In en, this message translates to:
  /// **'Upload portfolio media'**
  String get profileuploadPortfolioMedia;

  /// No description provided for @profilemediaPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Media / Portfolio'**
  String get profilemediaPortfolio;

  /// No description provided for @profileuploadMedia.
  ///
  /// In en, this message translates to:
  /// **'Upload media'**
  String get profileuploadMedia;

  /// No description provided for @profiledownloadFile.
  ///
  /// In en, this message translates to:
  /// **'Download file'**
  String get profiledownloadFile;

  /// No description provided for @profileexclusiveHiringDashboardUnlimitedPosts.
  ///
  /// In en, this message translates to:
  /// **'Exclusive hiring dashboard, unlimited posts and offers, candidate recommendations and full project team matching.'**
  String get profileexclusiveHiringDashboardUnlimitedPosts;

  /// No description provided for @profilesubmittedForReviewPending.
  ///
  /// In en, this message translates to:
  /// **'Submitted for review · Pending'**
  String get profilesubmittedForReviewPending;

  /// No description provided for @profilesubmitForReview.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get profilesubmitForReview;

  /// No description provided for @profilecommercialRegistration.
  ///
  /// In en, this message translates to:
  /// **'Commercial registration'**
  String get profilecommercialRegistration;

  /// No description provided for @profiletaxSupportingDocuments.
  ///
  /// In en, this message translates to:
  /// **'Tax / supporting documents'**
  String get profiletaxSupportingDocuments;

  /// No description provided for @profilebothCategoriesAreRequiredDocuments.
  ///
  /// In en, this message translates to:
  /// **'Both categories are required. Documents are uploaded securely when you submit.'**
  String get profilebothCategoriesAreRequiredDocuments;

  /// No description provided for @profilesubmitCompanyVerification.
  ///
  /// In en, this message translates to:
  /// **'Submit company verification'**
  String get profilesubmitCompanyVerification;

  /// No description provided for @settings100.
  ///
  /// In en, this message translates to:
  /// **'1.0.0'**
  String get settings100;

  /// No description provided for @settingsflutter.
  ///
  /// In en, this message translates to:
  /// **'Flutter'**
  String get settingsflutter;

  /// No description provided for @feedprojectOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Project opportunity'**
  String get feedprojectOpportunity;

  /// No description provided for @adminAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get adminAction;

  /// No description provided for @adminDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get adminDuration;

  /// No description provided for @adminUserId.
  ///
  /// In en, this message translates to:
  /// **'User id'**
  String get adminUserId;

  /// No description provided for @adminModerationAction.
  ///
  /// In en, this message translates to:
  /// **'Moderation action'**
  String get adminModerationAction;

  /// No description provided for @adminReasonStored.
  ///
  /// In en, this message translates to:
  /// **'Reason (stored on the account)'**
  String get adminReasonStored;

  /// No description provided for @adminReasonNoteAudit.
  ///
  /// In en, this message translates to:
  /// **'Reason / note (audit record)'**
  String get adminReasonNoteAudit;

  /// No description provided for @adminBanDurationDays.
  ///
  /// In en, this message translates to:
  /// **'Ban duration in days (empty = permanent)'**
  String get adminBanDurationDays;

  /// No description provided for @adminResolutionStatus.
  ///
  /// In en, this message translates to:
  /// **'Resolution status'**
  String get adminResolutionStatus;

  /// No description provided for @adminReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Review note'**
  String get adminReviewNote;

  /// No description provided for @adminReviewNoteShared.
  ///
  /// In en, this message translates to:
  /// **'Review note (shared with the account)'**
  String get adminReviewNoteShared;

  /// No description provided for @adminIdPhoto.
  ///
  /// In en, this message translates to:
  /// **'ID photo'**
  String get adminIdPhoto;

  /// No description provided for @adminSelfie.
  ///
  /// In en, this message translates to:
  /// **'Selfie'**
  String get adminSelfie;

  /// No description provided for @adminOutcome.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get adminOutcome;

  /// No description provided for @adminReleaseEgp.
  ///
  /// In en, this message translates to:
  /// **'Release (EGP)'**
  String get adminReleaseEgp;

  /// No description provided for @adminRefundEgp.
  ///
  /// In en, this message translates to:
  /// **'Refund (EGP)'**
  String get adminRefundEgp;

  /// No description provided for @adminResolutionNoteAudit.
  ///
  /// In en, this message translates to:
  /// **'Resolution note (audit record)'**
  String get adminResolutionNoteAudit;

  /// No description provided for @adminNewStatus.
  ///
  /// In en, this message translates to:
  /// **'New status'**
  String get adminNewStatus;

  /// No description provided for @adminProcessingNote.
  ///
  /// In en, this message translates to:
  /// **'Processing note'**
  String get adminProcessingNote;

  /// No description provided for @adminResponse.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get adminResponse;

  /// No description provided for @adminSendAnswerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send this answer?'**
  String get adminSendAnswerConfirm;

  /// No description provided for @adminConsultationAnsweredNotice.
  ///
  /// In en, this message translates to:
  /// **'The user is notified and the consultation becomes answered. Answers cannot be edited from this screen.'**
  String get adminConsultationAnsweredNotice;

  /// No description provided for @adminStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminStatus;

  /// No description provided for @paymentsAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get paymentsAccountName;

  /// No description provided for @paymentsAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get paymentsAccountNumber;

  /// No description provided for @paymentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get paymentsLabel;

  /// No description provided for @paymentsAmountEgp.
  ///
  /// In en, this message translates to:
  /// **'Amount (EGP)'**
  String get paymentsAmountEgp;

  /// No description provided for @paymentsNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get paymentsNote;

  /// No description provided for @paymentsPayoutMethod.
  ///
  /// In en, this message translates to:
  /// **'Payout method'**
  String get paymentsPayoutMethod;

  /// No description provided for @paymentsType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get paymentsType;

  /// No description provided for @paymentsSponsoredJobAdvertisement.
  ///
  /// In en, this message translates to:
  /// **'Sponsored job advertisement'**
  String get paymentsSponsoredJobAdvertisement;

  /// No description provided for @sharedEgpHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5000'**
  String get sharedEgpHint;

  /// No description provided for @sharedUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://…'**
  String get sharedUrlHint;

  /// No description provided for @onboardingAccountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get onboardingAccountType;

  /// No description provided for @onboardingAddAnotherLink.
  ///
  /// In en, this message translates to:
  /// **'Add another link'**
  String get onboardingAddAnotherLink;

  /// No description provided for @onboardingEgyptianUniversities.
  ///
  /// In en, this message translates to:
  /// **'Egyptian universities'**
  String get onboardingEgyptianUniversities;

  /// No description provided for @onboardingPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get onboardingPhoneNumber;

  /// No description provided for @onboardingRemoveDocument.
  ///
  /// In en, this message translates to:
  /// **'Remove document'**
  String get onboardingRemoveDocument;

  /// No description provided for @onboardingRemoveLink.
  ///
  /// In en, this message translates to:
  /// **'Remove link'**
  String get onboardingRemoveLink;

  /// No description provided for @onboardingSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get onboardingSelectCountry;

  /// No description provided for @onboardingSelectGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Select governorate'**
  String get onboardingSelectGovernorate;

  /// No description provided for @onboardingSelectMajor.
  ///
  /// In en, this message translates to:
  /// **'Select major'**
  String get onboardingSelectMajor;

  /// No description provided for @onboardingSelectWebsite.
  ///
  /// In en, this message translates to:
  /// **'Select website'**
  String get onboardingSelectWebsite;

  /// No description provided for @onboardingWebsiteName.
  ///
  /// In en, this message translates to:
  /// **'Website name'**
  String get onboardingWebsiteName;

  /// No description provided for @companyAddAnotherRole.
  ///
  /// In en, this message translates to:
  /// **'Add another role'**
  String get companyAddAnotherRole;

  /// No description provided for @companyAddRole.
  ///
  /// In en, this message translates to:
  /// **'Add role'**
  String get companyAddRole;

  /// No description provided for @companyAdvanceStage.
  ///
  /// In en, this message translates to:
  /// **'Advance stage'**
  String get companyAdvanceStage;

  /// No description provided for @companyContractTerms.
  ///
  /// In en, this message translates to:
  /// **'Contract terms and responsibilities'**
  String get companyContractTerms;

  /// No description provided for @companyContractTitle.
  ///
  /// In en, this message translates to:
  /// **'Contract title'**
  String get companyContractTitle;

  /// No description provided for @companyProjectBriefDeliverables.
  ///
  /// In en, this message translates to:
  /// **'Project brief and required deliverables'**
  String get companyProjectBriefDeliverables;

  /// No description provided for @companyProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Project title'**
  String get companyProjectTitle;

  /// No description provided for @companyScopeDeliverables.
  ///
  /// In en, this message translates to:
  /// **'Scope and deliverables'**
  String get companyScopeDeliverables;

  /// No description provided for @companyShareEgp.
  ///
  /// In en, this message translates to:
  /// **'Share (EGP)'**
  String get companyShareEgp;

  /// No description provided for @hiringAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get hiringAll;

  /// No description provided for @hiringGraphicDesign.
  ///
  /// In en, this message translates to:
  /// **'Graphic design'**
  String get hiringGraphicDesign;

  /// No description provided for @hiringUiUxDesign.
  ///
  /// In en, this message translates to:
  /// **'UI / UX design'**
  String get hiringUiUxDesign;

  /// No description provided for @hiringIllustration.
  ///
  /// In en, this message translates to:
  /// **'Illustration'**
  String get hiringIllustration;

  /// No description provided for @hiringMotionDesign.
  ///
  /// In en, this message translates to:
  /// **'Motion design'**
  String get hiringMotionDesign;

  /// No description provided for @hiringPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photography'**
  String get hiringPhotography;

  /// No description provided for @hiringWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get hiringWriting;

  /// No description provided for @jobsApplyForThisJob.
  ///
  /// In en, this message translates to:
  /// **'Apply for this job?'**
  String get jobsApplyForThisJob;

  /// No description provided for @jobsSubmitProposal.
  ///
  /// In en, this message translates to:
  /// **'Submit a proposal'**
  String get jobsSubmitProposal;

  /// No description provided for @workspaceRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get workspaceRefresh;

  /// No description provided for @workspaceNoteForClient.
  ///
  /// In en, this message translates to:
  /// **'Note for the client (optional)'**
  String get workspaceNoteForClient;

  /// No description provided for @workspaceReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get workspaceReason;

  /// No description provided for @workspaceRequestDeadlineExtension.
  ///
  /// In en, this message translates to:
  /// **'Request a deadline extension'**
  String get workspaceRequestDeadlineExtension;

  /// No description provided for @workspaceWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get workspaceWhatHappened;

  /// No description provided for @workspaceWhatShouldChange.
  ///
  /// In en, this message translates to:
  /// **'What should change?'**
  String get workspaceWhatShouldChange;

  /// No description provided for @workspaceWhyMoreTime.
  ///
  /// In en, this message translates to:
  /// **'Why is more time needed?'**
  String get workspaceWhyMoreTime;

  /// No description provided for @messagesSearchPeople.
  ///
  /// In en, this message translates to:
  /// **'Search people'**
  String get messagesSearchPeople;

  /// No description provided for @messagesWhatHappenedOptional.
  ///
  /// In en, this message translates to:
  /// **'What happened? (optional)'**
  String get messagesWhatHappenedOptional;

  /// No description provided for @feedSearchTheFeed.
  ///
  /// In en, this message translates to:
  /// **'Search the feed'**
  String get feedSearchTheFeed;

  /// No description provided for @profileProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Project title'**
  String get profileProjectTitle;

  /// No description provided for @profileWhatWouldYouLikeToShare.
  ///
  /// In en, this message translates to:
  /// **'What would you like to share?'**
  String get profileWhatWouldYouLikeToShare;

  /// No description provided for @profileYourPost.
  ///
  /// In en, this message translates to:
  /// **'Your post'**
  String get profileYourPost;

  /// No description provided for @profileShareExperienceOptional.
  ///
  /// In en, this message translates to:
  /// **'Share your experience (optional)'**
  String get profileShareExperienceOptional;

  /// No description provided for @profileWhatIsTheProblem.
  ///
  /// In en, this message translates to:
  /// **'What is the problem?'**
  String get profileWhatIsTheProblem;

  /// No description provided for @notificationsUnregisterDevice.
  ///
  /// In en, this message translates to:
  /// **'Unregister device'**
  String get notificationsUnregisterDevice;

  /// No description provided for @searchProfessionalsSkillsCompanies.
  ///
  /// In en, this message translates to:
  /// **'Professionals, skills, companies, opportunities'**
  String get searchProfessionalsSkillsCompanies;

  /// No description provided for @opportunitySpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get opportunitySpecialty;

  /// No description provided for @opportunityEmploymentType.
  ///
  /// In en, this message translates to:
  /// **'Employment type'**
  String get opportunityEmploymentType;

  /// No description provided for @opportunitySalaryPeriod.
  ///
  /// In en, this message translates to:
  /// **'Salary period'**
  String get opportunitySalaryPeriod;

  /// No description provided for @disputeWhatDoesFileShow.
  ///
  /// In en, this message translates to:
  /// **'What does this file show? (optional)'**
  String get disputeWhatDoesFileShow;

  /// No description provided for @workspaceRequestRevisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a revision'**
  String get workspaceRequestRevisionTitle;

  /// No description provided for @onboardingLinksCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/5'**
  String onboardingLinksCount(int count);

  /// No description provided for @profileFileSizeKb.
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String profileFileSizeKb(String size);

  /// No description provided for @adminMessagesAccessNotice.
  ///
  /// In en, this message translates to:
  /// **'Access to these messages is recorded in the moderation audit log with your admin id.'**
  String get adminMessagesAccessNotice;

  /// No description provided for @adminMarkAlertConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark alert {status}?'**
  String adminMarkAlertConfirm(String status);

  /// No description provided for @adminReviewedDismissedNote.
  ///
  /// In en, this message translates to:
  /// **'Your admin id is stored on the alert. Use reviewed when you acted on it and dismissed when it was a false positive.'**
  String get adminReviewedDismissedNote;

  /// No description provided for @adminResolveDisputeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Resolve dispute: {outcome}?'**
  String adminResolveDisputeConfirm(String outcome);

  /// No description provided for @jobsApplyConfirm.
  ///
  /// In en, this message translates to:
  /// **'You are about to apply for {title}.'**
  String jobsApplyConfirm(String title);

  /// No description provided for @jobsTellApproach.
  ///
  /// In en, this message translates to:
  /// **'Tell {owner} how you would approach {title}.'**
  String jobsTellApproach(String owner, String title);

  /// No description provided for @profileUseQuery.
  ///
  /// In en, this message translates to:
  /// **'Use \"{query}\"'**
  String profileUseQuery(String query);

  /// No description provided for @hiringTheOwner.
  ///
  /// In en, this message translates to:
  /// **'the owner'**
  String get hiringTheOwner;

  /// No description provided for @jobsJobLabel.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get jobsJobLabel;

  /// No description provided for @jobsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Title, skill, or company'**
  String get jobsSearchHint;

  /// No description provided for @jobsSaveJob.
  ///
  /// In en, this message translates to:
  /// **'Save job'**
  String get jobsSaveJob;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// No description provided for @feedAddImage.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get feedAddImage;

  /// No description provided for @consultResponseHint.
  ///
  /// In en, this message translates to:
  /// **'Type your response...'**
  String get consultResponseHint;

  /// No description provided for @consultCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get consultCategory;

  /// No description provided for @consultYourQuestion.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get consultYourQuestion;

  /// No description provided for @messagesSearchMessages.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get messagesSearchMessages;

  /// No description provided for @messagesWriteMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message...'**
  String get messagesWriteMessage;

  /// No description provided for @profileJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get profileJobTitle;

  /// No description provided for @pleaseEnterLabel.
  ///
  /// In en, this message translates to:
  /// **'Please enter {label}'**
  String pleaseEnterLabel(String label);

  /// No description provided for @writeReply.
  ///
  /// In en, this message translates to:
  /// **'Write a reply...'**
  String get writeReply;

  /// No description provided for @sendReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get sendReply;

  /// No description provided for @onboardingLegalCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Legal company name'**
  String get onboardingLegalCompanyName;

  /// No description provided for @onboardingCompanyRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Company registration number'**
  String get onboardingCompanyRegistrationNumber;

  /// No description provided for @onboardingOfficialBusinessEmail.
  ///
  /// In en, this message translates to:
  /// **'Official business email'**
  String get onboardingOfficialBusinessEmail;

  /// No description provided for @onboardingCompanyIndustry.
  ///
  /// In en, this message translates to:
  /// **'Company industry'**
  String get onboardingCompanyIndustry;

  /// No description provided for @onboardingAboutCompany.
  ///
  /// In en, this message translates to:
  /// **'About the company'**
  String get onboardingAboutCompany;

  /// No description provided for @onboardingCompanyWebsite.
  ///
  /// In en, this message translates to:
  /// **'Company website'**
  String get onboardingCompanyWebsite;

  /// No description provided for @onboardingBioAboutMe.
  ///
  /// In en, this message translates to:
  /// **'Bio / About me'**
  String get onboardingBioAboutMe;

  /// No description provided for @onboardingExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get onboardingExperience;

  /// No description provided for @opportunityProjectDescription.
  ///
  /// In en, this message translates to:
  /// **'Project description'**
  String get opportunityProjectDescription;

  /// No description provided for @opportunityJobDescription.
  ///
  /// In en, this message translates to:
  /// **'Job description'**
  String get opportunityJobDescription;

  /// No description provided for @opportunityRequiredSkills.
  ///
  /// In en, this message translates to:
  /// **'Required skills'**
  String get opportunityRequiredSkills;

  /// No description provided for @opportunitySkillsHint.
  ///
  /// In en, this message translates to:
  /// **'Figma, UI design'**
  String get opportunitySkillsHint;

  /// No description provided for @opportunityExpectedDeliverables.
  ///
  /// In en, this message translates to:
  /// **'Expected deliverables'**
  String get opportunityExpectedDeliverables;

  /// No description provided for @opportunityAdditionalRequirements.
  ///
  /// In en, this message translates to:
  /// **'Additional requirements'**
  String get opportunityAdditionalRequirements;

  /// No description provided for @opportunityExperienceLevel.
  ///
  /// In en, this message translates to:
  /// **'Experience level'**
  String get opportunityExperienceLevel;

  /// No description provided for @opportunityWorkLocation.
  ///
  /// In en, this message translates to:
  /// **'Work location'**
  String get opportunityWorkLocation;

  /// No description provided for @opportunityApplicationRequirements.
  ///
  /// In en, this message translates to:
  /// **'Application requirements'**
  String get opportunityApplicationRequirements;

  /// No description provided for @opportunityTotalProjectFeeRequired.
  ///
  /// In en, this message translates to:
  /// **'Total project fee (EGP) · Required'**
  String get opportunityTotalProjectFeeRequired;

  /// No description provided for @opportunitySalaryRequired.
  ///
  /// In en, this message translates to:
  /// **'Salary (EGP) · Required'**
  String get opportunitySalaryRequired;

  /// No description provided for @workspaceProjectOpensOnOffer.
  ///
  /// In en, this message translates to:
  /// **'A project opens here when an official offer is accepted.'**
  String get workspaceProjectOpensOnOffer;

  /// No description provided for @paymentsPromoteJobRequiresVerified.
  ///
  /// In en, this message translates to:
  /// **'A verified Hirer or active Business Suite Pro company account is required to promote a job.'**
  String get paymentsPromoteJobRequiresVerified;

  /// No description provided for @companyActiveBusinessSuitePro.
  ///
  /// In en, this message translates to:
  /// **'Active · Business Suite Pro'**
  String get companyActiveBusinessSuitePro;

  /// No description provided for @workspaceHirerNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Add a note for the hirer (optional)'**
  String get workspaceHirerNoteOptional;

  /// No description provided for @paymentsAgreedPriceEgp.
  ///
  /// In en, this message translates to:
  /// **'Agreed price (EGP)'**
  String get paymentsAgreedPriceEgp;

  /// No description provided for @onboardingAllowCamera.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access to take the verification photo.'**
  String get onboardingAllowCamera;

  /// No description provided for @jobsApplicationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application submitted.'**
  String get jobsApplicationSubmitted;

  /// No description provided for @jobsApplicationWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Application withdrawn.'**
  String get jobsApplicationWithdrawn;

  /// No description provided for @adminApprovePayoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Approve this payout?'**
  String get adminApprovePayoutConfirm;

  /// No description provided for @adminApproveVerificationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Approve verification?'**
  String get adminApproveVerificationConfirm;

  /// No description provided for @adminBanReportedAuthorConfirm.
  ///
  /// In en, this message translates to:
  /// **'Ban the reported author?'**
  String get adminBanReportedAuthorConfirm;

  /// No description provided for @adminBanUserConfirm.
  ///
  /// In en, this message translates to:
  /// **'Ban this user?'**
  String get adminBanUserConfirm;

  /// No description provided for @messagesNoPaymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Bank, card or payment details are not allowed in messages.'**
  String get messagesNoPaymentDetails;

  /// No description provided for @paymentsCheckoutNewTab.
  ///
  /// In en, this message translates to:
  /// **'Checkout opened in a new tab. Finish the payment with the provider.'**
  String get paymentsCheckoutNewTab;

  /// No description provided for @paymentsCheckoutBrowser.
  ///
  /// In en, this message translates to:
  /// **'Checkout opened in your browser.'**
  String get paymentsCheckoutBrowser;

  /// No description provided for @profileChooseFileUnder2Mb.
  ///
  /// In en, this message translates to:
  /// **'Choose a non-empty file under 2 MB.'**
  String get profileChooseFileUnder2Mb;

  /// No description provided for @paymentsChoosePublishedJob.
  ///
  /// In en, this message translates to:
  /// **'Choose a published job before purchasing promotion.'**
  String get paymentsChoosePublishedJob;

  /// No description provided for @authContinueToTerms.
  ///
  /// In en, this message translates to:
  /// **'Continue to terms & conditions'**
  String get authContinueToTerms;

  /// No description provided for @workspaceContractsPayments.
  ///
  /// In en, this message translates to:
  /// **'Contracts & payments'**
  String get workspaceContractsPayments;

  /// No description provided for @noticeCouldNotLoadApplications.
  ///
  /// In en, this message translates to:
  /// **'Could not load applications.'**
  String get noticeCouldNotLoadApplications;

  /// No description provided for @noticeCouldNotLoadBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Could not load blocked users.'**
  String get noticeCouldNotLoadBlockedUsers;

  /// No description provided for @noticeCouldNotLoadConsultations.
  ///
  /// In en, this message translates to:
  /// **'Could not load consultations.'**
  String get noticeCouldNotLoadConsultations;

  /// No description provided for @noticeCouldNotLoadConversations.
  ///
  /// In en, this message translates to:
  /// **'Could not load conversations.'**
  String get noticeCouldNotLoadConversations;

  /// No description provided for @noticeCouldNotLoadFreelancers.
  ///
  /// In en, this message translates to:
  /// **'Could not load freelancers.'**
  String get noticeCouldNotLoadFreelancers;

  /// No description provided for @noticeCouldNotLoadJobs.
  ///
  /// In en, this message translates to:
  /// **'Could not load jobs.'**
  String get noticeCouldNotLoadJobs;

  /// No description provided for @noticeCouldNotLoadMoreTransactions.
  ///
  /// In en, this message translates to:
  /// **'Could not load more transactions.'**
  String get noticeCouldNotLoadMoreTransactions;

  /// No description provided for @noticeCouldNotLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get noticeCouldNotLoadNotifications;

  /// No description provided for @noticeCouldNotLoadProjects.
  ///
  /// In en, this message translates to:
  /// **'Could not load projects.'**
  String get noticeCouldNotLoadProjects;

  /// No description provided for @noticeCouldNotLoadReceipts.
  ///
  /// In en, this message translates to:
  /// **'Could not load receipts.'**
  String get noticeCouldNotLoadReceipts;

  /// No description provided for @noticeCouldNotLoadSavedOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Could not load saved opportunities.'**
  String get noticeCouldNotLoadSavedOpportunities;

  /// No description provided for @noticeCouldNotLoadSavedPosts.
  ///
  /// In en, this message translates to:
  /// **'Could not load saved posts.'**
  String get noticeCouldNotLoadSavedPosts;

  /// No description provided for @noticeCouldNotLoadSavedTalent.
  ///
  /// In en, this message translates to:
  /// **'Could not load saved talent.'**
  String get noticeCouldNotLoadSavedTalent;

  /// No description provided for @noticeCouldNotLoadSearchResults.
  ///
  /// In en, this message translates to:
  /// **'Could not load search results.'**
  String get noticeCouldNotLoadSearchResults;

  /// No description provided for @noticeCouldNotLoadBusinessSuite.
  ///
  /// In en, this message translates to:
  /// **'Could not load the Business Suite. Check your connection.'**
  String get noticeCouldNotLoadBusinessSuite;

  /// No description provided for @noticeCouldNotLoadConsultationDashboard.
  ///
  /// In en, this message translates to:
  /// **'Could not load the consultation dashboard.'**
  String get noticeCouldNotLoadConsultationDashboard;

  /// No description provided for @noticeCouldNotLoadConversation.
  ///
  /// In en, this message translates to:
  /// **'Could not load this conversation.'**
  String get noticeCouldNotLoadConversation;

  /// No description provided for @noticeCouldNotLoadDispute.
  ///
  /// In en, this message translates to:
  /// **'Could not load this dispute. Check your connection.'**
  String get noticeCouldNotLoadDispute;

  /// No description provided for @noticeCouldNotLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not load this profile.'**
  String get noticeCouldNotLoadProfile;

  /// No description provided for @noticeCouldNotLoadProject.
  ///
  /// In en, this message translates to:
  /// **'Could not load this project. Check your connection.'**
  String get noticeCouldNotLoadProject;

  /// No description provided for @noticeCouldNotLoadYourApplications.
  ///
  /// In en, this message translates to:
  /// **'Could not load your applications.'**
  String get noticeCouldNotLoadYourApplications;

  /// No description provided for @noticeCouldNotLoadYourDevices.
  ///
  /// In en, this message translates to:
  /// **'Could not load your devices.'**
  String get noticeCouldNotLoadYourDevices;

  /// No description provided for @noticeCouldNotLoadYourJobs.
  ///
  /// In en, this message translates to:
  /// **'Could not load your jobs.'**
  String get noticeCouldNotLoadYourJobs;

  /// No description provided for @noticeCouldNotLoadYourOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Could not load your opportunities.'**
  String get noticeCouldNotLoadYourOpportunities;

  /// No description provided for @noticeCouldNotLoadYourPayments.
  ///
  /// In en, this message translates to:
  /// **'Could not load your payments. Check your connection.'**
  String get noticeCouldNotLoadYourPayments;

  /// No description provided for @noticeCouldNotLoadTeamContracts.
  ///
  /// In en, this message translates to:
  /// **'Could not load your team contracts. Check your connection.'**
  String get noticeCouldNotLoadTeamContracts;

  /// No description provided for @noticeCouldNotLoadWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Could not load your workspace. Check your connection.'**
  String get noticeCouldNotLoadWorkspace;

  /// No description provided for @noticeCouldNotOpenMediaPicker.
  ///
  /// In en, this message translates to:
  /// **'Could not open the media picker. Try again.'**
  String get noticeCouldNotOpenMediaPicker;

  /// No description provided for @noticeCouldNotRepost.
  ///
  /// In en, this message translates to:
  /// **'Could not repost.'**
  String get noticeCouldNotRepost;

  /// No description provided for @noticeCouldNotSaveFile.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file.'**
  String get noticeCouldNotSaveFile;

  /// No description provided for @noticeCouldNotSaveOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Could not save the opportunity. Try again.'**
  String get noticeCouldNotSaveOpportunity;

  /// No description provided for @noticeCouldNotSavePost.
  ///
  /// In en, this message translates to:
  /// **'Could not save the post.'**
  String get noticeCouldNotSavePost;

  /// No description provided for @noticeSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'Could not save to the server. Changes kept locally.'**
  String get noticeSavedLocally;

  /// No description provided for @noticeCouldNotSearchPeople.
  ///
  /// In en, this message translates to:
  /// **'Could not search people.'**
  String get noticeCouldNotSearchPeople;

  /// No description provided for @noticeCouldNotSubmitVerification.
  ///
  /// In en, this message translates to:
  /// **'Could not submit verification.'**
  String get noticeCouldNotSubmitVerification;

  /// No description provided for @noticeCouldNotUpdateLike.
  ///
  /// In en, this message translates to:
  /// **'Could not update the like.'**
  String get noticeCouldNotUpdateLike;

  /// No description provided for @messagesCreateConversationFrom.
  ///
  /// In en, this message translates to:
  /// **'Create one from a talent profile, a message, or the hiring page.'**
  String get messagesCreateConversationFrom;

  /// No description provided for @workspaceDeliverableApproved.
  ///
  /// In en, this message translates to:
  /// **'Deliverable approved.'**
  String get workspaceDeliverableApproved;

  /// No description provided for @workspaceDeliverableSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Deliverable submitted for review.'**
  String get workspaceDeliverableSubmitted;

  /// No description provided for @hireDiscoverCreatives.
  ///
  /// In en, this message translates to:
  /// **'Discover creatives you might want to work with.'**
  String get hireDiscoverCreatives;

  /// No description provided for @workspaceDisputeOpenedFrozen.
  ///
  /// In en, this message translates to:
  /// **'Dispute opened. Workspace actions are frozen.'**
  String get workspaceDisputeOpenedFrozen;

  /// No description provided for @paymentsEnterPositiveAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive amount.'**
  String get paymentsEnterPositiveAmount;

  /// No description provided for @profileEnterProjectTitleAttachment.
  ///
  /// In en, this message translates to:
  /// **'Enter a project title and select an attachment.'**
  String get profileEnterProjectTitleAttachment;

  /// No description provided for @paymentsEnterValidPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price.'**
  String get paymentsEnterValidPrice;

  /// No description provided for @adminEnterUserId.
  ///
  /// In en, this message translates to:
  /// **'Enter the user id.'**
  String get adminEnterUserId;

  /// No description provided for @workspaceEscrowEmpty.
  ///
  /// In en, this message translates to:
  /// **'Escrow funding and receipts appear once you have an active project.'**
  String get workspaceEscrowEmpty;

  /// No description provided for @workspaceEvidenceAdded.
  ///
  /// In en, this message translates to:
  /// **'Evidence added.'**
  String get workspaceEvidenceAdded;

  /// No description provided for @companyExpirationRenewal.
  ///
  /// In en, this message translates to:
  /// **'Expiration / renewal: —'**
  String get companyExpirationRenewal;

  /// No description provided for @hireExploreSpecialists.
  ///
  /// In en, this message translates to:
  /// **'Explore creative specialists and find the perfect match.'**
  String get hireExploreSpecialists;

  /// No description provided for @workspaceExtensionRequested.
  ///
  /// In en, this message translates to:
  /// **'Extension requested.'**
  String get workspaceExtensionRequested;

  /// No description provided for @messagesNoExternalContacts.
  ///
  /// In en, this message translates to:
  /// **'External contact details are not allowed in messages.'**
  String get messagesNoExternalContacts;

  /// No description provided for @paymentsFreelancerNet.
  ///
  /// In en, this message translates to:
  /// **'Freelancer net earnings (94%)'**
  String get paymentsFreelancerNet;

  /// No description provided for @consultGetGuidance.
  ///
  /// In en, this message translates to:
  /// **'Get guidance from the Workfolio team.'**
  String get consultGetGuidance;

  /// No description provided for @profileImageUploadNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Image upload is not connected yet.'**
  String get profileImageUploadNotConnected;

  /// No description provided for @feedInterestedCheck.
  ///
  /// In en, this message translates to:
  /// **'Interested ✓'**
  String get feedInterestedCheck;

  /// No description provided for @messagesKeepChatsPrivate.
  ///
  /// In en, this message translates to:
  /// **'Keep chats private: do not share contact, phone or bank details.'**
  String get messagesKeepChatsPrivate;

  /// No description provided for @companyLegalVerificationBeforePayment.
  ///
  /// In en, this message translates to:
  /// **'Legal company verification must be approved before payment.'**
  String get companyLegalVerificationBeforePayment;

  /// No description provided for @commonLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get commonLinkCopied;

  /// No description provided for @companyLockedLegalApproval.
  ///
  /// In en, this message translates to:
  /// **'Locked · legal approval required'**
  String get companyLockedLegalApproval;

  /// No description provided for @onboardingMajorFieldOfStudy.
  ///
  /// In en, this message translates to:
  /// **'Major / field of study'**
  String get onboardingMajorFieldOfStudy;

  /// No description provided for @companyRecruitmentDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage recruitment, discover candidates and assemble project teams.'**
  String get companyRecruitmentDescription;

  /// No description provided for @adminMarkPayoutPaidConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark payout as paid?'**
  String get adminMarkPayoutPaidConfirm;

  /// No description provided for @messagesUnavailableConversation.
  ///
  /// In en, this message translates to:
  /// **'Messaging is unavailable for this conversation.'**
  String get messagesUnavailableConversation;

  /// No description provided for @paymentsNoCheckoutLink.
  ///
  /// In en, this message translates to:
  /// **'No checkout link returned.'**
  String get paymentsNoCheckoutLink;

  /// No description provided for @consultNoConsultationsFilter.
  ///
  /// In en, this message translates to:
  /// **'No consultations in this filter.'**
  String get consultNoConsultationsFilter;

  /// No description provided for @adminNoDisputesFilter.
  ///
  /// In en, this message translates to:
  /// **'No disputes in this filter.'**
  String get adminNoDisputesFilter;

  /// No description provided for @adminNoFeedbackFilter.
  ///
  /// In en, this message translates to:
  /// **'No feedback in this filter.'**
  String get adminNoFeedbackFilter;

  /// No description provided for @profileNoFilesUploaded.
  ///
  /// In en, this message translates to:
  /// **'No files uploaded yet.'**
  String get profileNoFilesUploaded;

  /// No description provided for @jobsNoJobsFound.
  ///
  /// In en, this message translates to:
  /// **'No jobs found.'**
  String get jobsNoJobsFound;

  /// No description provided for @adminNoPayoutRequestsFilter.
  ///
  /// In en, this message translates to:
  /// **'No payout requests in this filter.'**
  String get adminNoPayoutRequestsFilter;

  /// No description provided for @profileNoPhotosUploaded.
  ///
  /// In en, this message translates to:
  /// **'No photos uploaded yet.'**
  String get profileNoPhotosUploaded;

  /// No description provided for @adminNoReportsFilter.
  ///
  /// In en, this message translates to:
  /// **'No reports in this filter.'**
  String get adminNoReportsFilter;

  /// No description provided for @adminNoSafetyAlertsFilter.
  ///
  /// In en, this message translates to:
  /// **'No safety alerts in this filter.'**
  String get adminNoSafetyAlertsFilter;

  /// No description provided for @adminNoVerificationRequestsFilter.
  ///
  /// In en, this message translates to:
  /// **'No verification requests in this filter.'**
  String get adminNoVerificationRequestsFilter;

  /// No description provided for @workspaceOfferAccepted.
  ///
  /// In en, this message translates to:
  /// **'Offer accepted. The project workspace is open.'**
  String get workspaceOfferAccepted;

  /// No description provided for @workspaceOfferDeclined.
  ///
  /// In en, this message translates to:
  /// **'Offer declined.'**
  String get workspaceOfferDeclined;

  /// No description provided for @workspaceOfferSent.
  ///
  /// In en, this message translates to:
  /// **'Offer sent.'**
  String get workspaceOfferSent;

  /// No description provided for @workspaceOfferWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Offer withdrawn.'**
  String get workspaceOfferWithdrawn;

  /// No description provided for @companyOnlyCompanyAccountsSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Only company accounts can subscribe to Business Suite Pro.'**
  String get companyOnlyCompanyAccountsSubscribe;

  /// No description provided for @workspaceOpenDisputeHint.
  ///
  /// In en, this message translates to:
  /// **'Open a dispute from an active project when a delivery or payment is contested.'**
  String get workspaceOpenDisputeHint;

  /// No description provided for @workspaceOpenEscrowHint.
  ///
  /// In en, this message translates to:
  /// **'Open escrow from a project workspace Payments tab.'**
  String get workspaceOpenEscrowHint;

  /// No description provided for @messagesOpenToStart.
  ///
  /// In en, this message translates to:
  /// **'Open Messages to start a chat.'**
  String get messagesOpenToStart;

  /// No description provided for @paymentsPayoutMethodAdded.
  ///
  /// In en, this message translates to:
  /// **'Payout method added.'**
  String get paymentsPayoutMethodAdded;

  /// No description provided for @paymentsPayoutMethodRemoved.
  ///
  /// In en, this message translates to:
  /// **'Payout method removed.'**
  String get paymentsPayoutMethodRemoved;

  /// No description provided for @paymentsPayoutRequested.
  ///
  /// In en, this message translates to:
  /// **'Payout requested.'**
  String get paymentsPayoutRequested;

  /// No description provided for @profilePhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Photo exceeds the 2 MB local storage limit.'**
  String get profilePhotoTooLarge;

  /// No description provided for @profilePhotoPreviewOnly.
  ///
  /// In en, this message translates to:
  /// **'Photo preview saved for this session. Secure upload is not connected.'**
  String get profilePhotoPreviewOnly;

  /// No description provided for @profilePortfolioAdded.
  ///
  /// In en, this message translates to:
  /// **'Portfolio work added.'**
  String get profilePortfolioAdded;

  /// No description provided for @hirePostProjectDescription.
  ///
  /// In en, this message translates to:
  /// **'Post your project, explore creative specialists and find the perfect match.'**
  String get hirePostProjectDescription;

  /// No description provided for @profileAndPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Profile & portfolio'**
  String get profileAndPortfolio;

  /// No description provided for @profileDetailsCopied.
  ///
  /// In en, this message translates to:
  /// **'Profile details copied to clipboard.'**
  String get profileDetailsCopied;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileUpdated;

  /// No description provided for @jobsProposalSent.
  ///
  /// In en, this message translates to:
  /// **'Proposal sent.'**
  String get jobsProposalSent;

  /// No description provided for @jobsProposalsAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Proposals you send to project listings appear here with their status.'**
  String get jobsProposalsAppearHere;

  /// No description provided for @workspacePublishing.
  ///
  /// In en, this message translates to:
  /// **'Publishing…'**
  String get workspacePublishing;

  /// No description provided for @consultReadAndRespond.
  ///
  /// In en, this message translates to:
  /// **'Read the question and submit a response below.'**
  String get consultReadAndRespond;

  /// No description provided for @adminRejectPayoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reject this payout?'**
  String get adminRejectPayoutConfirm;

  /// No description provided for @adminRejectVerificationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reject verification?'**
  String get adminRejectVerificationConfirm;

  /// No description provided for @adminResolveReportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Resolve this report?'**
  String get adminResolveReportConfirm;

  /// No description provided for @consultReviewQuestions.
  ///
  /// In en, this message translates to:
  /// **'Review questions and send a response.'**
  String get consultReviewQuestions;

  /// No description provided for @workspaceRevisionRequested.
  ///
  /// In en, this message translates to:
  /// **'Revision requested.'**
  String get workspaceRevisionRequested;

  /// No description provided for @messagesSafetyAlertRecorded.
  ///
  /// In en, this message translates to:
  /// **'Safety alert recorded in this conversation.'**
  String get messagesSafetyAlertRecorded;

  /// No description provided for @commonSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get commonSaving;

  /// No description provided for @workspaceSelectDeadlineContinue.
  ///
  /// In en, this message translates to:
  /// **'Select a deadline before continuing.'**
  String get workspaceSelectDeadlineContinue;

  /// No description provided for @workspaceSelectDeadlinePublish.
  ///
  /// In en, this message translates to:
  /// **'Select a deadline before publishing.'**
  String get workspaceSelectDeadlinePublish;

  /// No description provided for @feedShareUpdatePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Share an update or a project...'**
  String get feedShareUpdatePlaceholder;

  /// No description provided for @adminTakeDownContentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Take down the reported content?'**
  String get adminTakeDownContentConfirm;

  /// No description provided for @onboardingTaxRegistrationDocs.
  ///
  /// In en, this message translates to:
  /// **'Tax registration / supporting legal documentation'**
  String get onboardingTaxRegistrationDocs;

  /// No description provided for @workspaceTeamContractAccepted.
  ///
  /// In en, this message translates to:
  /// **'Team contract accepted.'**
  String get workspaceTeamContractAccepted;

  /// No description provided for @workspaceTeamContractCancelled.
  ///
  /// In en, this message translates to:
  /// **'Team contract cancelled.'**
  String get workspaceTeamContractCancelled;

  /// No description provided for @workspaceTeamContractCreated.
  ///
  /// In en, this message translates to:
  /// **'Team contract created.'**
  String get workspaceTeamContractCreated;

  /// No description provided for @workspaceTeamContractDeclined.
  ///
  /// In en, this message translates to:
  /// **'Team contract declined.'**
  String get workspaceTeamContractDeclined;

  /// No description provided for @workspaceTeamContractSent.
  ///
  /// In en, this message translates to:
  /// **'Team contract sent.'**
  String get workspaceTeamContractSent;

  /// No description provided for @workspaceTeamRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Team request sent.'**
  String get workspaceTeamRequestSent;

  /// No description provided for @paymentsAmountExceedsBalance.
  ///
  /// In en, this message translates to:
  /// **'The amount exceeds your available balance.'**
  String get paymentsAmountExceedsBalance;

  /// No description provided for @adminBanLifted.
  ///
  /// In en, this message translates to:
  /// **'The ban is lifted and the user can sign in again.'**
  String get adminBanLifted;

  /// No description provided for @adminReasonStoredOnAccount.
  ///
  /// In en, this message translates to:
  /// **'The reason is stored on the account.'**
  String get adminReasonStoredOnAccount;

  /// No description provided for @adminReportedContentRemoved.
  ///
  /// In en, this message translates to:
  /// **'The reported content is soft-deleted and disappears from the app.'**
  String get adminReportedContentRemoved;

  /// No description provided for @consultTeamNotAnswered.
  ///
  /// In en, this message translates to:
  /// **'The team has not answered yet.'**
  String get consultTeamNotAnswered;

  /// No description provided for @messagesConversationBlocked.
  ///
  /// In en, this message translates to:
  /// **'This conversation is unavailable because one of you blocked the other.'**
  String get messagesConversationBlocked;

  /// No description provided for @messagesConversationReported.
  ///
  /// In en, this message translates to:
  /// **'This conversation was reported.'**
  String get messagesConversationReported;

  /// No description provided for @adminDecisionRecorded.
  ///
  /// In en, this message translates to:
  /// **'This decision is recorded against your admin account.'**
  String get adminDecisionRecorded;

  /// No description provided for @paymentsCannotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'This device cannot open links automatically. Copy the checkout link below.'**
  String get paymentsCannotOpenLink;

  /// No description provided for @messagesRejectedBySafety.
  ///
  /// In en, this message translates to:
  /// **'This message was rejected by Workfolio safety checks.'**
  String get messagesRejectedBySafety;

  /// No description provided for @adminPayoutIrreversible.
  ///
  /// In en, this message translates to:
  /// **'This records the payment in the ledger and notifies the freelancer. It cannot be undone.'**
  String get adminPayoutIrreversible;

  /// No description provided for @adminUnbanUserConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unban this user?'**
  String get adminUnbanUserConfirm;

  /// No description provided for @adminUserNotBanned.
  ///
  /// In en, this message translates to:
  /// **'User is not banned.'**
  String get adminUserNotBanned;

  /// No description provided for @profileVerificationSubmittedPending.
  ///
  /// In en, this message translates to:
  /// **'Verification submitted. Your status is Pending.'**
  String get profileVerificationSubmittedPending;

  /// No description provided for @paymentsCommission.
  ///
  /// In en, this message translates to:
  /// **'Workfolio commission (6%)'**
  String get paymentsCommission;

  /// No description provided for @adminNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view admin screens or data.'**
  String get adminNoPermission;

  /// No description provided for @settingsNoBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'You have not blocked anyone.'**
  String get settingsNoBlockedUsers;

  /// No description provided for @workspaceNoPublishedJobs.
  ///
  /// In en, this message translates to:
  /// **'You have not published any jobs yet.'**
  String get workspaceNoPublishedJobs;

  /// No description provided for @workspaceNoPublishedProjects.
  ///
  /// In en, this message translates to:
  /// **'You have not published any projects yet.'**
  String get workspaceNoPublishedProjects;

  /// No description provided for @companySubscriptionAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'Your Business Suite Pro subscription is already active.'**
  String get companySubscriptionAlreadyActive;

  /// No description provided for @feedPostPublished.
  ///
  /// In en, this message translates to:
  /// **'Your post was published!'**
  String get feedPostPublished;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again.'**
  String get authSessionExpired;

  /// No description provided for @workspaceWeeklyOfferLimit.
  ///
  /// In en, this message translates to:
  /// **'Your weekly offer limit has been reached.'**
  String get workspaceWeeklyOfferLimit;

  /// No description provided for @adminAccessRestrictedFull.
  ///
  /// In en, this message translates to:
  /// **'This area is restricted to platform administrators. You do not have permission to view admin screens or data.'**
  String get adminAccessRestrictedFull;

  /// No description provided for @adminAccessRequired403.
  ///
  /// In en, this message translates to:
  /// **'Admin access required (403): {message}'**
  String adminAccessRequired403(String message);

  /// No description provided for @adminSuspendUserDays.
  ///
  /// In en, this message translates to:
  /// **'Suspend this user for {days} days?'**
  String adminSuspendUserDays(int days);

  /// No description provided for @adminBanMessagePermanent.
  ///
  /// In en, this message translates to:
  /// **'The user is signed out of app access until an admin unbans them. The reason is stored on the account.'**
  String get adminBanMessagePermanent;

  /// No description provided for @adminBanMessageDays.
  ///
  /// In en, this message translates to:
  /// **'The user is signed out of app access until the suspension expires. The reason is stored on the account.'**
  String get adminBanMessageDays;

  /// No description provided for @adminBanLabel.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get adminBanLabel;

  /// No description provided for @adminSuspendLabel.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get adminSuspendLabel;

  /// No description provided for @deadlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Deadline: {date}'**
  String deadlineLabel(String date);

  /// No description provided for @availableAmount.
  ///
  /// In en, this message translates to:
  /// **'Available: {amount}'**
  String availableAmount(String amount);

  /// No description provided for @totalProjectFee.
  ///
  /// In en, this message translates to:
  /// **'Total project fee: {amount}'**
  String totalProjectFee(String amount);

  /// No description provided for @commissionAmount.
  ///
  /// In en, this message translates to:
  /// **'Workfolio commission (6%): {amount}'**
  String commissionAmount(String amount);

  /// No description provided for @freelancerNetEarnings.
  ///
  /// In en, this message translates to:
  /// **'Freelancer net earnings (94%): {amount}'**
  String freelancerNetEarnings(String amount);

  /// No description provided for @netFreelancerEarnings.
  ///
  /// In en, this message translates to:
  /// **'Net freelancer earnings (94%): {amount}'**
  String netFreelancerEarnings(String amount);

  /// No description provided for @perYear.
  ///
  /// In en, this message translates to:
  /// **'{amount} / year'**
  String perYear(String amount);

  /// No description provided for @foundCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing found} one{{count} found} other{{count} found}}'**
  String foundCount(int count);

  /// No description provided for @briefsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} brief} other{{count} briefs}}'**
  String briefsCount(int count);

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} selected} other{{count} selected}}'**
  String selectedCount(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String daysAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String hoursAgo(int count);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String minutesAgo(int count);

  /// No description provided for @showingFreelancersIn.
  ///
  /// In en, this message translates to:
  /// **'Showing freelancers in {specialty}.'**
  String showingFreelancersIn(String specialty);

  /// No description provided for @noRecommendedFreelancersIn.
  ///
  /// In en, this message translates to:
  /// **'There are no recommended freelancers in {specialty} right now.'**
  String noRecommendedFreelancersIn(String specialty);

  /// No description provided for @websiteNumber.
  ///
  /// In en, this message translates to:
  /// **'Website {number}'**
  String websiteNumber(int number);

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get timeJustNow;

  /// No description provided for @enumUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get enumUnknown;

  /// No description provided for @enumUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get enumUnverified;

  /// No description provided for @enumPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get enumPending;

  /// No description provided for @enumVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get enumVerified;

  /// No description provided for @enumRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get enumRejected;

  /// No description provided for @enumUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get enumUser;

  /// No description provided for @enumOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get enumOrganization;

  /// No description provided for @enumApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get enumApproved;

  /// No description provided for @enumText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get enumText;

  /// No description provided for @enumProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get enumProject;

  /// No description provided for @enumRepost.
  ///
  /// In en, this message translates to:
  /// **'Repost'**
  String get enumRepost;

  /// No description provided for @enumLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get enumLike;

  /// No description provided for @enumLove.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get enumLove;

  /// No description provided for @enumAppreciate.
  ///
  /// In en, this message translates to:
  /// **'Appreciate'**
  String get enumAppreciate;

  /// No description provided for @enumLaugh.
  ///
  /// In en, this message translates to:
  /// **'Laugh'**
  String get enumLaugh;

  /// No description provided for @enumPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get enumPost;

  /// No description provided for @enumComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get enumComment;

  /// No description provided for @enumConversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get enumConversation;

  /// No description provided for @enumOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get enumOpen;

  /// No description provided for @enumReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get enumReviewed;

  /// No description provided for @enumDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get enumDismissed;

  /// No description provided for @enumExternalContact.
  ///
  /// In en, this message translates to:
  /// **'External contact'**
  String get enumExternalContact;

  /// No description provided for @enumPaymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment details'**
  String get enumPaymentDetails;

  /// No description provided for @enumUserReport.
  ///
  /// In en, this message translates to:
  /// **'User report'**
  String get enumUserReport;

  /// No description provided for @enumOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get enumOffer;

  /// No description provided for @enumSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get enumSystem;

  /// No description provided for @enumFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get enumFollow;

  /// No description provided for @enumCommentReply.
  ///
  /// In en, this message translates to:
  /// **'Comment reply'**
  String get enumCommentReply;

  /// No description provided for @enumCommentReaction.
  ///
  /// In en, this message translates to:
  /// **'Comment reaction'**
  String get enumCommentReaction;

  /// No description provided for @enumJobApplication.
  ///
  /// In en, this message translates to:
  /// **'Job application'**
  String get enumJobApplication;

  /// No description provided for @enumProjectApplication.
  ///
  /// In en, this message translates to:
  /// **'Project application'**
  String get enumProjectApplication;

  /// No description provided for @enumApplicationUpdate.
  ///
  /// In en, this message translates to:
  /// **'Application update'**
  String get enumApplicationUpdate;

  /// No description provided for @enumProjectInterest.
  ///
  /// In en, this message translates to:
  /// **'Project interest'**
  String get enumProjectInterest;

  /// No description provided for @enumMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get enumMessage;

  /// No description provided for @enumVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get enumVerification;

  /// No description provided for @enumConsultation.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get enumConsultation;

  /// No description provided for @enumIos.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get enumIos;

  /// No description provided for @enumAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get enumAndroid;

  /// No description provided for @enumWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get enumWeb;

  /// No description provided for @enumRemote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get enumRemote;

  /// No description provided for @enumOnsite.
  ///
  /// In en, this message translates to:
  /// **'Onsite'**
  String get enumOnsite;

  /// No description provided for @enumHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get enumHybrid;

  /// No description provided for @enumFullTime.
  ///
  /// In en, this message translates to:
  /// **'Full time'**
  String get enumFullTime;

  /// No description provided for @enumPartTime.
  ///
  /// In en, this message translates to:
  /// **'Part time'**
  String get enumPartTime;

  /// No description provided for @enumFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get enumFreelance;

  /// No description provided for @enumContract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get enumContract;

  /// No description provided for @enumClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get enumClosed;

  /// No description provided for @enumSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get enumSubmitted;

  /// No description provided for @enumReviewing.
  ///
  /// In en, this message translates to:
  /// **'Reviewing'**
  String get enumReviewing;

  /// No description provided for @enumAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get enumAccepted;

  /// No description provided for @enumWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get enumWithdrawn;

  /// No description provided for @enumInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get enumInProgress;

  /// No description provided for @enumApplications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get enumApplications;

  /// No description provided for @enumShortlisted.
  ///
  /// In en, this message translates to:
  /// **'Shortlisted'**
  String get enumShortlisted;

  /// No description provided for @enumInterviews.
  ///
  /// In en, this message translates to:
  /// **'Interviews'**
  String get enumInterviews;

  /// No description provided for @enumOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get enumOffers;

  /// No description provided for @enumHired.
  ///
  /// In en, this message translates to:
  /// **'Hired'**
  String get enumHired;

  /// No description provided for @enumMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get enumMatched;

  /// No description provided for @enumContracted.
  ///
  /// In en, this message translates to:
  /// **'Contracted'**
  String get enumContracted;

  /// No description provided for @enumDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get enumDraft;

  /// No description provided for @enumSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get enumSent;

  /// No description provided for @enumDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get enumDeclined;

  /// No description provided for @enumCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get enumCancelled;

  /// No description provided for @enumInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get enumInvited;

  /// No description provided for @enumUnfunded.
  ///
  /// In en, this message translates to:
  /// **'Unfunded'**
  String get enumUnfunded;

  /// No description provided for @enumHeld.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get enumHeld;

  /// No description provided for @enumReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get enumReleased;

  /// No description provided for @enumRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get enumRefunded;

  /// No description provided for @enumPartiallyRefunded.
  ///
  /// In en, this message translates to:
  /// **'Partially refunded'**
  String get enumPartiallyRefunded;

  /// No description provided for @enumActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get enumActive;

  /// No description provided for @enumRevisionRequested.
  ///
  /// In en, this message translates to:
  /// **'Revision requested'**
  String get enumRevisionRequested;

  /// No description provided for @enumCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get enumCompleted;

  /// No description provided for @enumDisputed.
  ///
  /// In en, this message translates to:
  /// **'Disputed'**
  String get enumDisputed;

  /// No description provided for @enumResolvedRelease.
  ///
  /// In en, this message translates to:
  /// **'Resolved: release'**
  String get enumResolvedRelease;

  /// No description provided for @enumResolvedRefund.
  ///
  /// In en, this message translates to:
  /// **'Resolved: refund'**
  String get enumResolvedRefund;

  /// No description provided for @enumResolvedPartial.
  ///
  /// In en, this message translates to:
  /// **'Resolved: partial'**
  String get enumResolvedPartial;

  /// No description provided for @enumProjectEscrow.
  ///
  /// In en, this message translates to:
  /// **'Project escrow'**
  String get enumProjectEscrow;

  /// No description provided for @enumCompanySubscription.
  ///
  /// In en, this message translates to:
  /// **'Company subscription'**
  String get enumCompanySubscription;

  /// No description provided for @enumSponsoredJob.
  ///
  /// In en, this message translates to:
  /// **'Sponsored job'**
  String get enumSponsoredJob;

  /// No description provided for @enumRequiresAction.
  ///
  /// In en, this message translates to:
  /// **'Requires action'**
  String get enumRequiresAction;

  /// No description provided for @enumSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Succeeded'**
  String get enumSucceeded;

  /// No description provided for @enumFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get enumFailed;

  /// No description provided for @enumExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get enumExpired;

  /// No description provided for @enumReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get enumReceived;

  /// No description provided for @enumProcessed.
  ///
  /// In en, this message translates to:
  /// **'Processed'**
  String get enumProcessed;

  /// No description provided for @enumEscrowIn.
  ///
  /// In en, this message translates to:
  /// **'Escrow deposit'**
  String get enumEscrowIn;

  /// No description provided for @enumCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get enumCommission;

  /// No description provided for @enumFreelancerCredit.
  ///
  /// In en, this message translates to:
  /// **'Freelancer credit'**
  String get enumFreelancerCredit;

  /// No description provided for @enumClientRefund.
  ///
  /// In en, this message translates to:
  /// **'Client refund'**
  String get enumClientRefund;

  /// No description provided for @enumPayoutPaid.
  ///
  /// In en, this message translates to:
  /// **'Payout paid'**
  String get enumPayoutPaid;

  /// No description provided for @enumSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get enumSubscription;

  /// No description provided for @enumSponsoredAd.
  ///
  /// In en, this message translates to:
  /// **'Sponsored ad'**
  String get enumSponsoredAd;

  /// No description provided for @enumBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get enumBank;

  /// No description provided for @enumWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get enumWallet;

  /// No description provided for @enumPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get enumPaid;

  /// No description provided for @enumPendingPayment.
  ///
  /// In en, this message translates to:
  /// **'Pending payment'**
  String get enumPendingPayment;

  /// No description provided for @enumCareerGuidance.
  ///
  /// In en, this message translates to:
  /// **'Career guidance'**
  String get enumCareerGuidance;

  /// No description provided for @enumContractsPayments.
  ///
  /// In en, this message translates to:
  /// **'Contracts and payments'**
  String get enumContractsPayments;

  /// No description provided for @enumProfilePortfolio.
  ///
  /// In en, this message translates to:
  /// **'Profile and portfolio'**
  String get enumProfilePortfolio;

  /// No description provided for @enumPlatformSupport.
  ///
  /// In en, this message translates to:
  /// **'Platform support'**
  String get enumPlatformSupport;

  /// No description provided for @enumOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get enumOther;

  /// No description provided for @enumAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get enumAnswered;

  /// No description provided for @enumSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get enumSuggestion;

  /// No description provided for @enumBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get enumBug;

  /// No description provided for @enumTriaged.
  ///
  /// In en, this message translates to:
  /// **'Triaged'**
  String get enumTriaged;

  /// No description provided for @enumResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get enumResolved;

  /// No description provided for @enumIndividualTerms.
  ///
  /// In en, this message translates to:
  /// **'Individual terms'**
  String get enumIndividualTerms;

  /// No description provided for @enumPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get enumPrivacyPolicy;

  /// No description provided for @enumCompanyTerms.
  ///
  /// In en, this message translates to:
  /// **'Company terms'**
  String get enumCompanyTerms;

  /// No description provided for @enumOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get enumOwner;

  /// No description provided for @enumAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get enumAdmin;

  /// No description provided for @enumMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get enumMember;

  /// No description provided for @enumClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get enumClient;

  /// No description provided for @enumFreelancer.
  ///
  /// In en, this message translates to:
  /// **'Freelancer'**
  String get enumFreelancer;

  /// No description provided for @enumParticipant.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get enumParticipant;

  /// No description provided for @enumArbiter.
  ///
  /// In en, this message translates to:
  /// **'Arbiter'**
  String get enumArbiter;

  /// No description provided for @enumViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get enumViewer;

  /// No description provided for @enumBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get enumBlocked;

  /// No description provided for @enumMuted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get enumMuted;

  /// No description provided for @enumBanned.
  ///
  /// In en, this message translates to:
  /// **'Banned'**
  String get enumBanned;

  /// No description provided for @enumSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get enumSuspended;

  /// No description provided for @enumPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get enumPaused;

  /// No description provided for @enumTrialing.
  ///
  /// In en, this message translates to:
  /// **'Trialing'**
  String get enumTrialing;

  /// No description provided for @enumPastDue.
  ///
  /// In en, this message translates to:
  /// **'Past due'**
  String get enumPastDue;

  /// No description provided for @enumOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get enumOverdue;

  /// No description provided for @enumQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get enumQueued;

  /// No description provided for @enumEscalated.
  ///
  /// In en, this message translates to:
  /// **'Escalated'**
  String get enumEscalated;

  /// No description provided for @enumExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring'**
  String get enumExpiring;

  /// No description provided for @enumUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get enumUnpaid;

  /// No description provided for @enumProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get enumProcessing;

  /// No description provided for @enumCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get enumCanceled;

  /// No description provided for @enumWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get enumWarning;

  /// No description provided for @enumError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get enumError;

  /// No description provided for @enumInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get enumInfo;

  /// No description provided for @enumLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get enumLow;

  /// No description provided for @enumMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get enumMedium;

  /// No description provided for @enumHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get enumHigh;

  /// No description provided for @enumCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get enumCritical;

  /// No description provided for @enumRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get enumRead;

  /// No description provided for @enumUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get enumUnread;

  /// No description provided for @workspaceParties.
  ///
  /// In en, this message translates to:
  /// **'{client} (client) · {freelancer} (freelancer)'**
  String workspaceParties(String client, String freelancer);

  /// No description provided for @workspaceContractSummary.
  ///
  /// In en, this message translates to:
  /// **'Contract {contract} · Commission {commission} · Net {net}'**
  String workspaceContractSummary(
    String contract,
    String commission,
    String net,
  );

  /// No description provided for @workspacePaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment: {status}'**
  String workspacePaymentStatus(String status);

  /// No description provided for @workspaceYourRole.
  ///
  /// In en, this message translates to:
  /// **'You are the {role}'**
  String workspaceYourRole(String role);

  /// No description provided for @workspaceSubmittedOn.
  ///
  /// In en, this message translates to:
  /// **'Submitted {date}'**
  String workspaceSubmittedOn(String date);

  /// No description provided for @workspaceReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Review note: {note}'**
  String workspaceReviewNote(String note);

  /// No description provided for @workspaceProposedDeadline.
  ///
  /// In en, this message translates to:
  /// **'Proposed {date}'**
  String workspaceProposedDeadline(String date);

  /// No description provided for @workspacePaymentAmountStatus.
  ///
  /// In en, this message translates to:
  /// **'{amount} · Payment {status}'**
  String workspacePaymentAmountStatus(String amount, String status);

  /// No description provided for @workspaceOfferParties.
  ///
  /// In en, this message translates to:
  /// **'{sender} → {recipient}'**
  String workspaceOfferParties(String sender, String recipient);

  /// No description provided for @workspaceOfferAmountSummary.
  ///
  /// In en, this message translates to:
  /// **'{amount} · Commission {commission} · Net {net}'**
  String workspaceOfferAmountSummary(
    String amount,
    String commission,
    String net,
  );

  /// No description provided for @workspacePaymentsMeta.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {client} · {freelancer}'**
  String workspacePaymentsMeta(String amount, String client, String freelancer);

  /// No description provided for @workspaceClientFreelancer.
  ///
  /// In en, this message translates to:
  /// **'{client} · {freelancer}'**
  String workspaceClientFreelancer(String client, String freelancer);

  /// No description provided for @workspaceOfferDialogCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Official offer · {name}'**
  String workspaceOfferDialogCreateTitle(String name);

  /// No description provided for @workspaceOfferDialogEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit offer · {name}'**
  String workspaceOfferDialogEditTitle(String name);

  /// No description provided for @workspaceProjectProposal.
  ///
  /// In en, this message translates to:
  /// **'Project proposal'**
  String get workspaceProjectProposal;

  /// No description provided for @workspaceDisputeTitle.
  ///
  /// In en, this message translates to:
  /// **'Workspace dispute'**
  String get workspaceDisputeTitle;

  /// No description provided for @disputeViewerRole.
  ///
  /// In en, this message translates to:
  /// **'Viewer role: {role}'**
  String disputeViewerRole(String role);

  /// No description provided for @disputeWorkspaceMeta.
  ///
  /// In en, this message translates to:
  /// **'Workspace: {title} · {amount}'**
  String disputeWorkspaceMeta(String title, String amount);

  /// No description provided for @disputeEvidenceFile.
  ///
  /// In en, this message translates to:
  /// **'File: {name}'**
  String disputeEvidenceFile(String name);

  /// No description provided for @commonSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get commonSender;

  /// No description provided for @commonRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get commonRecipient;

  /// No description provided for @commonCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get commonCompany;

  /// No description provided for @commonTeamMember.
  ///
  /// In en, this message translates to:
  /// **'Team member'**
  String get commonTeamMember;

  /// No description provided for @commonApplicant.
  ///
  /// In en, this message translates to:
  /// **'Applicant'**
  String get commonApplicant;

  /// No description provided for @commonCreative.
  ///
  /// In en, this message translates to:
  /// **'Creative'**
  String get commonCreative;

  /// No description provided for @commonJob.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get commonJob;

  /// No description provided for @commonTeamRequest.
  ///
  /// In en, this message translates to:
  /// **'Team request'**
  String get commonTeamRequest;

  /// No description provided for @commonUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get commonUser;

  /// No description provided for @workspaceTeamContractTitle.
  ///
  /// In en, this message translates to:
  /// **'Team contract'**
  String get workspaceTeamContractTitle;

  /// No description provided for @workspaceMyResponse.
  ///
  /// In en, this message translates to:
  /// **'My response: {label}'**
  String workspaceMyResponse(String label);

  /// No description provided for @workspaceRoleAmount.
  ///
  /// In en, this message translates to:
  /// **'{role} · {amount}'**
  String workspaceRoleAmount(String role, String amount);

  /// No description provided for @metaPair.
  ///
  /// In en, this message translates to:
  /// **'{first} · {second}'**
  String metaPair(String first, String second);

  /// No description provided for @metaTriple.
  ///
  /// In en, this message translates to:
  /// **'{first} · {second} · {third}'**
  String metaTriple(String first, String second, String third);

  /// No description provided for @companyDashboard.
  ///
  /// In en, this message translates to:
  /// **'Company dashboard'**
  String get companyDashboard;

  /// No description provided for @companyDashboardNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} dashboard'**
  String companyDashboardNamed(String name);

  /// No description provided for @companyMemberViewDescription.
  ///
  /// In en, this message translates to:
  /// **'Company {role} view: read the pipeline and recommended talent. Only owners and admins can manage it.'**
  String companyMemberViewDescription(String role);

  /// No description provided for @companyMoveToStage.
  ///
  /// In en, this message translates to:
  /// **'Move to {stage}'**
  String companyMoveToStage(String stage);

  /// No description provided for @companyRecommendationStats.
  ///
  /// In en, this message translates to:
  /// **'{rating} · {reviews, plural, =0{no reviews} one{1 review} other{{reviews} reviews}} · {projects, plural, =0{no projects} one{1 project} other{{projects} projects}}'**
  String companyRecommendationStats(String rating, int reviews, int projects);

  /// No description provided for @companyNewTalent.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get companyNewTalent;

  /// No description provided for @companyTotalContractValue.
  ///
  /// In en, this message translates to:
  /// **'Total contract value: {amount}'**
  String companyTotalContractValue(String amount);

  /// No description provided for @adminVerificationMeta.
  ///
  /// In en, this message translates to:
  /// **'{type} · {id} · submitted {date}'**
  String adminVerificationMeta(String type, String id, String date);

  /// No description provided for @adminReviewNoteValue.
  ///
  /// In en, this message translates to:
  /// **'Review note: {note}'**
  String adminReviewNoteValue(String note);

  /// No description provided for @adminVerificationApproveMessage.
  ///
  /// In en, this message translates to:
  /// **'This grants verified status to {name}. The decision is recorded and the account is notified.'**
  String adminVerificationApproveMessage(String name);

  /// No description provided for @adminVerificationRejectMessage.
  ///
  /// In en, this message translates to:
  /// **'This marks {name} as rejected. Add a note so the account knows what to fix.'**
  String adminVerificationRejectMessage(String name);

  /// No description provided for @adminAnswerValue.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}'**
  String adminAnswerValue(String answer);

  /// No description provided for @adminExistingAnswer.
  ///
  /// In en, this message translates to:
  /// **'Existing answer: {answer}'**
  String adminExistingAnswer(String answer);

  /// No description provided for @adminReportTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} report'**
  String adminReportTitle(String type);

  /// No description provided for @adminReportTarget.
  ///
  /// In en, this message translates to:
  /// **'Target {id} · reported {date}'**
  String adminReportTarget(String id, String date);

  /// No description provided for @adminPreviousAction.
  ///
  /// In en, this message translates to:
  /// **'Previous action: {action}'**
  String adminPreviousAction(String action);

  /// No description provided for @adminReportedAuthorBannedPermanently.
  ///
  /// In en, this message translates to:
  /// **'The reported author is banned permanently. The reason is stored on the account.'**
  String get adminReportedAuthorBannedPermanently;

  /// No description provided for @adminReportedAuthorBannedDays.
  ///
  /// In en, this message translates to:
  /// **'The reported author is banned for {days, plural, one{1 day} other{{days} days}}. The reason is stored on the account.'**
  String adminReportedAuthorBannedDays(int days);

  /// No description provided for @adminSafetyMeta.
  ///
  /// In en, this message translates to:
  /// **'Sender {sender} · reporter {reporter} · {date}'**
  String adminSafetyMeta(String sender, String reporter, String date);

  /// No description provided for @adminQuotedExcerpt.
  ///
  /// In en, this message translates to:
  /// **'“{excerpt}”'**
  String adminQuotedExcerpt(String excerpt);

  /// No description provided for @adminSenderId.
  ///
  /// In en, this message translates to:
  /// **'Sender {id}'**
  String adminSenderId(String id);

  /// No description provided for @adminMessageKind.
  ///
  /// In en, this message translates to:
  /// **'({kind})'**
  String adminMessageKind(String kind);

  /// No description provided for @adminPayoutMeta.
  ///
  /// In en, this message translates to:
  /// **'{amount} · method {method} · {date}'**
  String adminPayoutMeta(String amount, String method, String date);

  /// No description provided for @adminDisputeMeta.
  ///
  /// In en, this message translates to:
  /// **'{reason} · opened {date}'**
  String adminDisputeMeta(String reason, String date);

  /// No description provided for @adminDisputeAmounts.
  ///
  /// In en, this message translates to:
  /// **'Release {release} · Refund {refund}'**
  String adminDisputeAmounts(String release, String refund);

  /// No description provided for @adminDisputeAmountsMustMatch.
  ///
  /// In en, this message translates to:
  /// **'Both amounts must be positive and add up to {amount}.'**
  String adminDisputeAmountsMustMatch(String amount);

  /// No description provided for @adminDisputeReleaseMessage.
  ///
  /// In en, this message translates to:
  /// **'The freelancer receives {amount}. The workspace is marked completed.'**
  String adminDisputeReleaseMessage(String amount);

  /// No description provided for @adminDisputeRefundMessage.
  ///
  /// In en, this message translates to:
  /// **'The client is refunded {amount}. The workspace is cancelled.'**
  String adminDisputeRefundMessage(String amount);

  /// No description provided for @adminDisputePartialMessage.
  ///
  /// In en, this message translates to:
  /// **'Release {release} and refund {refund}. The workspace is marked completed.'**
  String adminDisputePartialMessage(String release, String refund);

  /// No description provided for @adminWorkspaceAmount.
  ///
  /// In en, this message translates to:
  /// **'Workspace amount {amount}'**
  String adminWorkspaceAmount(String amount);

  /// No description provided for @adminUserBannedReason.
  ///
  /// In en, this message translates to:
  /// **'User banned: {reason}'**
  String adminUserBannedReason(String reason);

  /// No description provided for @adminBanExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String adminBanExpires(String date);

  /// No description provided for @adminDocumentLabel.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get adminDocumentLabel;

  /// No description provided for @commonGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get commonGuest;

  /// No description provided for @commonFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get commonFeedback;

  /// No description provided for @adminReportWillBeMarked.
  ///
  /// In en, this message translates to:
  /// **'The report will be marked {status}.'**
  String adminReportWillBeMarked(String status);

  /// No description provided for @adminParticipantsNames.
  ///
  /// In en, this message translates to:
  /// **'Participants: {names}'**
  String adminParticipantsNames(String names);

  /// No description provided for @commonNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get commonNone;

  /// No description provided for @adminPayoutMovesTo.
  ///
  /// In en, this message translates to:
  /// **'The request moves to {status} and the freelancer is notified.'**
  String adminPayoutMovesTo(String status);

  /// No description provided for @adminRecordResolution.
  ///
  /// In en, this message translates to:
  /// **'Record resolution'**
  String get adminRecordResolution;

  /// No description provided for @feedPostSaved.
  ///
  /// In en, this message translates to:
  /// **'Post saved'**
  String get feedPostSaved;

  /// No description provided for @feedPostUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Post removed from saved'**
  String get feedPostUnsaved;

  /// No description provided for @feedPostCopied.
  ///
  /// In en, this message translates to:
  /// **'Post copied'**
  String get feedPostCopied;

  /// No description provided for @feedReportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Report submitted for review'**
  String get feedReportSubmitted;

  /// No description provided for @feedSharePostText.
  ///
  /// In en, this message translates to:
  /// **'{author} on Workfolio: {body}'**
  String feedSharePostText(String author, String body);

  /// No description provided for @feedInterestRemoved.
  ///
  /// In en, this message translates to:
  /// **'Interest removed'**
  String get feedInterestRemoved;

  /// No description provided for @feedInterestExpressed.
  ///
  /// In en, this message translates to:
  /// **'You expressed interest in this project'**
  String get feedInterestExpressed;

  /// No description provided for @feedRepostedBy.
  ///
  /// In en, this message translates to:
  /// **'Reposted {author}'**
  String feedRepostedBy(String author);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name} 👋'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get adminDashboard;

  /// No description provided for @consultResponseDate.
  ///
  /// In en, this message translates to:
  /// **'Response date · {date}'**
  String consultResponseDate(String date);

  /// No description provided for @jobsInterestedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No interested} one{1 interested} other{{count} interested}}'**
  String jobsInterestedCount(int count);

  /// No description provided for @jobsRequiredSkills.
  ///
  /// In en, this message translates to:
  /// **'Required skills: {skills}'**
  String jobsRequiredSkills(String skills);

  /// No description provided for @jobsDeliverablesValue.
  ///
  /// In en, this message translates to:
  /// **'Deliverables: {value}'**
  String jobsDeliverablesValue(String value);

  /// No description provided for @jobsExperienceValue.
  ///
  /// In en, this message translates to:
  /// **'Experience: {value}'**
  String jobsExperienceValue(String value);

  /// No description provided for @jobsApplicationStatus.
  ///
  /// In en, this message translates to:
  /// **'Application status: {status}'**
  String jobsApplicationStatus(String status);

  /// No description provided for @jobsSponsored.
  ///
  /// In en, this message translates to:
  /// **'Sponsored'**
  String get jobsSponsored;

  /// No description provided for @jobsSponsoredUntil.
  ///
  /// In en, this message translates to:
  /// **'Sponsored until {date}'**
  String jobsSponsoredUntil(String date);

  /// No description provided for @jobsSponsorshipExpired.
  ///
  /// In en, this message translates to:
  /// **'Sponsorship expired {date}'**
  String jobsSponsorshipExpired(String date);

  /// No description provided for @jobsNotSponsored.
  ///
  /// In en, this message translates to:
  /// **'Not sponsored'**
  String get jobsNotSponsored;

  /// No description provided for @commonHirer.
  ///
  /// In en, this message translates to:
  /// **'Hirer'**
  String get commonHirer;

  /// No description provided for @paymentsSummaryMeta.
  ///
  /// In en, this message translates to:
  /// **'Currency {currency} · Commission {percent}%'**
  String paymentsSummaryMeta(String currency, String percent);

  /// No description provided for @paymentsActiveUntil.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}'**
  String paymentsActiveUntil(String date);

  /// No description provided for @paymentsActiveUntilServerTermEnd.
  ///
  /// In en, this message translates to:
  /// **'Active until the server term end'**
  String get paymentsActiveUntilServerTermEnd;

  /// No description provided for @paymentsNotSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Not subscribed'**
  String get paymentsNotSubscribed;

  /// No description provided for @paymentsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String paymentsStatus(String status);

  /// No description provided for @paymentsPayoutMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} account'**
  String paymentsPayoutMethodTitle(String type);

  /// No description provided for @paymentsPayoutMethodMasked.
  ///
  /// In en, this message translates to:
  /// **'•••• {last4}'**
  String paymentsPayoutMethodMasked(String last4);

  /// No description provided for @paymentsPayoutMethodDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get paymentsPayoutMethodDefault;

  /// No description provided for @paymentsEarningsOverview.
  ///
  /// In en, this message translates to:
  /// **'Earnings overview'**
  String get paymentsEarningsOverview;

  /// No description provided for @paymentsSpendingOverview.
  ///
  /// In en, this message translates to:
  /// **'Spending overview'**
  String get paymentsSpendingOverview;

  /// No description provided for @paymentsPayoutMethodSummary.
  ///
  /// In en, this message translates to:
  /// **'{type} •••• {last4}'**
  String paymentsPayoutMethodSummary(String type, String last4);

  /// No description provided for @enumCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get enumCompany;

  /// No description provided for @enumHirer.
  ///
  /// In en, this message translates to:
  /// **'Hirer'**
  String get enumHirer;

  /// No description provided for @enumIndividual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get enumIndividual;

  /// No description provided for @profileAccountType.
  ///
  /// In en, this message translates to:
  /// **'Account type: {type}'**
  String profileAccountType(String type);

  /// No description provided for @profileCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories: {categories}'**
  String profileCategories(String categories);

  /// No description provided for @profileHiringFor.
  ///
  /// In en, this message translates to:
  /// **'Hiring for: {preference}'**
  String profileHiringFor(String preference);

  /// No description provided for @profileVerificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get profileVerificationRejected;

  /// No description provided for @profileVerificationRejectedWithNote.
  ///
  /// In en, this message translates to:
  /// **'Rejected: {note}'**
  String profileVerificationRejectedWithNote(String note);

  /// No description provided for @profileLegalFilesSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No legal files selected.} one{1 legal file selected.} other{{count} legal files selected.}}'**
  String profileLegalFilesSelected(int count);

  /// No description provided for @profileAwaitingPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment · {status}'**
  String profileAwaitingPaymentStatus(String status);

  /// No description provided for @profileSubscriptionStart.
  ///
  /// In en, this message translates to:
  /// **'Subscription start: {date}'**
  String profileSubscriptionStart(String date);

  /// No description provided for @profileSubscriptionRenewal.
  ///
  /// In en, this message translates to:
  /// **'Expiration / renewal: {date}'**
  String profileSubscriptionRenewal(String date);

  /// No description provided for @profileRepostedPost.
  ///
  /// In en, this message translates to:
  /// **'Reposted {author}’s post'**
  String profileRepostedPost(String author);

  /// No description provided for @profilePinToProfile.
  ///
  /// In en, this message translates to:
  /// **'Pin to profile'**
  String get profilePinToProfile;

  /// No description provided for @profileUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get profileUnpin;

  /// No description provided for @profileTools.
  ///
  /// In en, this message translates to:
  /// **'Tools: {tools}'**
  String profileTools(String tools);

  /// No description provided for @timeShortMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String timeShortMinutes(int count);

  /// No description provided for @timeShortHours.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String timeShortHours(int count);

  /// No description provided for @timeShortDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String timeShortDays(int count);

  /// No description provided for @messagesMessageBlocked.
  ///
  /// In en, this message translates to:
  /// **'Message blocked. {reason}'**
  String messagesMessageBlocked(String reason);

  /// No description provided for @messagesReportReference.
  ///
  /// In en, this message translates to:
  /// **'Report submitted to Workfolio. Reference {id}.'**
  String messagesReportReference(String id);

  /// No description provided for @workspaceOffersRemaining.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {limit} offers remaining this week'**
  String workspaceOffersRemaining(int remaining, int limit);

  /// No description provided for @workspaceOffersRemainingUsed.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {limit} offers remaining this week ({used} used)'**
  String workspaceOffersRemainingUsed(int remaining, int limit, int used);

  /// No description provided for @termsVersions.
  ///
  /// In en, this message translates to:
  /// **'Terms version {terms} · Privacy version {privacy}'**
  String termsVersions(String terms, String privacy);

  /// No description provided for @termsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String termsVersion(String version);

  /// No description provided for @termsSectionNumber.
  ///
  /// In en, this message translates to:
  /// **'{number}. {title}'**
  String termsSectionNumber(int number, String title);

  /// No description provided for @companyCurrentTermEnds.
  ///
  /// In en, this message translates to:
  /// **'Current term ends {date} · {status}'**
  String companyCurrentTermEnds(String date, String status);

  /// No description provided for @talentNoReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get talentNoReviewsYet;

  /// No description provided for @talentReviewSummary.
  ///
  /// In en, this message translates to:
  /// **'{rating} · {count, plural, one{1 review} other{{count} reviews}}'**
  String talentReviewSummary(String rating, int count);

  /// No description provided for @commonBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get commonBlock;

  /// No description provided for @commonUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get commonUnblock;

  /// No description provided for @onboardingSkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkipForNow;

  /// No description provided for @commonUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get commonUntitled;

  /// No description provided for @commonLabelValue.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String commonLabelValue(String label, String value);

  /// No description provided for @jobsDeadlineShort.
  ///
  /// In en, this message translates to:
  /// **'Deadline {date}'**
  String jobsDeadlineShort(String date);

  /// No description provided for @companyApplicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Applications · {title}'**
  String companyApplicationsTitle(String title);

  /// No description provided for @commonDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get commonDevice;

  /// No description provided for @profileSharePortfolioHeader.
  ///
  /// In en, this message translates to:
  /// **'Portfolio:'**
  String get profileSharePortfolioHeader;

  /// No description provided for @profileShareProjectLine.
  ///
  /// In en, this message translates to:
  /// **'• {title}'**
  String profileShareProjectLine(String title);

  /// No description provided for @profileShareFooter.
  ///
  /// In en, this message translates to:
  /// **'Shared from Workfolio.'**
  String get profileShareFooter;

  /// No description provided for @profileExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get profileExperience;

  /// No description provided for @profileEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get profileEducation;

  /// No description provided for @profileLinks.
  ///
  /// In en, this message translates to:
  /// **'Professional links'**
  String get profileLinks;

  /// No description provided for @commonReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get commonReview;

  /// No description provided for @commonAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get commonAccept;

  /// No description provided for @commonReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get commonReject;

  /// No description provided for @profileWebsiteUrl.
  ///
  /// In en, this message translates to:
  /// **'Website URL'**
  String get profileWebsiteUrl;

  /// No description provided for @profileNamedUrl.
  ///
  /// In en, this message translates to:
  /// **'{name} URL'**
  String profileNamedUrl(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
