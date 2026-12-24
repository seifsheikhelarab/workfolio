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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notifications, $count unread',
      one: 'Notifications, $count unread',
      zero: 'Notifications',
    );
    return '$_temp0';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '$count comment',
      zero: 'No comments',
    );
    return '$_temp0';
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

  @override
  String get adminadminAccessRequired => 'Admin access required';

  @override
  String get adminthisAreaIsRestrictedTo =>
      'This area is restricted to platform administrators. ';

  @override
  String get adminmoderationQueuesSensitiveActionsAsk =>
      'Moderation queues. Sensitive actions ask for confirmation ';

  @override
  String get companynoCompanyOrganizationIsConnected =>
      'No company organization is connected to this account yet.';

  @override
  String get companyanActiveBusinessSuitePro =>
      'An active Business Suite Pro subscription is required for the recruitment dashboard, team requests and team contracts.';

  @override
  String get companytheServerCheckedThisCompany =>
      'The server checked this company organization and did not find an active term.';

  @override
  String get companysubscribeToBusinessSuitePro =>
      'Subscribe to Business Suite Pro';

  @override
  String get companyonlyCompanyOwnersAndAdmins =>
      'Only company owners and admins can manage the subscription.';

  @override
  String get companycheckAgain => 'Check again';

  @override
  String get companyrequestAFullTeam => 'Request a full team';

  @override
  String get companyhiringWorkspace => 'Hiring workspace';

  @override
  String get companyrecruitmentPipeline => 'Recruitment pipeline';

  @override
  String get companywithdrawnApplicationsAreExcludedFrom =>
      'Withdrawn applications are excluded from the pipeline and its counts.';

  @override
  String get companytalentRecommendations => 'Talent recommendations';

  @override
  String get companyrankedVerifiedFreelancersFromThe =>
      'Ranked verified freelancers from the Business Suite directory.';

  @override
  String get companyteamRequests => 'Team requests';

  @override
  String get companycreateTeamRequest => 'Create team request';

  @override
  String get companyuploadAProjectBriefSelect =>
      'Upload a project brief, select the roles you need and ask for a recommended team.';

  @override
  String get companynoTeamRequestsYet => 'No team requests yet.';

  @override
  String get companyteamContracts => 'Team contracts';

  @override
  String get companycreateContract => 'Create contract';

  @override
  String get companycontractsAreCreatedAsDrafts =>
      'Contracts are created as drafts, then sent to each participant for acceptance.';

  @override
  String get companynoTeamContractsYet => 'No team contracts yet.';

  @override
  String get companysendToParticipants => 'Send to participants';

  @override
  String get companycancelContract => 'Cancel contract';

  @override
  String get companyprojectTeamRequest => 'Project team request';

  @override
  String get companyrolesNeeded => 'Roles needed';

  @override
  String get companyattachProjectBrief => 'Attach project brief';

  @override
  String get companybriefDocumentsAreUploadedTo =>
      'Brief documents are uploaded to Workfolio before the request is sent.';

  @override
  String get companysendRequest => 'Send request';

  @override
  String get companyfullTeamContract => 'Full team contract';

  @override
  String get companyparticipantsAndShares => 'Participants and shares';

  @override
  String get companytheContractIsADraft =>
      'The contract is a draft until you send it. Each participant accepts or declines their share.';

  @override
  String get authcompanyTermsConditionsEgp25 =>
      'Company Terms & Conditions · EGP 25,000 / year';

  @override
  String get onboardingcouldNotOpenDocumentPicker =>
      'Could not open document picker.';

  @override
  String get onboardingenterAValidBusinessEmail =>
      'Enter a valid business email.';

  @override
  String get onboardingeducation => 'Education';

  @override
  String get onboardingprofessionalLinks => 'Professional links';

  @override
  String get onboardingcompleteYourProfile => 'Complete your profile';

  @override
  String get onboardingchooseYourAccountTypeAnd =>
      'Choose your account type and add your professional details.';

  @override
  String get onboardingemailVerificationNotVerified =>
      'Email verification: Not verified';

  @override
  String get onboardingverificationEmailSentCheckYour =>
      'Verification email sent. Check your inbox.';

  @override
  String get onboardingcouldNotSendTheVerification =>
      'Could not send the verification email.';

  @override
  String get onboardingresendVerificationEmail => 'Resend verification email';

  @override
  String get onboardinglegalDocumentation => 'Legal documentation';

  @override
  String get onboardingbothDocumentCategoriesAreRequired =>
      'Both document categories are required before accepting the company terms.';

  @override
  String get onboardingselectLegalDocuments => 'Select legal documents';

  @override
  String get onboardingfrontendPreviewSelectSampleDocuments =>
      'Frontend preview: select sample documents only. Secure legal document upload and real review require the backend.';

  @override
  String get onboardingidentityAndSelfieVerificationAre =>
      'Identity and selfie verification are required before restricted features are unlocked.';

  @override
  String get onboardingprofileDetailsAreStoredOn =>
      'Your profile details are saved to your Workfolio account when you continue.';

  @override
  String get onboardingcompleteTheHighlightedField =>
      'Complete the highlighted field to continue.';

  @override
  String get onboardingselectBothCategoriesOf =>
      'Select both categories of company documents.';

  @override
  String get onboardingselectAnAccountType => 'Select an account type';

  @override
  String get onboardingenterAValidPhoneNumber => 'Enter a valid phone number';

  @override
  String get onboardingenterAValidEgyptianPhone =>
      'Enter a valid Egyptian phone number';

  @override
  String get onboardingCompanyLogo => 'Company logo';

  @override
  String get onboardingProfilePicture => 'Profile picture';

  @override
  String get profileAvailableForWork => 'Available for work';

  @override
  String get chatYou => 'You';

  @override
  String get chatReactToMessage => 'React to message';

  @override
  String get chatReplyToMessage => 'Reply to message';

  @override
  String get chatRemoveReaction => 'Remove reaction';

  @override
  String get chatReactionWow => 'Wow';

  @override
  String get chatReactionSad => 'Sad';

  @override
  String get chatReactionApplause => 'Applause';

  @override
  String chatReactionCount(String emoji, int count) {
    return '$emoji $count';
  }

  @override
  String get consultmyConsultations => 'My consultations';

  @override
  String get consultnewConsultation => 'New consultation';

  @override
  String get consultteamResponse => 'Team response';

  @override
  String get consultwriteAResponse => 'Write a response';

  @override
  String get consultsubmitResponse => 'Submit response';

  @override
  String get consultattachmentsComingSoon => 'Attachments coming soon';

  @override
  String get consultsubmitRequest => 'Submit request';

  @override
  String get workspaceaddEvidence => 'Add evidence';

  @override
  String get workspaceattachEvidence => 'Attach evidence';

  @override
  String get workspacedispute => 'Dispute';

  @override
  String get workspaceresolutionIsHandledByPlatform =>
      'Resolution is handled by platform administrators.';

  @override
  String get workspaceevidence => 'Evidence';

  @override
  String get workspacenoEvidenceAttachedYet => 'No evidence attached yet.';

  @override
  String get workspacecopyDownloadLink => 'Copy download link';

  @override
  String get feedexplore => 'Explore';

  @override
  String get feedloadMore => 'Load more';

  @override
  String get feedcreateAPost => 'Create a post';

  @override
  String get feedmeetYourCommunityFindYour =>
      'Meet your community. Find your next opportunity.';

  @override
  String get feedexploreJobs => 'Explore jobs';

  @override
  String get feedpeopleToKnow => 'People to know';

  @override
  String get feednoFreelancersLoadedYet => 'No freelancers loaded yet.';

  @override
  String get feedseeAllTalent => 'See all talent →';

  @override
  String get feedtrendingSkills => 'Trending skills';

  @override
  String get feednoSkillsYet => 'No skills yet.';

  @override
  String get hiringsponsoredJobAdvertisements => 'Sponsored job advertisements';

  @override
  String get hiringhiringProjects => 'Hiring & projects';

  @override
  String get hiringmyOpportunities => 'My opportunities';

  @override
  String get hiringfindTheRightCreative => 'Find the right creative';

  @override
  String get hiringbringYourIdeasToLife =>
      'Bring your ideas to life with talented people ready to make them happen.';

  @override
  String get hiringmakeYourNextIdeaReal => 'Make your next idea real.';

  @override
  String get hiringbrowseBySpecialty => 'Browse by specialty';

  @override
  String get hiringchooseACategory => 'Choose a category';

  @override
  String get hiringrecommendedFreelancers => 'Recommended freelancers';

  @override
  String get hiringviewProfile => 'View profile';

  @override
  String get hiringshowAllFreelancers => 'Show all freelancers';

  @override
  String get jobsfindYourNextOpportunity => 'Find your next opportunity';

  @override
  String get jobscuratedRolesWhereYourIdeas =>
      'Curated roles where your ideas can make a difference.';

  @override
  String get jobsbrowse => 'Browse';

  @override
  String get jobsmanage => 'Manage';

  @override
  String get jobsjobVacancies => 'Job vacancies';

  @override
  String get jobsfreelanceProjects => 'Freelance projects';

  @override
  String get jobsfilters => 'Filters';

  @override
  String get jobsnoOpportunitiesFound => 'No opportunities found';

  @override
  String get jobstryChangingYourSearchOr =>
      'Try changing your search or filters.';

  @override
  String get authworkfolio => 'workfolio';

  @override
  String get messagescouldNotSendTheMessage => 'Could not send the message.';

  @override
  String get messagesreportConversation => 'Report conversation';

  @override
  String get messagesreportASuspectedViolationHarassment =>
      'Report a suspected violation, harassment, payment issue, or project dispute.';

  @override
  String get messagesreport => 'Report';

  @override
  String get messagescouldNotSubmitTheReport => 'Could not submit the report.';

  @override
  String get messagescouldNotStartTheConversation =>
      'Could not start the conversation.';

  @override
  String get messagespickUpWhereYourNext =>
      'Pick up where your next great collaboration starts.';

  @override
  String get messagesofficialOffer => 'Official offer';

  @override
  String get messagesprojectWorkspace => 'Project workspace';

  @override
  String get messagespreviewThisLooksLikeIt =>
      'Preview: this looks like it contains contact or payment details. Workfolio checks it on send.';

  @override
  String get messagesnewConversation => 'New conversation';

  @override
  String get notificationscouldNotMarkNotificationsRead =>
      'Could not mark notifications read.';

  @override
  String get notificationsmarkAllRead => 'Mark all read';

  @override
  String get notificationslikesRepostsCommentsReactionsFollows =>
      'Likes, reposts, comments, reactions, follows, and more.';

  @override
  String get workspaceopportunityPublished => 'Opportunity published.';

  @override
  String get workspaceunlimitedOffersBusinessSuitePro =>
      'Unlimited offers · Business Suite Pro';

  @override
  String get workspacejobVacancy => 'Job vacancy';

  @override
  String get workspacefreelanceProject => 'Freelance project';

  @override
  String get workspaceonlyVerifiedIndividualHirersAnd =>
      'Only verified individual Hirers and active Business Suite Pro companies can post opportunities.';

  @override
  String get workspaceback => 'Back';

  @override
  String get workspacedeleteThisOpportunity => 'Delete this opportunity?';

  @override
  String get workspacedelete => 'Delete';

  @override
  String get workspacemyJobs => 'My jobs';

  @override
  String get workspacemyProjects => 'My projects';

  @override
  String get workspaceedit => 'Edit';

  @override
  String get workspaceapplications => 'Applications';

  @override
  String get profileuploadPortfolioWork => 'Upload portfolio work';

  @override
  String get profilephotos => 'Photos';

  @override
  String get profilefiles => 'Files';

  @override
  String get profilephotosOrFilesUpTo =>
      'Photos or files • Up to 2 MB per attachment for local storage.';

  @override
  String get profileaddToPortfolio => 'Add to portfolio';

  @override
  String get profileclose => 'Close';

  @override
  String get profileprofessionalInformation => 'Professional information';

  @override
  String get profilepinned => 'Pinned';

  @override
  String get profilepostsAndReposts => 'Posts and reposts';

  @override
  String get workspaceofficialOffersLiveProjectsDeliverables =>
      'Official offers, live projects, deliverables, extensions and disputes.';

  @override
  String get workspacemyTeamContracts => 'My team contracts';

  @override
  String get workspaceopenDispute => 'Open dispute';

  @override
  String get workspaceopenWorkspace => 'Open workspace';

  @override
  String get workspacefundEscrow => 'Fund escrow';

  @override
  String get workspacesend => 'Send';

  @override
  String get workspacewithdraw => 'Withdraw';

  @override
  String get workspaceaccept => 'Accept';

  @override
  String get workspacedecline => 'Decline';

  @override
  String get workspacethisProfileHasNoServer =>
      'This profile has no server account to hire.';

  @override
  String get workspacesaveDraft => 'Save draft';

  @override
  String get workspacesaveSend => 'Save & send';

  @override
  String get notificationspushDeliveryIsNotConfigured =>
      'Push delivery is not configured in this build. Install a PushTokenAdapter to register this device.';

  @override
  String get notificationsthisDeviceIsRegistered =>
      'This device is registered.';

  @override
  String get notificationsphonesAndTabletsThatReceive =>
      'Phones and tablets that receive Workfolio push notifications.';

  @override
  String get notificationsnoDevicesRegisteredYet =>
      'No devices registered yet.';

  @override
  String get notificationsregisterThisDevice => 'Register this device';

  @override
  String get workspaceunblock => 'Unblock';

  @override
  String get searchsearchDiscovery => 'Search & discovery';

  @override
  String get searchopenJobs => 'Open jobs';

  @override
  String get searchsearchAllJobs => 'Search all jobs';

  @override
  String get searchdescription => 'Description';

  @override
  String get profilereportThisProfile => 'Report this profile';

  @override
  String get profilerateThisTalent => 'Rate this talent';

  @override
  String get profilesubmitReview => 'Submit review';

  @override
  String get profilebackToTalent => 'Back to talent';

  @override
  String get profileabout => 'About';

  @override
  String get profileskills => 'Skills';

  @override
  String get profilerate => 'Rate';

  @override
  String get profileselectedWork => 'Selected work';

  @override
  String get workspaceteamContractsAssignedToYou =>
      'Team contracts assigned to you. Accept or decline your share when a company sends one.';

  @override
  String get workspaceauthorizedDownloadLink => 'Authorized download link';

  @override
  String get workspacecopyLink => 'Copy link';

  @override
  String get workspaceopenADispute => 'Open a dispute';

  @override
  String get workspaceanOpenDisputeFreezesDeliverable =>
      'An open dispute freezes deliverable and extension actions.';

  @override
  String get workspacesubmitDeliverable => 'Submit deliverable';

  @override
  String get workspacerequestExtension => 'Request extension';

  @override
  String get workspacedeliverables => 'Deliverables';

  @override
  String get workspaceapprove => 'Approve';

  @override
  String get workspacerequestRevision => 'Request revision';

  @override
  String get workspacedeadlineExtensions => 'Deadline extensions';

  @override
  String get workspacereject => 'Reject';

  @override
  String get adminquestionsSentToTheWorkfolio =>
      'Questions sent to the Workfolio team.';

  @override
  String get adminsendAnswer => 'Send answer';

  @override
  String get adminworkspaceDisputesResolvingSettlesHeld =>
      'Workspace disputes. Resolving settles held escrow.';

  @override
  String get admininspect => 'Inspect';

  @override
  String get adminnoEvidenceAttached => 'No evidence attached.';

  @override
  String get adminresolveDispute => 'Resolve dispute';

  @override
  String get adminreleaseToFreelancer => 'Release to freelancer';

  @override
  String get adminrefundToClient => 'Refund to client';

  @override
  String get adminpartialSplit => 'Partial split';

  @override
  String get adminresolve => 'Resolve';

  @override
  String get adminproductFeedbackSubmittedByUsers =>
      'Product feedback submitted by users.';

  @override
  String get admintriage => 'Triage';

  @override
  String get adminopen => 'Open';

  @override
  String get admintriaged => 'Triaged';

  @override
  String get adminresolved => 'Resolved';

  @override
  String get admindismissed => 'Dismissed';

  @override
  String get adminsaveTriage => 'Save triage';

  @override
  String get adminwithdrawalRequestsPayingWritesA =>
      'Withdrawal requests. Paying writes a ledger entry.';

  @override
  String get adminprocess => 'Process';

  @override
  String get adminprocessPayout => 'Process payout';

  @override
  String get adminthisRequestHasAlreadyBeen =>
      'This request has already been finalized.';

  @override
  String get adminapply => 'Apply';

  @override
  String get adminuserReportsWithOptionalTakedown =>
      'User reports with optional takedown or author ban.';

  @override
  String get adminresolveReport => 'Resolve report';

  @override
  String get adminreviewed => 'Reviewed';

  @override
  String get adminnoAction => 'No action';

  @override
  String get admintakeDownContent => 'Take down content';

  @override
  String get adminbanAuthor => 'Ban author';

  @override
  String get adminflaggedConversationsMessageInspectionIs =>
      'Flagged conversations. Message inspection is written to the audit log.';

  @override
  String get adminparticipants => 'Participants: ';

  @override
  String get admininspectMessages => 'Inspect messages';

  @override
  String get adminconversationMessages => 'Conversation messages';

  @override
  String get adminaccessToTheseMessagesIs =>
      'Access to these messages is recorded in the moderation ';

  @override
  String get adminnoMessagesFound => 'No messages found.';

  @override
  String get adminflaggedMessage => 'Flagged message';

  @override
  String get adminresolveSafetyAlert => 'Resolve safety alert';

  @override
  String get adminpreviewUnavailableForThisFile =>
      'Preview unavailable for this file type';

  @override
  String get adminsignedLinkCopied => 'Signed link copied.';

  @override
  String get admincopySignedLink => 'Copy signed link';

  @override
  String get adminbanSuspendOrUnbanA => 'Ban, suspend or unban a user';

  @override
  String get admintheServerModeratesByUser =>
      'The server moderates by user id: open a profile, a report or a ';

  @override
  String get adminbanSuspend => 'Ban / suspend';

  @override
  String get adminunban => 'Unban';

  @override
  String get adminapplyModeration => 'Apply moderation';

  @override
  String get adminidentityAndCompanyDocumentsAwaiting =>
      'Identity and company documents awaiting review.';

  @override
  String get adminsignedDocumentPreviews => 'Signed document previews';

  @override
  String get jobsmyApplications => 'My applications';

  @override
  String get jobsjobApplications => 'Job applications';

  @override
  String get jobsnoJobApplications => 'No job applications.';

  @override
  String get jobsprojectProposals => 'Project proposals';

  @override
  String get jobsnoProjectProposals => 'No project proposals.';

  @override
  String get jobsaboutThisOpportunity => 'About this opportunity';

  @override
  String get jobswithdrawApplication => 'Withdraw application';

  @override
  String get jobsapplyNow => 'Apply Now';

  @override
  String get jobsfilter => 'Filter';

  @override
  String get jobsworkMode => 'Work Mode';

  @override
  String get jobsreset => 'Reset';

  @override
  String get jobsapplyFilters => 'Apply Filters';

  @override
  String get jobsremoveFromSaved => 'Remove from saved';

  @override
  String get jobssavedOpportunities => 'Saved opportunities';

  @override
  String get jobssavedJobs => 'Saved jobs';

  @override
  String get jobsnoSavedJobs => 'No saved jobs.';

  @override
  String get jobssavedProjects => 'Saved projects';

  @override
  String get jobsnoSavedProjects => 'No saved projects.';

  @override
  String get paymentssecureCheckout => 'Secure checkout';

  @override
  String get paymentspaymentIsCompletedOnThe =>
      'Payment is completed on the provider page';

  @override
  String get paymentsopenCheckout => 'Open checkout';

  @override
  String get paymentscontinueToPayment => 'Continue to payment';

  @override
  String get paymentssponsorAJob => 'Sponsor a job';

  @override
  String get paymentspublishAJobFirstThen =>
      'Publish a job first, then you can sponsor it.';

  @override
  String get paymentsclosed => 'Closed';

  @override
  String get paymentspayments => 'Payments';

  @override
  String get paymentspaymentCenter => 'Payment center';

  @override
  String get paymentsbalancesSubscriptionsPayoutsAndReceipts =>
      'Balances, subscriptions, payouts and receipts from the server.';

  @override
  String get paymentspayoutMethods => 'Payout methods';

  @override
  String get paymentsaddPayoutMethod => 'Add payout method';

  @override
  String get paymentspayoutRequests => 'Payout requests';

  @override
  String get paymentsrequestPayout => 'Request payout';

  @override
  String get paymentsaddAPayoutMethodTo =>
      'Add a payout method to request a withdrawal.';

  @override
  String get paymentsbank => 'Bank';

  @override
  String get paymentswallet => 'Wallet';

  @override
  String get paymentsmakeThisTheDefaultMethod => 'Make this the default method';

  @override
  String get paymentsrequest => 'Request';

  @override
  String get paymentsfeatureAnOpenJobIn =>
      'Feature an open job in the feed. Sponsorship is purchased per job and activated after the provider confirms payment.';

  @override
  String get paymentstransactionHistory => 'Transaction history';

  @override
  String get profileeditProfile => 'Edit profile';

  @override
  String get profileuploadProfilePhoto => 'Upload profile photo';

  @override
  String get profilecreatePost => 'Create post';

  @override
  String get profileuploadPortfolioMedia => 'Upload portfolio media';

  @override
  String get profilemediaPortfolio => 'Media / Portfolio';

  @override
  String get profileuploadMedia => 'Upload media';

  @override
  String get profiledownloadFile => 'Download file';

  @override
  String get profileexclusiveHiringDashboardUnlimitedPosts =>
      'Exclusive hiring dashboard, unlimited posts and offers, candidate recommendations and full project team matching.';

  @override
  String get profilesubmittedForReviewPending =>
      'Submitted for review · Pending';

  @override
  String get profilesubmitForReview => 'Submit for review';

  @override
  String get profilecommercialRegistration => 'Commercial registration';

  @override
  String get profiletaxSupportingDocuments => 'Tax / supporting documents';

  @override
  String get profilebothCategoriesAreRequiredDocuments =>
      'Both categories are required. Documents are uploaded securely when you submit.';

  @override
  String get profilesubmitCompanyVerification => 'Submit company verification';

  @override
  String get settings100 => '1.0.0';

  @override
  String get settingsflutter => 'Flutter';

  @override
  String get feedprojectOpportunity => 'Project opportunity';

  @override
  String get adminAction => 'Action';

  @override
  String get adminDuration => 'Duration';

  @override
  String get adminUserId => 'User id';

  @override
  String get adminModerationAction => 'Moderation action';

  @override
  String get adminReasonStored => 'Reason (stored on the account)';

  @override
  String get adminReasonNoteAudit => 'Reason / note (audit record)';

  @override
  String get adminBanDurationDays => 'Ban duration in days (empty = permanent)';

  @override
  String get adminResolutionStatus => 'Resolution status';

  @override
  String get adminReviewNote => 'Review note';

  @override
  String get adminReviewNoteShared => 'Review note (shared with the account)';

  @override
  String get adminIdPhoto => 'ID photo';

  @override
  String get adminSelfie => 'Selfie';

  @override
  String get adminOutcome => 'Outcome';

  @override
  String get adminReleaseEgp => 'Release (EGP)';

  @override
  String get adminRefundEgp => 'Refund (EGP)';

  @override
  String get adminResolutionNoteAudit => 'Resolution note (audit record)';

  @override
  String get adminNewStatus => 'New status';

  @override
  String get adminProcessingNote => 'Processing note';

  @override
  String get adminResponse => 'Response';

  @override
  String get adminSendAnswerConfirm => 'Send this answer?';

  @override
  String get adminConsultationAnsweredNotice =>
      'The user is notified and the consultation becomes answered. Answers cannot be edited from this screen.';

  @override
  String get adminStatus => 'Status';

  @override
  String get paymentsAccountName => 'Account name';

  @override
  String get paymentsAccountNumber => 'Account number';

  @override
  String get paymentsLabel => 'Label';

  @override
  String get paymentsAmountEgp => 'Amount (EGP)';

  @override
  String get paymentsNote => 'Note';

  @override
  String get paymentsPayoutMethod => 'Payout method';

  @override
  String get paymentsType => 'Type';

  @override
  String get paymentsSponsoredJobAdvertisement => 'Sponsored job advertisement';

  @override
  String get sharedEgpHint => 'e.g. 5000';

  @override
  String get sharedUrlHint => 'https://…';

  @override
  String get onboardingAccountType => 'Account type';

  @override
  String get onboardingAddAnotherLink => 'Add another link';

  @override
  String get onboardingEgyptianUniversities => 'Egyptian universities';

  @override
  String get onboardingPhoneNumber => 'Phone number';

  @override
  String get onboardingRemoveDocument => 'Remove document';

  @override
  String get onboardingRemoveLink => 'Remove link';

  @override
  String get onboardingSelectCountry => 'Select country';

  @override
  String get onboardingSelectGovernorate => 'Select governorate';

  @override
  String get onboardingSelectMajor => 'Select major';

  @override
  String get onboardingSelectWebsite => 'Select website';

  @override
  String get onboardingWebsiteName => 'Website name';

  @override
  String get companyAddAnotherRole => 'Add another role';

  @override
  String get companyAddRole => 'Add role';

  @override
  String get companyAdvanceStage => 'Advance stage';

  @override
  String get companyContractTerms => 'Contract terms and responsibilities';

  @override
  String get companyContractTitle => 'Contract title';

  @override
  String get companyProjectBriefDeliverables =>
      'Project brief and required deliverables';

  @override
  String get companyProjectTitle => 'Project title';

  @override
  String get companyScopeDeliverables => 'Scope and deliverables';

  @override
  String get companyShareEgp => 'Share (EGP)';

  @override
  String get hiringAll => 'All';

  @override
  String get hiringGraphicDesign => 'Graphic design';

  @override
  String get hiringUiUxDesign => 'UI / UX design';

  @override
  String get hiringIllustration => 'Illustration';

  @override
  String get hiringMotionDesign => 'Motion design';

  @override
  String get hiringPhotography => 'Photography';

  @override
  String get hiringWriting => 'Writing';

  @override
  String get jobsApplyForThisJob => 'Apply for this job?';

  @override
  String get jobsSubmitProposal => 'Submit a proposal';

  @override
  String get workspaceRefresh => 'Refresh';

  @override
  String get workspaceNoteForClient => 'Note for the client (optional)';

  @override
  String get workspaceReason => 'Reason';

  @override
  String get workspaceRequestDeadlineExtension =>
      'Request a deadline extension';

  @override
  String get workspaceWhatHappened => 'What happened?';

  @override
  String get workspaceWhatShouldChange => 'What should change?';

  @override
  String get workspaceWhyMoreTime => 'Why is more time needed?';

  @override
  String get messagesSearchPeople => 'Search people';

  @override
  String get messagesWhatHappenedOptional => 'What happened? (optional)';

  @override
  String get feedSearchTheFeed => 'Search the feed';

  @override
  String get profileProjectTitle => 'Project title';

  @override
  String get profileWhatWouldYouLikeToShare => 'What would you like to share?';

  @override
  String get profileYourPost => 'Your post';

  @override
  String get profileShareExperienceOptional =>
      'Share your experience (optional)';

  @override
  String get profileWhatIsTheProblem => 'What is the problem?';

  @override
  String get notificationsUnregisterDevice => 'Unregister device';

  @override
  String get searchProfessionalsSkillsCompanies =>
      'Professionals, skills, companies, opportunities';

  @override
  String get opportunitySpecialty => 'Specialty';

  @override
  String get opportunityEmploymentType => 'Employment type';

  @override
  String get opportunitySalaryPeriod => 'Salary period';

  @override
  String get disputeWhatDoesFileShow => 'What does this file show? (optional)';

  @override
  String get workspaceRequestRevisionTitle => 'Request a revision';

  @override
  String onboardingLinksCount(int count) {
    return '$count/5';
  }

  @override
  String profileFileSizeKb(String size) {
    return '$size KB';
  }

  @override
  String get adminMessagesAccessNotice =>
      'Access to these messages is recorded in the moderation audit log with your admin id.';

  @override
  String adminMarkAlertConfirm(String status) {
    return 'Mark alert $status?';
  }

  @override
  String get adminReviewedDismissedNote =>
      'Your admin id is stored on the alert. Use reviewed when you acted on it and dismissed when it was a false positive.';

  @override
  String adminResolveDisputeConfirm(String outcome) {
    return 'Resolve dispute: $outcome?';
  }

  @override
  String jobsApplyConfirm(String title) {
    return 'You are about to apply for $title.';
  }

  @override
  String jobsTellApproach(String owner, String title) {
    return 'Tell $owner how you would approach $title.';
  }

  @override
  String profileUseQuery(String query) {
    return 'Use \"$query\"';
  }

  @override
  String get hiringTheOwner => 'the owner';

  @override
  String get jobsJobLabel => 'Job';

  @override
  String get jobsSearchHint => 'Title, skill, or company';

  @override
  String get jobsSaveJob => 'Save job';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRequired => 'Required';

  @override
  String get feedAddImage => 'Add image';

  @override
  String get consultResponseHint => 'Type your response...';

  @override
  String get consultCategory => 'Category';

  @override
  String get consultYourQuestion => 'Your question';

  @override
  String get messagesSearchMessages => 'Search messages';

  @override
  String get messagesWriteMessage => 'Write a message...';

  @override
  String get profileJobTitle => 'Job title';

  @override
  String pleaseEnterLabel(String label) {
    return 'Please enter $label';
  }

  @override
  String get writeReply => 'Write a reply...';

  @override
  String get sendReply => 'Send reply';

  @override
  String get onboardingLegalCompanyName => 'Legal company name';

  @override
  String get onboardingCompanyRegistrationNumber =>
      'Company registration number';

  @override
  String get onboardingOfficialBusinessEmail => 'Official business email';

  @override
  String get onboardingCompanyIndustry => 'Company industry';

  @override
  String get onboardingAboutCompany => 'About the company';

  @override
  String get onboardingCompanyWebsite => 'Company website';

  @override
  String get onboardingBioAboutMe => 'Bio / About me';

  @override
  String get onboardingExperience => 'Experience';

  @override
  String get opportunityProjectDescription => 'Project description';

  @override
  String get opportunityJobDescription => 'Job description';

  @override
  String get opportunityRequiredSkills => 'Required skills';

  @override
  String get opportunitySkillsHint => 'Figma, UI design';

  @override
  String get opportunityExpectedDeliverables => 'Expected deliverables';

  @override
  String get opportunityAdditionalRequirements => 'Additional requirements';

  @override
  String get opportunityExperienceLevel => 'Experience level';

  @override
  String get opportunityWorkLocation => 'Work location';

  @override
  String get opportunityApplicationRequirements => 'Application requirements';

  @override
  String get opportunityTotalProjectFeeRequired =>
      'Total project fee (EGP) · Required';

  @override
  String get opportunitySalaryRequired => 'Salary (EGP) · Required';

  @override
  String get workspaceProjectOpensOnOffer =>
      'A project opens here when an official offer is accepted.';

  @override
  String get paymentsPromoteJobRequiresVerified =>
      'A verified Hirer or active Business Suite Pro company account is required to promote a job.';

  @override
  String get companyActiveBusinessSuitePro => 'Active · Business Suite Pro';

  @override
  String get workspaceHirerNoteOptional =>
      'Add a note for the hirer (optional)';

  @override
  String get paymentsAgreedPriceEgp => 'Agreed price (EGP)';

  @override
  String get onboardingAllowCamera =>
      'Allow camera access to take the verification photo.';

  @override
  String get jobsApplicationSubmitted => 'Application submitted.';

  @override
  String get jobsApplicationWithdrawn => 'Application withdrawn.';

  @override
  String get adminApprovePayoutConfirm => 'Approve this payout?';

  @override
  String get adminApproveVerificationConfirm => 'Approve verification?';

  @override
  String get adminBanReportedAuthorConfirm => 'Ban the reported author?';

  @override
  String get adminBanUserConfirm => 'Ban this user?';

  @override
  String get messagesNoPaymentDetails =>
      'Bank, card or payment details are not allowed in messages.';

  @override
  String get paymentsCheckoutNewTab =>
      'Checkout opened in a new tab. Finish the payment with the provider.';

  @override
  String get paymentsCheckoutBrowser => 'Checkout opened in your browser.';

  @override
  String get profileChooseFileUnder2Mb => 'Choose a non-empty file under 2 MB.';

  @override
  String get paymentsChoosePublishedJob =>
      'Choose a published job before purchasing promotion.';

  @override
  String get authContinueToTerms => 'Continue to terms & conditions';

  @override
  String get workspaceContractsPayments => 'Contracts & payments';

  @override
  String get noticeCouldNotLoadApplications => 'Could not load applications.';

  @override
  String get noticeCouldNotLoadBlockedUsers => 'Could not load blocked users.';

  @override
  String get noticeCouldNotLoadConsultations => 'Could not load consultations.';

  @override
  String get noticeCouldNotLoadConversations => 'Could not load conversations.';

  @override
  String get noticeCouldNotLoadFreelancers => 'Could not load freelancers.';

  @override
  String get noticeCouldNotLoadJobs => 'Could not load jobs.';

  @override
  String get noticeCouldNotLoadMoreTransactions =>
      'Could not load more transactions.';

  @override
  String get noticeCouldNotLoadNotifications => 'Could not load notifications.';

  @override
  String get noticeCouldNotLoadProjects => 'Could not load projects.';

  @override
  String get noticeCouldNotLoadReceipts => 'Could not load receipts.';

  @override
  String get noticeCouldNotLoadSavedOpportunities =>
      'Could not load saved opportunities.';

  @override
  String get noticeCouldNotLoadSavedPosts => 'Could not load saved posts.';

  @override
  String get noticeCouldNotLoadSavedTalent => 'Could not load saved talent.';

  @override
  String get noticeCouldNotLoadSearchResults =>
      'Could not load search results.';

  @override
  String get noticeCouldNotLoadBusinessSuite =>
      'Could not load the Business Suite. Check your connection.';

  @override
  String get noticeCouldNotLoadConsultationDashboard =>
      'Could not load the consultation dashboard.';

  @override
  String get noticeCouldNotLoadConversation =>
      'Could not load this conversation.';

  @override
  String get noticeCouldNotLoadDispute =>
      'Could not load this dispute. Check your connection.';

  @override
  String get noticeCouldNotLoadProfile => 'Could not load this profile.';

  @override
  String get noticeCouldNotLoadProject =>
      'Could not load this project. Check your connection.';

  @override
  String get noticeCouldNotLoadYourApplications =>
      'Could not load your applications.';

  @override
  String get noticeCouldNotLoadYourDevices => 'Could not load your devices.';

  @override
  String get noticeCouldNotLoadYourJobs => 'Could not load your jobs.';

  @override
  String get noticeCouldNotLoadYourOpportunities =>
      'Could not load your opportunities.';

  @override
  String get noticeCouldNotLoadYourPayments =>
      'Could not load your payments. Check your connection.';

  @override
  String get noticeCouldNotLoadTeamContracts =>
      'Could not load your team contracts. Check your connection.';

  @override
  String get noticeCouldNotLoadWorkspace =>
      'Could not load your workspace. Check your connection.';

  @override
  String get noticeCouldNotOpenMediaPicker =>
      'Could not open the media picker. Try again.';

  @override
  String get noticeCouldNotRepost => 'Could not repost.';

  @override
  String get noticeCouldNotSaveFile => 'Could not save the file.';

  @override
  String get noticeCouldNotSaveOpportunity =>
      'Could not save the opportunity. Try again.';

  @override
  String get noticeCouldNotSavePost => 'Could not save the post.';

  @override
  String get noticeSavedLocally =>
      'Could not save to the server. Changes kept locally.';

  @override
  String get noticeCouldNotSearchPeople => 'Could not search people.';

  @override
  String get noticeCouldNotSubmitVerification =>
      'Could not submit verification.';

  @override
  String get noticeCouldNotUpdateLike => 'Could not update the like.';

  @override
  String get messagesCreateConversationFrom =>
      'Create one from a talent profile, a message, or the hiring page.';

  @override
  String get workspaceDeliverableApproved => 'Deliverable approved.';

  @override
  String get workspaceDeliverableSubmitted =>
      'Deliverable submitted for review.';

  @override
  String get hireDiscoverCreatives =>
      'Discover creatives you might want to work with.';

  @override
  String get workspaceDisputeOpenedFrozen =>
      'Dispute opened. Workspace actions are frozen.';

  @override
  String get paymentsEnterPositiveAmount => 'Enter a positive amount.';

  @override
  String get profileEnterProjectTitleAttachment =>
      'Enter a project title and select an attachment.';

  @override
  String get paymentsEnterValidPrice => 'Enter a valid price.';

  @override
  String get adminEnterUserId => 'Enter the user id.';

  @override
  String get workspaceEscrowEmpty =>
      'Escrow funding and receipts appear once you have an active project.';

  @override
  String get workspaceEvidenceAdded => 'Evidence added.';

  @override
  String get companyExpirationRenewal => 'Expiration / renewal: —';

  @override
  String get hireExploreSpecialists =>
      'Explore creative specialists and find the perfect match.';

  @override
  String get workspaceExtensionRequested => 'Extension requested.';

  @override
  String get messagesNoExternalContacts =>
      'External contact details are not allowed in messages.';

  @override
  String get paymentsFreelancerNet => 'Freelancer net earnings (94%)';

  @override
  String get consultGetGuidance => 'Get guidance from the Workfolio team.';

  @override
  String get profileImageUploadNotConnected =>
      'Image upload is not connected yet.';

  @override
  String get feedInterestedCheck => 'Interested ✓';

  @override
  String get messagesKeepChatsPrivate =>
      'Keep chats private: do not share contact, phone or bank details.';

  @override
  String get companyLegalVerificationBeforePayment =>
      'Legal company verification must be approved before payment.';

  @override
  String get commonLinkCopied => 'Link copied.';

  @override
  String get companyLockedLegalApproval => 'Locked · legal approval required';

  @override
  String get onboardingMajorFieldOfStudy => 'Major / field of study';

  @override
  String get companyRecruitmentDescription =>
      'Manage recruitment, discover candidates and assemble project teams.';

  @override
  String get adminMarkPayoutPaidConfirm => 'Mark payout as paid?';

  @override
  String get messagesUnavailableConversation =>
      'Messaging is unavailable for this conversation.';

  @override
  String get paymentsNoCheckoutLink => 'No checkout link returned.';

  @override
  String get consultNoConsultationsFilter => 'No consultations in this filter.';

  @override
  String get adminNoDisputesFilter => 'No disputes in this filter.';

  @override
  String get adminNoFeedbackFilter => 'No feedback in this filter.';

  @override
  String get profileNoFilesUploaded => 'No files uploaded yet.';

  @override
  String get jobsNoJobsFound => 'No jobs found.';

  @override
  String get adminNoPayoutRequestsFilter =>
      'No payout requests in this filter.';

  @override
  String get profileNoPhotosUploaded => 'No photos uploaded yet.';

  @override
  String get adminNoReportsFilter => 'No reports in this filter.';

  @override
  String get adminNoSafetyAlertsFilter => 'No safety alerts in this filter.';

  @override
  String get adminNoVerificationRequestsFilter =>
      'No verification requests in this filter.';

  @override
  String get workspaceOfferAccepted =>
      'Offer accepted. The project workspace is open.';

  @override
  String get workspaceOfferDeclined => 'Offer declined.';

  @override
  String get workspaceOfferSent => 'Offer sent.';

  @override
  String get workspaceOfferWithdrawn => 'Offer withdrawn.';

  @override
  String get companyOnlyCompanyAccountsSubscribe =>
      'Only company accounts can subscribe to Business Suite Pro.';

  @override
  String get workspaceOpenDisputeHint =>
      'Open a dispute from an active project when a delivery or payment is contested.';

  @override
  String get workspaceOpenEscrowHint =>
      'Open escrow from a project workspace Payments tab.';

  @override
  String get messagesOpenToStart => 'Open Messages to start a chat.';

  @override
  String get paymentsPayoutMethodAdded => 'Payout method added.';

  @override
  String get paymentsPayoutMethodRemoved => 'Payout method removed.';

  @override
  String get paymentsPayoutRequested => 'Payout requested.';

  @override
  String get profilePhotoTooLarge =>
      'Photo exceeds the 2 MB local storage limit.';

  @override
  String get profilePhotoPreviewOnly =>
      'Photo preview saved for this session. Secure upload is not connected.';

  @override
  String get profilePortfolioAdded => 'Portfolio work added.';

  @override
  String get hirePostProjectDescription =>
      'Post your project, explore creative specialists and find the perfect match.';

  @override
  String get profileAndPortfolio => 'Profile & portfolio';

  @override
  String get profileDetailsCopied => 'Profile details copied to clipboard.';

  @override
  String get profileUpdated => 'Profile updated successfully.';

  @override
  String get jobsProposalSent => 'Proposal sent.';

  @override
  String get jobsProposalsAppearHere =>
      'Proposals you send to project listings appear here with their status.';

  @override
  String get workspacePublishing => 'Publishing…';

  @override
  String get consultReadAndRespond =>
      'Read the question and submit a response below.';

  @override
  String get adminRejectPayoutConfirm => 'Reject this payout?';

  @override
  String get adminRejectVerificationConfirm => 'Reject verification?';

  @override
  String get adminResolveReportConfirm => 'Resolve this report?';

  @override
  String get consultReviewQuestions => 'Review questions and send a response.';

  @override
  String get workspaceRevisionRequested => 'Revision requested.';

  @override
  String get messagesSafetyAlertRecorded =>
      'Safety alert recorded in this conversation.';

  @override
  String get commonSaving => 'Saving…';

  @override
  String get workspaceSelectDeadlineContinue =>
      'Select a deadline before continuing.';

  @override
  String get workspaceSelectDeadlinePublish =>
      'Select a deadline before publishing.';

  @override
  String get feedShareUpdatePlaceholder => 'Share an update or a project...';

  @override
  String get adminTakeDownContentConfirm => 'Take down the reported content?';

  @override
  String get onboardingTaxRegistrationDocs =>
      'Tax registration / supporting legal documentation';

  @override
  String get workspaceTeamContractAccepted => 'Team contract accepted.';

  @override
  String get workspaceTeamContractCancelled => 'Team contract cancelled.';

  @override
  String get workspaceTeamContractCreated => 'Team contract created.';

  @override
  String get workspaceTeamContractDeclined => 'Team contract declined.';

  @override
  String get workspaceTeamContractSent => 'Team contract sent.';

  @override
  String get workspaceTeamRequestSent => 'Team request sent.';

  @override
  String get paymentsAmountExceedsBalance =>
      'The amount exceeds your available balance.';

  @override
  String get adminBanLifted =>
      'The ban is lifted and the user can sign in again.';

  @override
  String get adminReasonStoredOnAccount =>
      'The reason is stored on the account.';

  @override
  String get adminReportedContentRemoved =>
      'The reported content is soft-deleted and disappears from the app.';

  @override
  String get consultTeamNotAnswered => 'The team has not answered yet.';

  @override
  String get messagesConversationBlocked =>
      'This conversation is unavailable because one of you blocked the other.';

  @override
  String get messagesConversationReported => 'This conversation was reported.';

  @override
  String get adminDecisionRecorded =>
      'This decision is recorded against your admin account.';

  @override
  String get paymentsCannotOpenLink =>
      'This device cannot open links automatically. Copy the checkout link below.';

  @override
  String get messagesRejectedBySafety =>
      'This message was rejected by Workfolio safety checks.';

  @override
  String get adminPayoutIrreversible =>
      'This records the payment in the ledger and notifies the freelancer. It cannot be undone.';

  @override
  String get adminUnbanUserConfirm => 'Unban this user?';

  @override
  String get adminUserNotBanned => 'User is not banned.';

  @override
  String get profileVerificationSubmittedPending =>
      'Verification submitted. Your status is Pending.';

  @override
  String get paymentsCommission => 'Workfolio commission (6%)';

  @override
  String get adminNoPermission =>
      'You do not have permission to view admin screens or data.';

  @override
  String get settingsNoBlockedUsers => 'You have not blocked anyone.';

  @override
  String get workspaceNoPublishedJobs => 'You have not published any jobs yet.';

  @override
  String get workspaceNoPublishedProjects =>
      'You have not published any projects yet.';

  @override
  String get companySubscriptionAlreadyActive =>
      'Your Business Suite Pro subscription is already active.';

  @override
  String get feedPostPublished => 'Your post was published!';

  @override
  String get authSessionExpired => 'Your session expired. Sign in again.';

  @override
  String get workspaceWeeklyOfferLimit =>
      'Your weekly offer limit has been reached.';

  @override
  String get adminAccessRestrictedFull =>
      'This area is restricted to platform administrators. You do not have permission to view admin screens or data.';

  @override
  String adminAccessRequired403(String message) {
    return 'Admin access required (403): $message';
  }

  @override
  String adminSuspendUserDays(int days) {
    return 'Suspend this user for $days days?';
  }

  @override
  String get adminBanMessagePermanent =>
      'The user is signed out of app access until an admin unbans them. The reason is stored on the account.';

  @override
  String get adminBanMessageDays =>
      'The user is signed out of app access until the suspension expires. The reason is stored on the account.';

  @override
  String get adminBanLabel => 'Ban';

  @override
  String get adminSuspendLabel => 'Suspend';

  @override
  String deadlineLabel(String date) {
    return 'Deadline: $date';
  }

  @override
  String availableAmount(String amount) {
    return 'Available: $amount';
  }

  @override
  String totalProjectFee(String amount) {
    return 'Total project fee: $amount';
  }

  @override
  String commissionAmount(String amount) {
    return 'Workfolio commission (6%): $amount';
  }

  @override
  String freelancerNetEarnings(String amount) {
    return 'Freelancer net earnings (94%): $amount';
  }

  @override
  String netFreelancerEarnings(String amount) {
    return 'Net freelancer earnings (94%): $amount';
  }

  @override
  String perYear(String amount) {
    return '$amount / year';
  }

  @override
  String foundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count found',
      one: '$count found',
      zero: 'Nothing found',
    );
    return '$_temp0';
  }

  @override
  String briefsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count briefs',
      one: '$count brief',
    );
    return '$_temp0';
  }

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String hoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String minutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String showingFreelancersIn(String specialty) {
    return 'Showing freelancers in $specialty.';
  }

  @override
  String noRecommendedFreelancersIn(String specialty) {
    return 'There are no recommended freelancers in $specialty right now.';
  }

  @override
  String websiteNumber(int number) {
    return 'Website $number';
  }

  @override
  String get timeJustNow => 'now';

  @override
  String get enumUnknown => 'Unknown';

  @override
  String get enumUnverified => 'Unverified';

  @override
  String get enumPending => 'Pending';

  @override
  String get enumVerified => 'Verified';

  @override
  String get enumRejected => 'Rejected';

  @override
  String get enumUser => 'User';

  @override
  String get enumOrganization => 'Organization';

  @override
  String get enumApproved => 'Approved';

  @override
  String get enumText => 'Text';

  @override
  String get enumProject => 'Project';

  @override
  String get enumRepost => 'Repost';

  @override
  String get enumLike => 'Like';

  @override
  String get enumLove => 'Love';

  @override
  String get enumAppreciate => 'Appreciate';

  @override
  String get enumLaugh => 'Laugh';

  @override
  String get enumPost => 'Post';

  @override
  String get enumComment => 'Comment';

  @override
  String get enumConversation => 'Conversation';

  @override
  String get enumOpen => 'Open';

  @override
  String get enumReviewed => 'Reviewed';

  @override
  String get enumDismissed => 'Dismissed';

  @override
  String get enumExternalContact => 'External contact';

  @override
  String get enumPaymentDetails => 'Payment details';

  @override
  String get enumUserReport => 'User report';

  @override
  String get enumOffer => 'Offer';

  @override
  String get enumSystem => 'System';

  @override
  String get enumFollow => 'Follow';

  @override
  String get enumCommentReply => 'Comment reply';

  @override
  String get enumCommentReaction => 'Comment reaction';

  @override
  String get enumJobApplication => 'Job application';

  @override
  String get enumProjectApplication => 'Project application';

  @override
  String get enumApplicationUpdate => 'Application update';

  @override
  String get enumProjectInterest => 'Project interest';

  @override
  String get enumMessage => 'Message';

  @override
  String get enumVerification => 'Verification';

  @override
  String get enumConsultation => 'Consultation';

  @override
  String get enumIos => 'iOS';

  @override
  String get enumAndroid => 'Android';

  @override
  String get enumWeb => 'Web';

  @override
  String get enumRemote => 'Remote';

  @override
  String get enumOnsite => 'Onsite';

  @override
  String get enumHybrid => 'Hybrid';

  @override
  String get enumFullTime => 'Full time';

  @override
  String get enumPartTime => 'Part time';

  @override
  String get enumFreelance => 'Freelance';

  @override
  String get enumContract => 'Contract';

  @override
  String get enumClosed => 'Closed';

  @override
  String get enumSubmitted => 'Submitted';

  @override
  String get enumReviewing => 'Reviewing';

  @override
  String get enumAccepted => 'Accepted';

  @override
  String get enumWithdrawn => 'Withdrawn';

  @override
  String get enumInProgress => 'In progress';

  @override
  String get enumApplications => 'Applications';

  @override
  String get enumShortlisted => 'Shortlisted';

  @override
  String get enumInterviews => 'Interviews';

  @override
  String get enumOffers => 'Offers';

  @override
  String get enumHired => 'Hired';

  @override
  String get enumMatched => 'Matched';

  @override
  String get enumContracted => 'Contracted';

  @override
  String get enumDraft => 'Draft';

  @override
  String get enumSent => 'Sent';

  @override
  String get enumDeclined => 'Declined';

  @override
  String get enumCancelled => 'Cancelled';

  @override
  String get enumInvited => 'Invited';

  @override
  String get enumUnfunded => 'Unfunded';

  @override
  String get enumHeld => 'Held';

  @override
  String get enumReleased => 'Released';

  @override
  String get enumRefunded => 'Refunded';

  @override
  String get enumPartiallyRefunded => 'Partially refunded';

  @override
  String get enumActive => 'Active';

  @override
  String get enumRevisionRequested => 'Revision requested';

  @override
  String get enumCompleted => 'Completed';

  @override
  String get enumDisputed => 'Disputed';

  @override
  String get enumResolvedRelease => 'Resolved: release';

  @override
  String get enumResolvedRefund => 'Resolved: refund';

  @override
  String get enumResolvedPartial => 'Resolved: partial';

  @override
  String get enumProjectEscrow => 'Project escrow';

  @override
  String get enumCompanySubscription => 'Company subscription';

  @override
  String get enumSponsoredJob => 'Sponsored job';

  @override
  String get enumRequiresAction => 'Requires action';

  @override
  String get enumSucceeded => 'Succeeded';

  @override
  String get enumFailed => 'Failed';

  @override
  String get enumExpired => 'Expired';

  @override
  String get enumReceived => 'Received';

  @override
  String get enumProcessed => 'Processed';

  @override
  String get enumEscrowIn => 'Escrow deposit';

  @override
  String get enumCommission => 'Commission';

  @override
  String get enumFreelancerCredit => 'Freelancer credit';

  @override
  String get enumClientRefund => 'Client refund';

  @override
  String get enumPayoutPaid => 'Payout paid';

  @override
  String get enumSubscription => 'Subscription';

  @override
  String get enumSponsoredAd => 'Sponsored ad';

  @override
  String get enumBank => 'Bank';

  @override
  String get enumWallet => 'Wallet';

  @override
  String get enumPaid => 'Paid';

  @override
  String get enumPendingPayment => 'Pending payment';

  @override
  String get enumCareerGuidance => 'Career guidance';

  @override
  String get enumContractsPayments => 'Contracts and payments';

  @override
  String get enumProfilePortfolio => 'Profile and portfolio';

  @override
  String get enumPlatformSupport => 'Platform support';

  @override
  String get enumOther => 'Other';

  @override
  String get enumAnswered => 'Answered';

  @override
  String get enumSuggestion => 'Suggestion';

  @override
  String get enumBug => 'Bug';

  @override
  String get enumTriaged => 'Triaged';

  @override
  String get enumResolved => 'Resolved';

  @override
  String get enumIndividualTerms => 'Individual terms';

  @override
  String get enumPrivacyPolicy => 'Privacy policy';

  @override
  String get enumCompanyTerms => 'Company terms';

  @override
  String get enumOwner => 'Owner';

  @override
  String get enumAdmin => 'Admin';

  @override
  String get enumMember => 'Member';

  @override
  String get enumClient => 'Client';

  @override
  String get enumFreelancer => 'Freelancer';

  @override
  String get enumParticipant => 'Participant';

  @override
  String get enumArbiter => 'Arbiter';

  @override
  String get enumViewer => 'Viewer';

  @override
  String get enumBlocked => 'Blocked';

  @override
  String get enumMuted => 'Muted';

  @override
  String get enumBanned => 'Banned';

  @override
  String get enumSuspended => 'Suspended';

  @override
  String get enumPaused => 'Paused';

  @override
  String get enumTrialing => 'Trialing';

  @override
  String get enumPastDue => 'Past due';

  @override
  String get enumOverdue => 'Overdue';

  @override
  String get enumQueued => 'Queued';

  @override
  String get enumEscalated => 'Escalated';

  @override
  String get enumExpiring => 'Expiring';

  @override
  String get enumUnpaid => 'Unpaid';

  @override
  String get enumProcessing => 'Processing';

  @override
  String get enumCanceled => 'Canceled';

  @override
  String get enumWarning => 'Warning';

  @override
  String get enumError => 'Error';

  @override
  String get enumInfo => 'Info';

  @override
  String get enumLow => 'Low';

  @override
  String get enumMedium => 'Medium';

  @override
  String get enumHigh => 'High';

  @override
  String get enumCritical => 'Critical';

  @override
  String get enumRead => 'Read';

  @override
  String get enumUnread => 'Unread';

  @override
  String workspaceParties(String client, String freelancer) {
    return '$client (client) · $freelancer (freelancer)';
  }

  @override
  String workspaceContractSummary(
    String contract,
    String commission,
    String net,
  ) {
    return 'Contract $contract · Commission $commission · Net $net';
  }

  @override
  String workspacePaymentStatus(String status) {
    return 'Payment: $status';
  }

  @override
  String workspaceYourRole(String role) {
    return 'You are the $role';
  }

  @override
  String workspaceSubmittedOn(String date) {
    return 'Submitted $date';
  }

  @override
  String workspaceReviewNote(String note) {
    return 'Review note: $note';
  }

  @override
  String workspaceProposedDeadline(String date) {
    return 'Proposed $date';
  }

  @override
  String workspacePaymentAmountStatus(String amount, String status) {
    return '$amount · Payment $status';
  }

  @override
  String workspaceOfferParties(String sender, String recipient) {
    return '$sender → $recipient';
  }

  @override
  String workspaceOfferAmountSummary(
    String amount,
    String commission,
    String net,
  ) {
    return '$amount · Commission $commission · Net $net';
  }

  @override
  String workspacePaymentsMeta(
    String amount,
    String client,
    String freelancer,
  ) {
    return '$amount · $client · $freelancer';
  }

  @override
  String workspaceClientFreelancer(String client, String freelancer) {
    return '$client · $freelancer';
  }

  @override
  String workspaceOfferDialogCreateTitle(String name) {
    return 'Official offer · $name';
  }

  @override
  String workspaceOfferDialogEditTitle(String name) {
    return 'Edit offer · $name';
  }

  @override
  String get workspaceProjectProposal => 'Project proposal';

  @override
  String get workspaceDisputeTitle => 'Workspace dispute';

  @override
  String disputeViewerRole(String role) {
    return 'Viewer role: $role';
  }

  @override
  String disputeWorkspaceMeta(String title, String amount) {
    return 'Workspace: $title · $amount';
  }

  @override
  String disputeEvidenceFile(String name) {
    return 'File: $name';
  }

  @override
  String get commonSender => 'Sender';

  @override
  String get commonRecipient => 'Recipient';

  @override
  String get commonCompany => 'Company';

  @override
  String get commonTeamMember => 'Team member';

  @override
  String get commonApplicant => 'Applicant';

  @override
  String get commonCreative => 'Creative';

  @override
  String get commonJob => 'Job';

  @override
  String get commonTeamRequest => 'Team request';

  @override
  String get commonUser => 'User';

  @override
  String get workspaceTeamContractTitle => 'Team contract';

  @override
  String workspaceMyResponse(String label) {
    return 'My response: $label';
  }

  @override
  String workspaceRoleAmount(String role, String amount) {
    return '$role · $amount';
  }

  @override
  String metaPair(String first, String second) {
    return '$first · $second';
  }

  @override
  String metaTriple(String first, String second, String third) {
    return '$first · $second · $third';
  }

  @override
  String get companyDashboard => 'Company dashboard';

  @override
  String companyDashboardNamed(String name) {
    return '$name dashboard';
  }

  @override
  String companyMemberViewDescription(String role) {
    return 'Company $role view: read the pipeline and recommended talent. Only owners and admins can manage it.';
  }

  @override
  String companyMoveToStage(String stage) {
    return 'Move to $stage';
  }

  @override
  String companyRecommendationStats(String rating, int reviews, int projects) {
    String _temp0 = intl.Intl.pluralLogic(
      reviews,
      locale: localeName,
      other: '$reviews reviews',
      one: '1 review',
      zero: 'no reviews',
    );
    String _temp1 = intl.Intl.pluralLogic(
      projects,
      locale: localeName,
      other: '$projects projects',
      one: '1 project',
      zero: 'no projects',
    );
    return '$rating · $_temp0 · $_temp1';
  }

  @override
  String get companyNewTalent => 'New';

  @override
  String companyTotalContractValue(String amount) {
    return 'Total contract value: $amount';
  }

  @override
  String adminVerificationMeta(String type, String id, String date) {
    return '$type · $id · submitted $date';
  }

  @override
  String adminReviewNoteValue(String note) {
    return 'Review note: $note';
  }

  @override
  String adminVerificationApproveMessage(String name) {
    return 'This grants verified status to $name. The decision is recorded and the account is notified.';
  }

  @override
  String adminVerificationRejectMessage(String name) {
    return 'This marks $name as rejected. Add a note so the account knows what to fix.';
  }

  @override
  String adminAnswerValue(String answer) {
    return 'Answer: $answer';
  }

  @override
  String adminExistingAnswer(String answer) {
    return 'Existing answer: $answer';
  }

  @override
  String adminReportTitle(String type) {
    return '$type report';
  }

  @override
  String adminReportTarget(String id, String date) {
    return 'Target $id · reported $date';
  }

  @override
  String adminPreviousAction(String action) {
    return 'Previous action: $action';
  }

  @override
  String get adminReportedAuthorBannedPermanently =>
      'The reported author is banned permanently. The reason is stored on the account.';

  @override
  String adminReportedAuthorBannedDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'The reported author is banned for $_temp0. The reason is stored on the account.';
  }

  @override
  String adminSafetyMeta(String sender, String reporter, String date) {
    return 'Sender $sender · reporter $reporter · $date';
  }

  @override
  String adminQuotedExcerpt(String excerpt) {
    return '“$excerpt”';
  }

  @override
  String adminSenderId(String id) {
    return 'Sender $id';
  }

  @override
  String adminMessageKind(String kind) {
    return '($kind)';
  }

  @override
  String adminPayoutMeta(String amount, String method, String date) {
    return '$amount · method $method · $date';
  }

  @override
  String adminDisputeMeta(String reason, String date) {
    return '$reason · opened $date';
  }

  @override
  String adminDisputeAmounts(String release, String refund) {
    return 'Release $release · Refund $refund';
  }

  @override
  String adminDisputeAmountsMustMatch(String amount) {
    return 'Both amounts must be positive and add up to $amount.';
  }

  @override
  String adminDisputeReleaseMessage(String amount) {
    return 'The freelancer receives $amount. The workspace is marked completed.';
  }

  @override
  String adminDisputeRefundMessage(String amount) {
    return 'The client is refunded $amount. The workspace is cancelled.';
  }

  @override
  String adminDisputePartialMessage(String release, String refund) {
    return 'Release $release and refund $refund. The workspace is marked completed.';
  }

  @override
  String adminWorkspaceAmount(String amount) {
    return 'Workspace amount $amount';
  }

  @override
  String adminUserBannedReason(String reason) {
    return 'User banned: $reason';
  }

  @override
  String adminBanExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get adminDocumentLabel => 'Document';

  @override
  String get commonGuest => 'Guest';

  @override
  String get commonFeedback => 'Feedback';

  @override
  String adminReportWillBeMarked(String status) {
    return 'The report will be marked $status.';
  }

  @override
  String adminParticipantsNames(String names) {
    return 'Participants: $names';
  }

  @override
  String get commonNone => 'None';

  @override
  String adminPayoutMovesTo(String status) {
    return 'The request moves to $status and the freelancer is notified.';
  }

  @override
  String get adminRecordResolution => 'Record resolution';

  @override
  String get feedPostSaved => 'Post saved';

  @override
  String get feedPostUnsaved => 'Post removed from saved';

  @override
  String get feedPostCopied => 'Post copied';

  @override
  String get feedReportSubmitted => 'Report submitted for review';

  @override
  String feedSharePostText(String author, String body) {
    return '$author on Workfolio: $body';
  }

  @override
  String get feedInterestRemoved => 'Interest removed';

  @override
  String get feedInterestExpressed => 'You expressed interest in this project';

  @override
  String feedRepostedBy(String author) {
    return 'Reposted $author';
  }

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name 👋';
  }

  @override
  String get adminDashboard => 'Dashboard';

  @override
  String consultResponseDate(String date) {
    return 'Response date · $date';
  }

  @override
  String jobsInterestedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interested',
      one: '1 interested',
      zero: 'No interested',
    );
    return '$_temp0';
  }

  @override
  String jobsRequiredSkills(String skills) {
    return 'Required skills: $skills';
  }

  @override
  String jobsDeliverablesValue(String value) {
    return 'Deliverables: $value';
  }

  @override
  String jobsExperienceValue(String value) {
    return 'Experience: $value';
  }

  @override
  String jobsApplicationStatus(String status) {
    return 'Application status: $status';
  }

  @override
  String get jobsSponsored => 'Sponsored';

  @override
  String jobsSponsoredUntil(String date) {
    return 'Sponsored until $date';
  }

  @override
  String jobsSponsorshipExpired(String date) {
    return 'Sponsorship expired $date';
  }

  @override
  String get jobsNotSponsored => 'Not sponsored';

  @override
  String get commonHirer => 'Hirer';

  @override
  String paymentsSummaryMeta(String currency, String percent) {
    return 'Currency $currency · Commission $percent%';
  }

  @override
  String paymentsActiveUntil(String date) {
    return 'Active until $date';
  }

  @override
  String get paymentsActiveUntilServerTermEnd =>
      'Active until the server term end';

  @override
  String get paymentsNotSubscribed => 'Not subscribed';

  @override
  String paymentsStatus(String status) {
    return 'Status: $status';
  }

  @override
  String paymentsPayoutMethodTitle(String type) {
    return '$type account';
  }

  @override
  String paymentsPayoutMethodMasked(String last4) {
    return '•••• $last4';
  }

  @override
  String get paymentsPayoutMethodDefault => 'Default';

  @override
  String get paymentsEarningsOverview => 'Earnings overview';

  @override
  String get paymentsSpendingOverview => 'Spending overview';

  @override
  String paymentsPayoutMethodSummary(String type, String last4) {
    return '$type •••• $last4';
  }

  @override
  String get enumCompany => 'Company';

  @override
  String get enumHirer => 'Hirer';

  @override
  String get enumIndividual => 'Individual';

  @override
  String profileAccountType(String type) {
    return 'Account type: $type';
  }

  @override
  String profileCategories(String categories) {
    return 'Categories: $categories';
  }

  @override
  String profileHiringFor(String preference) {
    return 'Hiring for: $preference';
  }

  @override
  String get profileVerificationRejected => 'Rejected';

  @override
  String profileVerificationRejectedWithNote(String note) {
    return 'Rejected: $note';
  }

  @override
  String profileLegalFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count legal files selected.',
      one: '1 legal file selected.',
      zero: 'No legal files selected.',
    );
    return '$_temp0';
  }

  @override
  String profileAwaitingPaymentStatus(String status) {
    return 'Awaiting payment · $status';
  }

  @override
  String profileSubscriptionStart(String date) {
    return 'Subscription start: $date';
  }

  @override
  String profileSubscriptionRenewal(String date) {
    return 'Expiration / renewal: $date';
  }

  @override
  String profileRepostedPost(String author) {
    return 'Reposted $author’s post';
  }

  @override
  String get profilePinToProfile => 'Pin to profile';

  @override
  String get profileUnpin => 'Unpin';

  @override
  String profileTools(String tools) {
    return 'Tools: $tools';
  }

  @override
  String timeShortMinutes(int count) {
    return '${count}m';
  }

  @override
  String timeShortHours(int count) {
    return '${count}h';
  }

  @override
  String timeShortDays(int count) {
    return '${count}d';
  }

  @override
  String messagesMessageBlocked(String reason) {
    return 'Message blocked. $reason';
  }

  @override
  String messagesReportReference(String id) {
    return 'Report submitted to Workfolio. Reference $id.';
  }

  @override
  String workspaceOffersRemaining(int remaining, int limit) {
    return '$remaining of $limit offers remaining this week';
  }

  @override
  String workspaceOffersRemainingUsed(int remaining, int limit, int used) {
    return '$remaining of $limit offers remaining this week ($used used)';
  }

  @override
  String termsVersions(String terms, String privacy) {
    return 'Terms version $terms · Privacy version $privacy';
  }

  @override
  String termsVersion(String version) {
    return 'Version $version';
  }

  @override
  String termsSectionNumber(int number, String title) {
    return '$number. $title';
  }

  @override
  String companyCurrentTermEnds(String date, String status) {
    return 'Current term ends $date · $status';
  }

  @override
  String get talentNoReviewsYet => 'No reviews yet';

  @override
  String talentReviewSummary(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$rating · $_temp0';
  }

  @override
  String get commonBlock => 'Block';

  @override
  String get commonUnblock => 'Unblock';

  @override
  String get onboardingSkipForNow => 'Skip for now';

  @override
  String get commonUntitled => 'Untitled';

  @override
  String commonLabelValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String jobsDeadlineShort(String date) {
    return 'Deadline $date';
  }

  @override
  String companyApplicationsTitle(String title) {
    return 'Applications · $title';
  }

  @override
  String get commonDevice => 'Device';

  @override
  String get profileSharePortfolioHeader => 'Portfolio:';

  @override
  String profileShareProjectLine(String title) {
    return '• $title';
  }

  @override
  String get profileShareFooter => 'Shared from Workfolio.';

  @override
  String get profileExperience => 'Experience';

  @override
  String get profileEducation => 'Education';

  @override
  String get profileLinks => 'Professional links';

  @override
  String get commonReview => 'Review';

  @override
  String get commonAccept => 'Accept';

  @override
  String get commonReject => 'Reject';

  @override
  String get profileWebsiteUrl => 'Website URL';

  @override
  String profileNamedUrl(String name) {
    return '$name URL';
  }
}
