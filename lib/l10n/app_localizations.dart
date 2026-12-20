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
  /// **'Notifications, {count} unread'**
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

  /// No description provided for @settingsPublicProfile.
  ///
  /// In en, this message translates to:
  /// **'Public profile'**
  String get settingsPublicProfile;

  /// No description provided for @settingsPublicProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Let people discover your profile and portfolio'**
  String get settingsPublicProfileSub;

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
  /// **'{count} comments'**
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
