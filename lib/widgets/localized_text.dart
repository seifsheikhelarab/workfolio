import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

export '../l10n/app_localizations.dart';

/// Convenience accessors for the generated localization resources.
extension AppLocalizationsContext on BuildContext {
  /// The generated localizations, or null when the widget tree has no
  /// [AppLocalizations] delegate (unit tests, isolated widgets).
  AppLocalizations? get l10nOrNull => AppLocalizations.of(this);

  /// The generated localizations. Only use where the delegate is guaranteed,
  /// such as screens mounted under `MaterialApp`.
  AppLocalizations get l10n => l10nOrNull!;
}

/// Translates an English source string through the generated ARB resources.
///
/// Existing call sites pass English literals (`AppText('Settings')`). Migrated
/// strings are looked up here and rendered from [AppLocalizations]; anything
/// not migrated yet falls back to the English [value], so unmigrated screens
/// stay usable while they are moved over. Prefer `context.l10n.<getter>`
/// directly in new code.
String appString(BuildContext context, String value) {
  final l10n = context.l10nOrNull;
  if (l10n == null) return value;
  final message = _messages[value];
  if (message != null) return message(l10n);
  return _dynamicMessage(l10n, value) ?? value;
}

String? _dynamicMessage(AppLocalizations l10n, String value) {
  final unread = RegExp(r'^Notifications, (\d+) unread$').firstMatch(value);
  if (unread != null) return l10n.navNotificationsUnread(int.parse(unread[1]!));
  final skills = RegExp(r'^Select skills \((\d+)\)$').firstMatch(value);
  if (skills != null) return l10n.selectSkillsCount(int.parse(skills[1]!));
  final comments = RegExp(r'^(\d+) comments$').firstMatch(value);
  if (comments != null) return l10n.commentsCount(int.parse(comments[1]!));
  final replying = RegExp(r'^Replying to (.+)$').firstMatch(value);
  if (replying != null) return l10n.replyingTo(replying[1]!);
  return null;
}

/// English source string to generated message.
///
/// This is the migration layer for call sites that still pass literals. Add an
/// entry here (and the ARB message) when moving a string over; delete the
/// entry when the call site uses `context.l10n` directly.
final Map<String, String Function(AppLocalizations)> _messages = {
  "Feed": (l) => l.navFeed,
  "Home": (l) => l.navHome,
  "Jobs": (l) => l.navJobs,
  "Hire": (l) => l.navHire,
  "Hire talent": (l) => l.navHireTalent,
  "Messages": (l) => l.navMessages,
  "Consult": (l) => l.navConsult,
  "Consultations": (l) => l.navConsultations,
  "Search": (l) => l.navSearch,
  "Settings": (l) => l.navSettings,
  "Business Suite": (l) => l.navBusinessSuite,
  "Business Suite Pro": (l) => l.navBusinessSuitePro,
  "Admin": (l) => l.navAdmin,
  "Admin console": (l) => l.navAdminConsole,
  "Search Workfolio": (l) => l.navSearchWorkfolio,
  "My profile": (l) => l.navMyProfile,
  "Notifications": (l) => l.navNotifications,
  "Manage your account, preferences, and privacy.": (l) =>
      l.settingsDescription,
  "Account": (l) => l.settingsAccount,
  "Your Workfolio account details": (l) => l.settingsAccountSub,
  "Personal information": (l) => l.settingsPersonal,
  "Edit your profile details": (l) => l.settingsPersonalSub,
  "Password and security": (l) => l.settingsSecurity,
  "Manage your password and sign-in options": (l) => l.settingsSecuritySub,
  "Choose what you hear about": (l) => l.settingsNotificationsSub,
  "Push notifications": (l) => l.settingsPush,
  "Updates about messages, jobs, and activity": (l) => l.settingsPushSub,
  "Email updates": (l) => l.settingsEmail,
  "Recommendations and product news": (l) => l.settingsEmailSub,
  "Messages only": (l) => l.settingsMessagesOnly,
  "Limit push alerts to direct messages": (l) => l.settingsMessagesOnlySub,
  "Privacy": (l) => l.settingsPrivacy,
  "Control what other people can see": (l) => l.settingsPrivacySub,
  "Public profile": (l) => l.settingsPublicProfile,
  "Let people discover your profile and portfolio": (l) =>
      l.settingsPublicProfileSub,
  "Show availability": (l) => l.settingsAvailability,
  "Let clients know you are open to opportunities": (l) =>
      l.settingsAvailabilitySub,
  "Preferences": (l) => l.settingsPreferences,
  "Customize your Workfolio experience": (l) => l.settingsPreferencesSub,
  "Language": (l) => l.settingsLanguage,
  "Font size": (l) => l.settingsFontSize,
  "Adjust text size across the app": (l) => l.settingsFontSizeSub,
  "Small": (l) => l.settingsSmall,
  "Medium": (l) => l.settingsMedium,
  "Large": (l) => l.settingsLarge,
  "Support": (l) => l.settingsSupport,
  "We are here if you need a hand": (l) => l.settingsSupportSub,
  "Help center": (l) => l.settingsHelp,
  "Find answers to common questions": (l) => l.settingsHelpSub,
  "Send feedback": (l) => l.settingsFeedback,
  "Tell us what we can improve": (l) => l.settingsFeedbackSub,
  "About Workfolio": (l) => l.settingsAbout,
  "Log out": (l) => l.settingsLogout,
  "Log out?": (l) => l.settingsLogoutTitle,
  "Are you sure you want to log out of Workfolio?": (l) =>
      l.settingsLogoutMessage,
  "Authentication is not connected yet. Connect the logout action to your backend to end the real session.":
      (l) => l.settingsLogoutBackend,
  "Delete account": (l) => l.settingsDeleteAccount,
  "Push devices": (l) => l.settingsPushDevices,
  "Phones and tablets registered for notifications": (l) =>
      l.settingsPushDevicesSub,
  "Blocked users": (l) => l.settingsBlockedUsers,
  "People you blocked": (l) => l.settingsBlockedUsersSub,
  "Saved talent": (l) => l.settingsSavedTalent,
  "Profiles you saved": (l) => l.settingsSavedTalentSub,
  "Saved posts": (l) => l.settingsSavedPosts,
  "Posts you saved": (l) => l.settingsSavedPostsSub,
  "Privacy Policy": (l) => l.settingsPrivacyPolicy,
  "Private messages, reports and safety alerts": (l) =>
      l.settingsPrivacyPolicySub,
  "Privacy Policy — Private Messages & Safety": (l) =>
      l.settingsPrivacyPolicyTitle,
  "Dark mode": (l) => l.settingsDarkMode,
  "Dark appearance is on": (l) => l.settingsDarkAppearance,
  "Light appearance is on": (l) => l.settingsLightAppearance,
  "English": (l) => l.languageEnglish,
  "العربية": (l) => l.languageArabic,
  "Cancel": (l) => l.commonCancel,
  "Done": (l) => l.commonDone,
  "OK": (l) => l.commonOk,
  "Continue": (l) => l.commonContinue,
  "Go back": (l) => l.commonGoBack,
  "Retry": (l) => l.commonRetry,
  "Loading...": (l) => l.commonLoading,
  "Please wait": (l) => l.commonPleaseWait,
  "Could not reach the server.": (l) => l.serverUnreachable,
  "Could not reach the server. Try again.": (l) => l.serverUnreachableTryAgain,
  "Something went wrong. Please try again.": (l) => l.somethingWentWrong,
  "Please try again.": (l) => l.pleaseTryAgain,
  "Version": (l) => l.versionLabel,
  "Platform": (l) => l.platformLabel,
  "Version 1.0.0": (l) => l.versionValue,
  "Full name": (l) => l.fullName,
  "Professional title": (l) => l.professionalTitle,
  "Location": (l) => l.location,
  "About you": (l) => l.aboutYou,
  "Profile details saved on this device": (l) => l.profileSavedOnDevice,
  "Save changes": (l) => l.saveChanges,
  "Change password": (l) => l.changePassword,
  "Current password": (l) => l.currentPassword,
  "New password": (l) => l.newPassword,
  "Confirm new password": (l) => l.confirmNewPassword,
  "Password must be at least 8 characters": (l) => l.passwordMinLength,
  "Passwords do not match": (l) => l.passwordsDoNotMatch,
  "Enter your current password": (l) => l.enterCurrentPassword,
  "Password updated.": (l) => l.passwordUpdated,
  "Update password": (l) => l.updatePassword,
  "Account security status": (l) => l.accountSecurityStatus,
  "Local security settings are available. No sign-in provider is connected yet.":
      (l) => l.localSecuritySettings,
  "Show password": (l) => l.showPassword,
  "Hide password": (l) => l.hidePassword,
  "Frequently asked questions": (l) => l.faqTitle,
  "How do I edit my profile?": (l) => l.faqEditProfileQ,
  "Open Settings → Account → Personal information, edit your details, then tap Save.":
      (l) => l.faqEditProfileA,
  "How do I change font size?": (l) => l.faqFontSizeQ,
  "Open Preferences → Font size and choose your preferred size.": (l) =>
      l.faqFontSizeA,
  "Can I turn off notifications?": (l) => l.faqNotificationsQ,
  "Use the switches in Notifications to control push and email updates.": (l) =>
      l.faqNotificationsA,
  "Can I delete my account?": (l) => l.faqDeleteAccountQ,
  "The confirmation flow is present, but permanent deletion requires a backend connection.":
      (l) => l.faqDeleteAccountA,
  "Help us improve Workfolio": (l) => l.improveWorkfolio,
  "Feedback type": (l) => l.feedbackType,
  "Suggestion": (l) => l.feedbackSuggestion,
  "Bug report": (l) => l.feedbackBug,
  "Other": (l) => l.feedbackOther,
  "Subject": (l) => l.subject,
  "Your feedback": (l) => l.yourFeedback,
  "Please enter a subject and message": (l) => l.subjectAndMessageRequired,
  "Feedback sent. Thank you!": (l) => l.feedbackSent,
  "Could not send. Feedback saved on this device.": (l) =>
      l.feedbackSavedLocally,
  "Submit feedback": (l) => l.submitFeedback,
  "A platform that helps freelancers showcase their work and connect with opportunities.":
      (l) => l.aboutPlatformDescription,
  "Confirm deletion request": (l) => l.confirmDeletionRequest,
  "This cannot be undone. Your account data will be permanently deleted.":
      (l) => l.deletionCannotBeUndone,
  "Password to confirm": (l) => l.passwordToConfirm,
  "Deleting…": (l) => l.deleting,
  "Delete my account": (l) => l.deleteMyAccount,
  "Permanent account deletion": (l) => l.permanentAccountDeletion,
  "This action cannot be undone. Your account and data are permanently deleted after re-authentication.":
      (l) => l.deletionAfterReauth,
  "Follow": (l) => l.follow,
  "Following": (l) => l.following,
  "Save post": (l) => l.savePost,
  "Unsave post": (l) => l.unsavePost,
  "Copy post link": (l) => l.copyPostLink,
  "Report post": (l) => l.reportPost,
  "Liked": (l) => l.liked,
  "Like": (l) => l.like,
  "Reposted": (l) => l.reposted,
  "Repost": (l) => l.repost,
  "Explore talent": (l) => l.exploreTalent,
  "Interested": (l) => l.interested,
  "I’m interested": (l) => l.imInterested,
  "Add custom skill": (l) => l.addCustomSkill,
  "Search skills": (l) => l.searchSkills,
  "Comments": (l) => l.comments,
  "Close comments": (l) => l.closeComments,
  "Cancel reply": (l) => l.cancelReply,
  "React to comment": (l) => l.reactToComment,
  "Reply": (l) => l.reply,
  "Write a comment...": (l) => l.writeComment,
  "Could not save your comment. Try again.": (l) => l.couldNotSaveComment,
  "Post": (l) => l.post,
  "Share": (l) => l.share,
  "Save": (l) => l.save,
  "Saved": (l) => l.saved,
  "Message": (l) => l.message,
  "Send message": (l) => l.sendMessage,
  "Start a conversation": (l) => l.startConversation,
  "Show translation": (l) => l.showTranslation,
  "Hide translation": (l) => l.hideTranslation,
  "Translation is unavailable for this post.": (l) => l.translationUnavailable,
  "Add comment": (l) => l.addComment,
  "Comment": (l) => l.comment,
  "Create your account": (l) => l.authCreateYourAccount,
  "Welcome back": (l) => l.authWelcomeBack,
  "Start building your Workfolio profile.": (l) => l.authStartProfile,
  "Sign in to continue to your Workfolio.": (l) => l.authSignInToContinue,
  "Your name": (l) => l.authYourName,
  "Enter your name": (l) => l.authEnterYourName,
  "Email address": (l) => l.authEmailAddress,
  "you@example.com": (l) => l.authEmailHint,
  "Enter a valid email address": (l) => l.authEnterValidEmail,
  "Enter a valid email address.": (l) => l.authEnterValidEmailDot,
  "Password": (l) => l.authPassword,
  "At least 8 characters": (l) => l.authAtLeast8Characters,
  "Use at least 8 characters": (l) => l.authUseAtLeast8,
  "Confirm password": (l) => l.authConfirmPassword,
  "Repeat your password": (l) => l.authRepeatPassword,
  "Remember me": (l) => l.authRememberMe,
  "Forgot password?": (l) => l.authForgotPassword,
  "Create account": (l) => l.authCreateAccount,
  "Sign in": (l) => l.authSignIn,
  "or continue with": (l) => l.authOrContinueWith,
  "Google": (l) => l.authGoogle,
  "Already have an account? ": (l) => l.authAlreadyHaveAccount,
  "New to Workfolio? ": (l) => l.authNewToWorkfolio,
  "Create an account": (l) => l.authCreateAnAccount,
  "By continuing, you agree to our Terms and Privacy Policy.": (l) =>
      l.authTermsNotice,
  "Reset your password": (l) => l.authResetPassword,
  "Reset code from email": (l) => l.authResetCodeFromEmail,
  "Set new password": (l) => l.authSetNewPassword,
  "Send reset link": (l) => l.authSendResetLink,
  "If that email exists, a reset code was sent. Enter it below with a new password.":
      (l) => l.authResetCodeSent,
  "Enter the reset code and a password of at least 8 characters.": (l) =>
      l.authResetCodeRequired,
  "Password updated. Sign in with the new password.": (l) =>
      l.authPasswordUpdated,
  "Google sign in needs GOOGLE_CLIENT_ID at build time.": (l) =>
      l.authGoogleNeedsClientId,
  "Google sign in failed. Try again.": (l) => l.authGoogleFailed,
  "Google did not return an ID token": (l) => l.authGoogleNoIdToken,
  "A better place to build your next chapter.": (l) => l.authBetterPlace,
  "A community for creative work": (l) => l.authCommunityCreativeWork,
  "Everyone starts\nsomewhere.": (l) => l.authEveryoneStartsSomewhere,
  "Meet talented people, find meaningful opportunities, and show the world what you do best.":
      (l) => l.authMeetTalentedPeople,
  "Company Terms & Conditions": (l) => l.companyTermsTitle,
  "I have read and agree to the Company Terms & Conditions.": (l) =>
      l.companyTermsAgree,
  "Accept and submit for review": (l) => l.companyTermsSubmit,
  "Freelancer Terms & Conditions": (l) => l.freelancerTermsTitle,
  "Recruiter Terms & Conditions": (l) => l.recruiterTermsTitle,
  "Please read the terms and privacy policy before continuing.": (l) =>
      l.termsReadBefore,
  "I have read and agree to the Terms & Conditions and acknowledge the Privacy Policy.":
      (l) => l.termsAgree,
  "Agree and continue": (l) => l.termsAgreeContinue,
  "Verification needs attention": (l) => l.companyVerificationAttention,
  "Complete your company application": (l) => l.companyCompleteApplication,
  "Review is done": (l) => l.companyReviewDone,
  "Account under review": (l) => l.companyAccountUnderReview,
  "Your verification was rejected. Review the note, update the legal documents and submit again.":
      (l) => l.companyRejectedNote,
  "Complete company details, legal documents and the Company Terms & Conditions.":
      (l) => l.companyCompleteDetails,
  "Your company application has been approved. Activate Business Suite Pro to access your account.":
      (l) => l.companyApproved,
  "Your company application is awaiting approval. Account access and payment remain locked until the review is complete.":
      (l) => l.companyAwaitingApproval,
  "Company application and terms": (l) => l.companyApplicationAndTerms,
  "Company verification review": (l) => l.companyVerificationReview,
  "Business Suite Pro payment": (l) => l.companySuitePayment,
  "Pay annual subscription": (l) => l.companyPayAnnual,
  "Only company owners and admins can pay for the subscription.": (l) =>
      l.companyOnlyOwnersPay,
  "Your account opens after the provider confirms payment. Checkout is completed on the secure provider page.":
      (l) => l.companyPaymentOpensAccount,
  "Update company application": (l) => l.companyUpdateApplication,
  "Review status: Pending Review": (l) => l.companyReviewStatusPending,
  "This frontend has no connected review service; a real approval must come from the backend.":
      (l) => l.companyNoReviewService,
  "Checking…": (l) => l.companyChecking,
  "Check review / payment status": (l) => l.companyCheckStatus,
  "Sign out": (l) => l.signOut,
  "No notifications yet": (l) => l.emptyNoNotifications,
  "You’re all caught up.": (l) => l.emptyAllCaughtUp,
  "All caught up": (l) => l.emptyAllCaughtUpPlain,
  "No jobs found": (l) => l.emptyNoJobs,
  "No matching jobs found": (l) => l.emptyNoMatchingJobs,
  "No matching people found": (l) => l.emptyNoMatchingPeople,
  "No professionals found.": (l) => l.emptyNoProfessionals,
  "No companies found.": (l) => l.emptyNoCompanies,
  "No projects found.": (l) => l.emptyNoProjects,
  "No posts found.": (l) => l.emptyNoPosts,
  "No open jobs right now.": (l) => l.emptyNoOpenJobs,
  "No conversations yet.": (l) => l.emptyNoConversations,
  "No saved posts yet.": (l) => l.emptyNoSavedPosts,
  "No saved talent yet.": (l) => l.emptyNoSavedTalent,
  "No applications yet.": (l) => l.emptyNoApplications,
  "No active projects yet": (l) => l.emptyNoActiveProjects,
  "No official offers yet": (l) => l.emptyNoOfficialOffers,
  "No project proposals yet": (l) => l.emptyNoProjectProposals,
  "No project payments yet": (l) => l.emptyNoProjectPayments,
  "No disputes": (l) => l.emptyNoDisputes,
  "No receipts yet.": (l) => l.emptyNoReceipts,
  "No deliverables submitted yet.": (l) => l.emptyNoDeliverables,
  "No extension requests yet.": (l) => l.emptyNoExtensionRequests,
  "No team contracts assigned to you yet.": (l) => l.emptyNoTeamContracts,
  "No freelancers found yet": (l) => l.emptyNoFreelancers,
  "No recommended jobs found": (l) => l.emptyNoRecommendedJobs,
  "No recommended freelancers yet.": (l) => l.emptyNoRecommendedFreelancers,
  "No payout method yet.": (l) => l.emptyNoPayoutMethod,
  "No payout requests yet.": (l) => l.emptyNoPayoutRequests,
  "No confirmed transactions yet.": (l) => l.emptyNoConfirmedTransactions,
  "No portfolio work yet.": (l) => l.emptyNoPortfolioWork,
  "No reviews yet": (l) => l.emptyNoReviews,
  "No bio yet.": (l) => l.emptyNoBio,
  "No posts from followed accounts yet. Explore and follow people to see their updates here.":
      (l) => l.emptyNoFollowedPosts,
  "No people found.": (l) => l.emptyNoPeople,
  "No description provided.": (l) => l.emptyNoDescription,
  "Could not load profile. Please try again.": (l) => l.errorLoadProfile,
};

class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  @override
  Widget build(BuildContext context) => Text(
    appString(context, data),
    style: style,
    strutStyle: strutStyle,
    textAlign: textAlign,
    textDirection: textDirection,
    locale: locale,
    softWrap: softWrap,
    overflow: overflow,
    textScaler: textScaler,
    maxLines: maxLines,
    semanticsLabel: semanticsLabel,
    textWidthBasis: textWidthBasis,
    textHeightBehavior: textHeightBehavior,
    selectionColor: selectionColor,
  );
}
