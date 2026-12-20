// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navFeed => 'Feed';

  @override
  String get navHome => 'Home';

  @override
  String get navJobs => 'Jobs';

  @override
  String get navHire => 'Hire';

  @override
  String get navHireTalent => 'Hire talent';

  @override
  String get navMessages => 'Messages';

  @override
  String get navConsult => 'Consult';

  @override
  String get navConsultations => 'Consultations';

  @override
  String get navSearch => 'Search';

  @override
  String get navSettings => 'Settings';

  @override
  String get navBusinessSuite => 'Business Suite';

  @override
  String get navBusinessSuitePro => 'Business Suite Pro';

  @override
  String get navAdmin => 'Admin';

  @override
  String get navAdminConsole => 'Admin console';

  @override
  String get navSearchWorkfolio => 'Search Workfolio';

  @override
  String get navMyProfile => 'My profile';

  @override
  String get navNotifications => 'Notifications';

  @override
  String navNotificationsUnread(int count) {
    return 'Notifications, $count unread';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsDescription =>
      'Manage your account, preferences, and privacy.';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAccountSub => 'Your Workfolio account details';

  @override
  String get settingsPersonal => 'Personal information';

  @override
  String get settingsPersonalSub => 'Edit your profile details';

  @override
  String get settingsSecurity => 'Password and security';

  @override
  String get settingsSecuritySub => 'Manage your password and sign-in options';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsSub => 'Choose what you hear about';

  @override
  String get settingsPush => 'Push notifications';

  @override
  String get settingsPushSub => 'Updates about messages, jobs, and activity';

  @override
  String get settingsEmail => 'Email updates';

  @override
  String get settingsEmailSub => 'Recommendations and product news';

  @override
  String get settingsMessagesOnly => 'Messages only';

  @override
  String get settingsMessagesOnlySub => 'Limit push alerts to direct messages';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacySub => 'Control what other people can see';

  @override
  String get settingsPublicProfile => 'Public profile';

  @override
  String get settingsPublicProfileSub =>
      'Let people discover your profile and portfolio';

  @override
  String get settingsAvailability => 'Show availability';

  @override
  String get settingsAvailabilitySub =>
      'Let clients know you are open to opportunities';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsPreferencesSub => 'Customize your Workfolio experience';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsFontSize => 'Font size';

  @override
  String get settingsFontSizeSub => 'Adjust text size across the app';

  @override
  String get settingsSmall => 'Small';

  @override
  String get settingsMedium => 'Medium';

  @override
  String get settingsLarge => 'Large';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsSupportSub => 'We are here if you need a hand';

  @override
  String get settingsHelp => 'Help center';

  @override
  String get settingsHelpSub => 'Find answers to common questions';

  @override
  String get settingsFeedback => 'Send feedback';

  @override
  String get settingsFeedbackSub => 'Tell us what we can improve';

  @override
  String get settingsAbout => 'About Workfolio';

  @override
  String get settingsLogout => 'Log out';

  @override
  String get settingsLogoutTitle => 'Log out?';

  @override
  String get settingsLogoutMessage =>
      'Are you sure you want to log out of Workfolio?';

  @override
  String get settingsLogoutBackend =>
      'Authentication is not connected yet. Connect the logout action to your backend to end the real session.';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsPushDevices => 'Push devices';

  @override
  String get settingsPushDevicesSub =>
      'Phones and tablets registered for notifications';

  @override
  String get settingsBlockedUsers => 'Blocked users';

  @override
  String get settingsBlockedUsersSub => 'People you blocked';

  @override
  String get settingsSavedTalent => 'Saved talent';

  @override
  String get settingsSavedTalentSub => 'Profiles you saved';

  @override
  String get settingsSavedPosts => 'Saved posts';

  @override
  String get settingsSavedPostsSub => 'Posts you saved';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsPrivacyPolicySub =>
      'Private messages, reports and safety alerts';

  @override
  String get settingsPrivacyPolicyTitle =>
      'Privacy Policy — Private Messages & Safety';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get settingsDarkAppearance => 'Dark appearance is on';

  @override
  String get settingsLightAppearance => 'Light appearance is on';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDone => 'Done';

  @override
  String get commonOk => 'OK';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonGoBack => 'Go back';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonPleaseWait => 'Please wait';

  @override
  String get serverUnreachable => 'Could not reach the server.';

  @override
  String get serverUnreachableTryAgain =>
      'Could not reach the server. Try again.';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get pleaseTryAgain => 'Please try again.';

  @override
  String get versionLabel => 'Version';

  @override
  String get platformLabel => 'Platform';

  @override
  String get versionValue => 'Version 1.0.0';

  @override
  String get fullName => 'Full name';

  @override
  String get professionalTitle => 'Professional title';

  @override
  String get location => 'Location';

  @override
  String get aboutYou => 'About you';

  @override
  String get profileSavedOnDevice => 'Profile details saved on this device';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get passwordMinLength => 'Password must be at least 8 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get enterCurrentPassword => 'Enter your current password';

  @override
  String get passwordUpdated => 'Password updated.';

  @override
  String get updatePassword => 'Update password';

  @override
  String get accountSecurityStatus => 'Account security status';

  @override
  String get localSecuritySettings =>
      'Local security settings are available. No sign-in provider is connected yet.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get faqTitle => 'Frequently asked questions';

  @override
  String get faqEditProfileQ => 'How do I edit my profile?';

  @override
  String get faqEditProfileA =>
      'Open Settings → Account → Personal information, edit your details, then tap Save.';

  @override
  String get faqFontSizeQ => 'How do I change font size?';

  @override
  String get faqFontSizeA =>
      'Open Preferences → Font size and choose your preferred size.';

  @override
  String get faqNotificationsQ => 'Can I turn off notifications?';

  @override
  String get faqNotificationsA =>
      'Use the switches in Notifications to control push and email updates.';

  @override
  String get faqDeleteAccountQ => 'Can I delete my account?';

  @override
  String get faqDeleteAccountA =>
      'The confirmation flow is present, but permanent deletion requires a backend connection.';

  @override
  String get improveWorkfolio => 'Help us improve Workfolio';

  @override
  String get feedbackType => 'Feedback type';

  @override
  String get feedbackSuggestion => 'Suggestion';

  @override
  String get feedbackBug => 'Bug report';

  @override
  String get feedbackOther => 'Other';

  @override
  String get subject => 'Subject';

  @override
  String get yourFeedback => 'Your feedback';

  @override
  String get subjectAndMessageRequired => 'Please enter a subject and message';

  @override
  String get feedbackSent => 'Feedback sent. Thank you!';

  @override
  String get feedbackSavedLocally =>
      'Could not send. Feedback saved on this device.';

  @override
  String get submitFeedback => 'Submit feedback';

  @override
  String get aboutPlatformDescription =>
      'A platform that helps freelancers showcase their work and connect with opportunities.';

  @override
  String get confirmDeletionRequest => 'Confirm deletion request';

  @override
  String get deletionCannotBeUndone =>
      'This cannot be undone. Your account data will be permanently deleted.';

  @override
  String get passwordToConfirm => 'Password to confirm';

  @override
  String get deleting => 'Deleting…';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get permanentAccountDeletion => 'Permanent account deletion';

  @override
  String get deletionAfterReauth =>
      'This action cannot be undone. Your account and data are permanently deleted after re-authentication.';

  @override
  String get follow => 'Follow';

  @override
  String get following => 'Following';

  @override
  String get savePost => 'Save post';

  @override
  String get unsavePost => 'Unsave post';

  @override
  String get copyPostLink => 'Copy post link';

  @override
  String get reportPost => 'Report post';

  @override
  String get liked => 'Liked';

  @override
  String get like => 'Like';

  @override
  String get reposted => 'Reposted';

  @override
  String get repost => 'Repost';

  @override
  String get exploreTalent => 'Explore talent';

  @override
  String get interested => 'Interested';

  @override
  String get imInterested => 'I’m interested';

  @override
  String get addCustomSkill => 'Add custom skill';

  @override
  String selectSkillsCount(int count) {
    return 'Select skills ($count)';
  }

  @override
  String get searchSkills => 'Search skills';

  @override
  String get comments => 'Comments';

  @override
  String get closeComments => 'Close comments';

  @override
  String get cancelReply => 'Cancel reply';

  @override
  String get reactToComment => 'React to comment';

  @override
  String get reply => 'Reply';

  @override
  String replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get writeComment => 'Write a comment...';

  @override
  String get couldNotSaveComment => 'Could not save your comment. Try again.';

  @override
  String commentsCount(int count) {
    return '$count comments';
  }

  @override
  String get post => 'Post';

  @override
  String get share => 'Share';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get message => 'Message';

  @override
  String get sendMessage => 'Send message';

  @override
  String get startConversation => 'Start a conversation';

  @override
  String get showTranslation => 'Show translation';

  @override
  String get hideTranslation => 'Hide translation';

  @override
  String get translationUnavailable =>
      'Translation is unavailable for this post.';

  @override
  String get addComment => 'Add comment';

  @override
  String get comment => 'Comment';

  @override
  String get authCreateYourAccount => 'Create your account';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authStartProfile => 'Start building your Workfolio profile.';

  @override
  String get authSignInToContinue => 'Sign in to continue to your Workfolio.';

  @override
  String get authYourName => 'Your name';

  @override
  String get authEnterYourName => 'Enter your name';

  @override
  String get authEmailAddress => 'Email address';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authEnterValidEmail => 'Enter a valid email address';

  @override
  String get authEnterValidEmailDot => 'Enter a valid email address.';

  @override
  String get authPassword => 'Password';

  @override
  String get authAtLeast8Characters => 'At least 8 characters';

  @override
  String get authUseAtLeast8 => 'Use at least 8 characters';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authRepeatPassword => 'Repeat your password';

  @override
  String get authRememberMe => 'Remember me';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authOrContinueWith => 'or continue with';

  @override
  String get authGoogle => 'Google';

  @override
  String get authAlreadyHaveAccount => 'Already have an account? ';

  @override
  String get authNewToWorkfolio => 'New to Workfolio? ';

  @override
  String get authCreateAnAccount => 'Create an account';

  @override
  String get authTermsNotice =>
      'By continuing, you agree to our Terms and Privacy Policy.';

  @override
  String get authResetPassword => 'Reset your password';

  @override
  String get authResetCodeFromEmail => 'Reset code from email';

  @override
  String get authSetNewPassword => 'Set new password';

  @override
  String get authSendResetLink => 'Send reset link';

  @override
  String get authResetCodeSent =>
      'If that email exists, a reset code was sent. Enter it below with a new password.';

  @override
  String get authResetCodeRequired =>
      'Enter the reset code and a password of at least 8 characters.';

  @override
  String get authPasswordUpdated =>
      'Password updated. Sign in with the new password.';

  @override
  String get authGoogleNeedsClientId =>
      'Google sign in needs GOOGLE_CLIENT_ID at build time.';

  @override
  String get authGoogleFailed => 'Google sign in failed. Try again.';

  @override
  String get authGoogleNoIdToken => 'Google did not return an ID token';

  @override
  String get authBetterPlace => 'A better place to build your next chapter.';

  @override
  String get authCommunityCreativeWork => 'A community for creative work';

  @override
  String get authEveryoneStartsSomewhere => 'Everyone starts\nsomewhere.';

  @override
  String get authMeetTalentedPeople =>
      'Meet talented people, find meaningful opportunities, and show the world what you do best.';

  @override
  String get companyTermsTitle => 'Company Terms & Conditions';

  @override
  String get companyTermsAgree =>
      'I have read and agree to the Company Terms & Conditions.';

  @override
  String get companyTermsSubmit => 'Accept and submit for review';

  @override
  String get freelancerTermsTitle => 'Freelancer Terms & Conditions';

  @override
  String get recruiterTermsTitle => 'Recruiter Terms & Conditions';

  @override
  String get termsReadBefore =>
      'Please read the terms and privacy policy before continuing.';

  @override
  String get termsAgree =>
      'I have read and agree to the Terms & Conditions and acknowledge the Privacy Policy.';

  @override
  String get termsAgreeContinue => 'Agree and continue';

  @override
  String get companyVerificationAttention => 'Verification needs attention';

  @override
  String get companyCompleteApplication => 'Complete your company application';

  @override
  String get companyReviewDone => 'Review is done';

  @override
  String get companyAccountUnderReview => 'Account under review';

  @override
  String get companyRejectedNote =>
      'Your verification was rejected. Review the note, update the legal documents and submit again.';

  @override
  String get companyCompleteDetails =>
      'Complete company details, legal documents and the Company Terms & Conditions.';

  @override
  String get companyApproved =>
      'Your company application has been approved. Activate Business Suite Pro to access your account.';

  @override
  String get companyAwaitingApproval =>
      'Your company application is awaiting approval. Account access and payment remain locked until the review is complete.';

  @override
  String get companyApplicationAndTerms => 'Company application and terms';

  @override
  String get companyVerificationReview => 'Company verification review';

  @override
  String get companySuitePayment => 'Business Suite Pro payment';

  @override
  String get companyPayAnnual => 'Pay annual subscription';

  @override
  String get companyOnlyOwnersPay =>
      'Only company owners and admins can pay for the subscription.';

  @override
  String get companyPaymentOpensAccount =>
      'Your account opens after the provider confirms payment. Checkout is completed on the secure provider page.';

  @override
  String get companyUpdateApplication => 'Update company application';

  @override
  String get companyReviewStatusPending => 'Review status: Pending Review';

  @override
  String get companyNoReviewService =>
      'This frontend has no connected review service; a real approval must come from the backend.';

  @override
  String get companyChecking => 'Checking…';

  @override
  String get companyCheckStatus => 'Check review / payment status';

  @override
  String get signOut => 'Sign out';

  @override
  String get emptyNoNotifications => 'No notifications yet';

  @override
  String get emptyAllCaughtUp => 'You’re all caught up.';

  @override
  String get emptyAllCaughtUpPlain => 'All caught up';

  @override
  String get emptyNoJobs => 'No jobs found';

  @override
  String get emptyNoMatchingJobs => 'No matching jobs found';

  @override
  String get emptyNoMatchingPeople => 'No matching people found';

  @override
  String get emptyNoProfessionals => 'No professionals found.';

  @override
  String get emptyNoCompanies => 'No companies found.';

  @override
  String get emptyNoProjects => 'No projects found.';

  @override
  String get emptyNoPosts => 'No posts found.';

  @override
  String get emptyNoOpenJobs => 'No open jobs right now.';

  @override
  String get emptyNoConversations => 'No conversations yet.';

  @override
  String get emptyNoSavedPosts => 'No saved posts yet.';

  @override
  String get emptyNoSavedTalent => 'No saved talent yet.';

  @override
  String get emptyNoApplications => 'No applications yet.';

  @override
  String get emptyNoActiveProjects => 'No active projects yet';

  @override
  String get emptyNoOfficialOffers => 'No official offers yet';

  @override
  String get emptyNoProjectProposals => 'No project proposals yet';

  @override
  String get emptyNoProjectPayments => 'No project payments yet';

  @override
  String get emptyNoDisputes => 'No disputes';

  @override
  String get emptyNoReceipts => 'No receipts yet.';

  @override
  String get emptyNoDeliverables => 'No deliverables submitted yet.';

  @override
  String get emptyNoExtensionRequests => 'No extension requests yet.';

  @override
  String get emptyNoTeamContracts => 'No team contracts assigned to you yet.';

  @override
  String get emptyNoFreelancers => 'No freelancers found yet';

  @override
  String get emptyNoRecommendedJobs => 'No recommended jobs found';

  @override
  String get emptyNoRecommendedFreelancers => 'No recommended freelancers yet.';

  @override
  String get emptyNoPayoutMethod => 'No payout method yet.';

  @override
  String get emptyNoPayoutRequests => 'No payout requests yet.';

  @override
  String get emptyNoConfirmedTransactions => 'No confirmed transactions yet.';

  @override
  String get emptyNoPortfolioWork => 'No portfolio work yet.';

  @override
  String get emptyNoReviews => 'No reviews yet';

  @override
  String get emptyNoBio => 'No bio yet.';

  @override
  String get emptyNoFollowedPosts =>
      'No posts from followed accounts yet. Explore and follow people to see their updates here.';

  @override
  String get emptyNoPeople => 'No people found.';

  @override
  String get emptyNoDescription => 'No description provided.';

  @override
  String get errorLoadProfile => 'Could not load profile. Please try again.';
}
