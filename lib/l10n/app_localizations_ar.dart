// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get navFeed => 'الرئيسية';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navJobs => 'الوظائف';

  @override
  String get navHire => 'وظّف';

  @override
  String get navHireTalent => 'ابحث عن مواهب';

  @override
  String get navMessages => 'الرسائل';

  @override
  String get navConsult => 'استشارات';

  @override
  String get navConsultations => 'الاستشارات';

  @override
  String get navSearch => 'بحث';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get navBusinessSuite => 'حزمة الأعمال';

  @override
  String get navBusinessSuitePro => 'حزمة الأعمال برو';

  @override
  String get navAdmin => 'الإدارة';

  @override
  String get navAdminConsole => 'لوحة الإدارة';

  @override
  String get navSearchWorkfolio => 'ابحث في ووركفوليو';

  @override
  String get navMyProfile => 'ملفي الشخصي';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String navNotificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الإشعارات، $count إشعار غير مقروء',
      many: 'الإشعارات، $count إشعارًا غير مقروء',
      few: 'الإشعارات، $count إشعارات غير مقروءة',
      two: 'الإشعارات، إشعاران غير مقروءين',
      one: 'الإشعارات، إشعار واحد غير مقروء',
      zero: 'الإشعارات',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsDescription => 'أدر حسابك وتفضيلاتك وخصوصيتك.';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get settingsAccountSub => 'تفاصيل حسابك في ووركفوليو';

  @override
  String get settingsPersonal => 'المعلومات الشخصية';

  @override
  String get settingsPersonalSub => 'عدّل تفاصيل ملفك الشخصي';

  @override
  String get settingsSecurity => 'كلمة المرور والأمان';

  @override
  String get settingsSecuritySub => 'إدارة كلمة المرور وخيارات تسجيل الدخول';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsNotificationsSub => 'اختر الإشعارات التي تصلك';

  @override
  String get settingsPush => 'إشعارات فورية';

  @override
  String get settingsPushSub => 'تحديثات الرسائل والوظائف والنشاط';

  @override
  String get settingsEmail => 'تحديثات البريد الإلكتروني';

  @override
  String get settingsEmailSub => 'التوصيات وأخبار المنتج';

  @override
  String get settingsMessagesOnly => 'الرسائل فقط';

  @override
  String get settingsMessagesOnlySub =>
      'اقتصار التنبيهات الفورية على الرسائل المباشرة';

  @override
  String get settingsPrivacy => 'الخصوصية';

  @override
  String get settingsPrivacySub => 'تحكم فيما يمكن للآخرين رؤيته';

  @override
  String get settingsAvailability => 'إظهار حالة التوفر';

  @override
  String get settingsAvailabilitySub => 'أخبر العملاء أنك منفتح على الفرص';

  @override
  String get settingsPreferences => 'التفضيلات';

  @override
  String get settingsPreferencesSub => 'خصص تجربتك في ووركفوليو';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsFontSize => 'حجم الخط';

  @override
  String get settingsFontSizeSub => 'غيّر حجم النص في التطبيق';

  @override
  String get settingsSmall => 'صغير';

  @override
  String get settingsMedium => 'متوسط';

  @override
  String get settingsLarge => 'كبير';

  @override
  String get settingsSupport => 'الدعم';

  @override
  String get settingsSupportSub => 'نحن هنا لمساعدتك';

  @override
  String get settingsHelp => 'مركز المساعدة';

  @override
  String get settingsHelpSub => 'اعثر على إجابات للأسئلة الشائعة';

  @override
  String get settingsFeedback => 'إرسال ملاحظات';

  @override
  String get settingsFeedbackSub => 'أخبرنا كيف يمكننا التحسين';

  @override
  String get settingsAbout => 'عن ووركفوليو';

  @override
  String get settingsLogout => 'تسجيل الخروج';

  @override
  String get settingsLogoutTitle => 'تسجيل الخروج؟';

  @override
  String get settingsLogoutMessage =>
      'هل أنت متأكد أنك تريد تسجيل الخروج من ووركفوليو؟';

  @override
  String get settingsLogoutBackend =>
      'لم يتم ربط المصادقة بعد. اربط تسجيل الخروج بالخادم لإنهاء الجلسة الفعلية.';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get settingsPushDevices => 'أجهزة الإشعارات';

  @override
  String get settingsPushDevicesSub =>
      'الهواتف والأجهزة اللوحية المسجلة للإشعارات';

  @override
  String get settingsBlockedUsers => 'المستخدمون المحظورون';

  @override
  String get settingsBlockedUsersSub => 'الأشخاص الذين حظرتهم';

  @override
  String get settingsSavedTalent => 'المواهب المحفوظة';

  @override
  String get settingsSavedTalentSub => 'الملفات التي حفظتها';

  @override
  String get settingsSavedPosts => 'المنشورات المحفوظة';

  @override
  String get settingsSavedPostsSub => 'المنشورات التي حفظتها';

  @override
  String get settingsPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get settingsPrivacyPolicySub =>
      'الرسائل الخاصة والبلاغات وتنبيهات الأمان';

  @override
  String get settingsPrivacyPolicyTitle =>
      'سياسة الخصوصية — الرسائل الخاصة والأمان';

  @override
  String get settingsDarkMode => 'الوضع الداكن';

  @override
  String get settingsDarkAppearance => 'المظهر الداكن مفعّل';

  @override
  String get settingsLightAppearance => 'المظهر الفاتح مفعّل';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonDone => 'تم';

  @override
  String get commonOk => 'حسنًا';

  @override
  String get commonContinue => 'متابعة';

  @override
  String get commonGoBack => 'رجوع';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonLoading => 'جارٍ التحميل...';

  @override
  String get commonPleaseWait => 'يرجى الانتظار';

  @override
  String get serverUnreachable => 'تعذر الوصول إلى الخادم.';

  @override
  String get serverUnreachableTryAgain =>
      'تعذر الوصول إلى الخادم. حاول مرة أخرى.';

  @override
  String get somethingWentWrong => 'حدث خطأ. يرجى المحاولة مرة أخرى.';

  @override
  String get pleaseTryAgain => 'يرجى المحاولة مرة أخرى.';

  @override
  String get versionLabel => 'الإصدار';

  @override
  String get platformLabel => 'المنصة';

  @override
  String get versionValue => 'الإصدار 1.0.0';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get professionalTitle => 'المسمى الوظيفي';

  @override
  String get location => 'الموقع';

  @override
  String get aboutYou => 'نبذة عنك';

  @override
  String get profileSavedOnDevice =>
      'تم حفظ بيانات الملف الشخصي على هذا الجهاز';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get passwordMinLength =>
      'يجب أن تتكون كلمة المرور من ٨ أحرف على الأقل';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get enterCurrentPassword => 'أدخل كلمة المرور الحالية';

  @override
  String get passwordUpdated => 'تم تحديث كلمة المرور.';

  @override
  String get updatePassword => 'تحديث كلمة المرور';

  @override
  String get accountSecurityStatus => 'حالة أمان الحساب';

  @override
  String get localSecuritySettings =>
      'إعدادات الأمان المحلية متاحة. لم يتم ربط مزود تسجيل الدخول بعد.';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get faqTitle => 'الأسئلة الشائعة';

  @override
  String get faqEditProfileQ => 'كيف أعدّل ملفي الشخصي؟';

  @override
  String get faqEditProfileA =>
      'افتح الإعدادات ← الحساب ← المعلومات الشخصية، وعدّل بياناتك ثم اضغط حفظ.';

  @override
  String get faqFontSizeQ => 'كيف أغيّر حجم الخط؟';

  @override
  String get faqFontSizeA => 'من التفضيلات ← حجم الخط اختر الحجم المناسب.';

  @override
  String get faqNotificationsQ => 'هل يمكنني إيقاف الإشعارات؟';

  @override
  String get faqNotificationsA =>
      'استخدم مفاتيح الإشعارات للتحكم في التنبيهات الفورية والبريد الإلكتروني.';

  @override
  String get faqDeleteAccountQ => 'هل يمكنني حذف حسابي؟';

  @override
  String get faqDeleteAccountA =>
      'تأكيد الحذف موجود، لكن الحذف النهائي يحتاج ربط الخادم.';

  @override
  String get improveWorkfolio => 'ساعدنا على تحسين ووركفوليو';

  @override
  String get feedbackType => 'نوع الملاحظة';

  @override
  String get feedbackSuggestion => 'اقتراح';

  @override
  String get feedbackBug => 'الإبلاغ عن مشكلة';

  @override
  String get feedbackOther => 'أخرى';

  @override
  String get subject => 'الموضوع';

  @override
  String get yourFeedback => 'ملاحظاتك';

  @override
  String get subjectAndMessageRequired => 'يرجى إدخال الموضوع والرسالة';

  @override
  String get feedbackSent => 'تم إرسال الملاحظات. شكرًا لك!';

  @override
  String get feedbackSavedLocally =>
      'تعذر الإرسال. تم حفظ الملاحظات على هذا الجهاز.';

  @override
  String get submitFeedback => 'إرسال الملاحظات';

  @override
  String get aboutPlatformDescription =>
      'منصة تساعد المستقلين على عرض أعمالهم والتواصل مع الفرص.';

  @override
  String get confirmDeletionRequest => 'تأكيد طلب الحذف';

  @override
  String get deletionCannotBeUndone =>
      'لا يمكن التراجع عن هذا. سيتم حذف بيانات حسابك نهائيًا.';

  @override
  String get passwordToConfirm => 'كلمة المرور للتأكيد';

  @override
  String get deleting => 'جارٍ الحذف…';

  @override
  String get deleteMyAccount => 'حذف حسابي';

  @override
  String get permanentAccountDeletion => 'حذف الحساب نهائيًا';

  @override
  String get deletionAfterReauth =>
      'لا يمكن التراجع عن هذا الإجراء. سيتم حذف حسابك وبياناتك نهائيًا بعد إعادة التحقق.';

  @override
  String get follow => 'متابعة';

  @override
  String get following => 'تتابعه';

  @override
  String get savePost => 'حفظ المنشور';

  @override
  String get unsavePost => 'إزالة المنشور من المحفوظات';

  @override
  String get copyPostLink => 'نسخ رابط المنشور';

  @override
  String get reportPost => 'الإبلاغ عن المنشور';

  @override
  String get liked => 'أعجبك';

  @override
  String get like => 'إعجاب';

  @override
  String get reposted => 'أُعيد نشره';

  @override
  String get repost => 'إعادة نشر';

  @override
  String get exploreTalent => 'استكشف المواهب';

  @override
  String get interested => 'مهتم';

  @override
  String get imInterested => 'أنا مهتم';

  @override
  String get addCustomSkill => 'أضف مهارة';

  @override
  String selectSkillsCount(int count) {
    return 'اختر المهارات ($count)';
  }

  @override
  String get searchSkills => 'ابحث عن المهارات';

  @override
  String get comments => 'التعليقات';

  @override
  String get closeComments => 'إغلاق التعليقات';

  @override
  String get cancelReply => 'إلغاء الرد';

  @override
  String get reactToComment => 'تفاعل مع التعليق';

  @override
  String get reply => 'رد';

  @override
  String replyingTo(String name) {
    return 'الرد على $name';
  }

  @override
  String get writeComment => 'اكتب تعليقًا...';

  @override
  String get couldNotSaveComment => 'تعذر حفظ تعليقك. حاول مرة أخرى.';

  @override
  String commentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تعليق',
      many: '$count تعليقًا',
      few: '$count تعليقات',
      two: 'تعليقان',
      one: 'تعليق واحد',
      zero: 'لا تعليقات',
    );
    return '$_temp0';
  }

  @override
  String get post => 'نشر';

  @override
  String get share => 'مشاركة';

  @override
  String get save => 'حفظ';

  @override
  String get saved => 'محفوظ';

  @override
  String get message => 'مراسلة';

  @override
  String get sendMessage => 'إرسال رسالة';

  @override
  String get startConversation => 'ابدأ محادثة';

  @override
  String get showTranslation => 'عرض الترجمة';

  @override
  String get hideTranslation => 'إخفاء الترجمة';

  @override
  String get translationUnavailable => 'الترجمة غير متاحة لهذا المنشور.';

  @override
  String get addComment => 'إضافة تعليق';

  @override
  String get comment => 'تعليق';

  @override
  String get authCreateYourAccount => 'أنشئ حسابك';

  @override
  String get authWelcomeBack => 'مرحبًا بعودتك';

  @override
  String get authStartProfile => 'ابدأ في إنشاء ملفك الشخصي على ووركفوليو.';

  @override
  String get authSignInToContinue => 'سجّل الدخول لمتابعة استخدام ووركفوليو.';

  @override
  String get authYourName => 'اسمك';

  @override
  String get authEnterYourName => 'أدخل اسمك';

  @override
  String get authEmailAddress => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authEnterValidEmail => 'أدخل بريدًا إلكترونيًا صالحًا';

  @override
  String get authEnterValidEmailDot => 'أدخل بريدًا إلكترونيًا صالحًا.';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authAtLeast8Characters => '٨ أحرف على الأقل';

  @override
  String get authUseAtLeast8 => 'استخدم ٨ أحرف على الأقل';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authRepeatPassword => 'أعد كتابة كلمة المرور';

  @override
  String get authRememberMe => 'تذكرني';

  @override
  String get authForgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authOrContinueWith => 'أو تابع باستخدام';

  @override
  String get authGoogle => 'جوجل';

  @override
  String get authAlreadyHaveAccount => 'لديك حساب بالفعل؟ ';

  @override
  String get authNewToWorkfolio => 'جديد في ووركفوليو؟ ';

  @override
  String get authCreateAnAccount => 'إنشاء حساب';

  @override
  String get authTermsNotice =>
      'بالمتابعة، فإنك توافق على الشروط وسياسة الخصوصية.';

  @override
  String get authResetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get authResetCodeFromEmail => 'رمز التحقق من البريد';

  @override
  String get authSetNewPassword => 'تعيين كلمة المرور الجديدة';

  @override
  String get authSendResetLink => 'إرسال الرابط';

  @override
  String get authResetCodeSent =>
      'إذا كان البريد موجودًا، فقد أُرسل رمز التحقق. أدخله أدناه مع كلمة مرور جديدة.';

  @override
  String get authResetCodeRequired =>
      'أدخل رمز التحقق وكلمة مرور من ٨ أحرف على الأقل.';

  @override
  String get authPasswordUpdated =>
      'تم تحديث كلمة المرور. سجّل الدخول بكلمة المرور الجديدة.';

  @override
  String get authGoogleNeedsClientId =>
      'يتطلب تسجيل الدخول عبر جوجل GOOGLE_CLIENT_ID وقت البناء.';

  @override
  String get authGoogleFailed => 'فشل تسجيل الدخول عبر جوجل. حاول مرة أخرى.';

  @override
  String get authGoogleNoIdToken => 'لم يُرجع جوجل رمز هوية.';

  @override
  String get authBetterPlace => 'المكان الأفضل لبناء خطوتك القادمة.';

  @override
  String get authCommunityCreativeWork => 'مجتمع للعمل الإبداعي';

  @override
  String get authEveryoneStartsSomewhere => 'كل شخص يبدأ\nمن مكان ما.';

  @override
  String get authMeetTalentedPeople =>
      'تعرّف على أشخاص موهوبين، واكتشف فرصًا مميزة، وشارك العالم أفضل ما تفعله.';

  @override
  String get companyTermsTitle => 'شروط وأحكام الشركات';

  @override
  String get companyTermsAgree => 'قرأت شروط وأحكام الشركات وأوافق عليها.';

  @override
  String get companyTermsSubmit => 'الموافقة والإرسال للمراجعة';

  @override
  String get freelancerTermsTitle => 'شروط وأحكام المستقل';

  @override
  String get recruiterTermsTitle => 'شروط وأحكام صاحب العمل';

  @override
  String get termsReadBefore =>
      'يرجى قراءة الشروط وسياسة الخصوصية قبل المتابعة.';

  @override
  String get termsAgree =>
      'قرأت الشروط والأحكام وأوافق عليها، وأقر بسياسة الخصوصية.';

  @override
  String get termsAgreeContinue => 'أوافق وأتابع';

  @override
  String get companyVerificationAttention => 'التحقق يحتاج إلى مراجعة';

  @override
  String get companyCompleteApplication => 'أكمل طلب الشركة';

  @override
  String get companyReviewDone => 'تمت المراجعة';

  @override
  String get companyAccountUnderReview => 'الحساب قيد المراجعة';

  @override
  String get companyRejectedNote =>
      'تم رفض التحقق. راجع الملاحظة وحدّث المستندات القانونية وأرسل مجددًا.';

  @override
  String get companyCompleteDetails =>
      'أكمل بيانات الشركة والمستندات القانونية وشروط الشركات.';

  @override
  String get companyApproved =>
      'تم اعتماد طلب شركتك. فعّل حزمة الأعمال برو للوصول إلى حسابك.';

  @override
  String get companyAwaitingApproval =>
      'طلب شركتك بانتظار الموافقة. يظل الوصول والدفع مقفلين حتى تكتمل المراجعة.';

  @override
  String get companyApplicationAndTerms => 'طلب الشركة والشروط';

  @override
  String get companyVerificationReview => 'مراجعة تحقق الشركة';

  @override
  String get companySuitePayment => 'دفع حزمة الأعمال برو';

  @override
  String get companyPayAnnual => 'دفع الاشتراك السنوي';

  @override
  String get companyOnlyOwnersPay =>
      'يمكن لمالكي الشركة والمشرفين فقط دفع الاشتراك.';

  @override
  String get companyPaymentOpensAccount =>
      'يُفتح حسابك بعد تأكيد مزود الدفع. يتم إتمام الدفع على صفحة المزود الآمنة.';

  @override
  String get companyUpdateApplication => 'تحديث طلب الشركة';

  @override
  String get companyReviewStatusPending => 'حالة المراجعة: قيد المراجعة';

  @override
  String get companyNoReviewService =>
      'لا توجد خدمة مراجعة متصلة في الواجهة؛ يجب أن تأتي الموافقة الفعلية من الخادم.';

  @override
  String get companyChecking => 'جارٍ التحقق…';

  @override
  String get companyCheckStatus => 'تحقق من حالة المراجعة / الدفع';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get emptyNoNotifications => 'لا توجد إشعارات بعد';

  @override
  String get emptyAllCaughtUp => 'لا توجد إشعارات جديدة.';

  @override
  String get emptyAllCaughtUpPlain => 'لا توجد إشعارات جديدة.';

  @override
  String get emptyNoJobs => 'لم يتم العثور على وظائف';

  @override
  String get emptyNoMatchingJobs => 'لم يتم العثور على وظائف مطابقة';

  @override
  String get emptyNoMatchingPeople => 'لم يتم العثور على أشخاص مطابقين';

  @override
  String get emptyNoProfessionals => 'لم يتم العثور على محترفين.';

  @override
  String get emptyNoCompanies => 'لم يتم العثور على شركات.';

  @override
  String get emptyNoProjects => 'لم يتم العثور على مشاريع.';

  @override
  String get emptyNoPosts => 'لم يتم العثور على منشورات.';

  @override
  String get emptyNoOpenJobs => 'لا توجد وظائف متاحة حاليًا.';

  @override
  String get emptyNoConversations => 'لا توجد محادثات بعد.';

  @override
  String get emptyNoSavedPosts => 'لا توجد منشورات محفوظة بعد.';

  @override
  String get emptyNoSavedTalent => 'لا توجد مواهب محفوظة بعد.';

  @override
  String get emptyNoApplications => 'لا توجد طلبات بعد.';

  @override
  String get emptyNoActiveProjects => 'لا توجد مشاريع نشطة بعد';

  @override
  String get emptyNoOfficialOffers => 'لا توجد عروض رسمية بعد';

  @override
  String get emptyNoProjectProposals => 'لا توجد عروض مشاريع بعد';

  @override
  String get emptyNoProjectPayments => 'لا توجد مدفوعات مشاريع بعد';

  @override
  String get emptyNoDisputes => 'لا توجد نزاعات';

  @override
  String get emptyNoReceipts => 'لا توجد إيصالات بعد.';

  @override
  String get emptyNoDeliverables => 'لم يتم إرسال أي مخرجات بعد.';

  @override
  String get emptyNoExtensionRequests => 'لا توجد طلبات تمديد بعد.';

  @override
  String get emptyNoTeamContracts => 'لا توجد عقود فريق مسندة إليك بعد.';

  @override
  String get emptyNoFreelancers => 'لم يتم العثور على مستقلين بعد';

  @override
  String get emptyNoRecommendedJobs => 'لم يتم العثور على وظائف مقترحة';

  @override
  String get emptyNoRecommendedFreelancers => 'لا يوجد مستقلون مقترحون بعد.';

  @override
  String get emptyNoPayoutMethod => 'لا توجد طريقة صرف بعد.';

  @override
  String get emptyNoPayoutRequests => 'لا توجد طلبات صرف بعد.';

  @override
  String get emptyNoConfirmedTransactions => 'لا توجد معاملات مؤكدة بعد.';

  @override
  String get emptyNoPortfolioWork => 'لا يوجد عمل في معرض الأعمال بعد.';

  @override
  String get emptyNoReviews => 'لا توجد تقييمات بعد';

  @override
  String get emptyNoBio => 'لا توجد نبذة بعد.';

  @override
  String get emptyNoFollowedPosts =>
      'لا توجد منشورات من الحسابات المتابعة بعد. استكشف وتابع أشخاصًا لرؤية تحديثاتهم هنا.';

  @override
  String get emptyNoPeople => 'لم يتم العثور على أشخاص.';

  @override
  String get emptyNoDescription => 'لا يوجد وصف.';

  @override
  String get errorLoadProfile => 'تعذر تحميل الملف الشخصي. حاول مرة أخرى.';

  @override
  String get adminadminAccessRequired => 'الوصول مطلوب للمشرف';

  @override
  String get adminthisAreaIsRestrictedTo =>
      'هذه المنطقة مخصّصة لمشرفي المنصة فقط.';

  @override
  String get adminmoderationQueuesSensitiveActionsAsk =>
      'طوابير الإشراف. الإجراءات الحساسة تطلب التأكيد.';

  @override
  String get companynoCompanyOrganizationIsConnected =>
      'لا يوجد كيان شركة مرتبط بهذا الحساب بعد.';

  @override
  String get companyanActiveBusinessSuitePro =>
      'يلزم اشتراك فعّال في حزمة الأعمال برو للوحة التوظيف وطلبات الفريق وعقود الفريق.';

  @override
  String get companytheServerCheckedThisCompany =>
      'تحقّق الخادم من كيان هذه الشركة ولم يجد فترة اشتراك فعّالة.';

  @override
  String get companysubscribeToBusinessSuitePro => 'اشترك في حزمة الأعمال برو';

  @override
  String get companyonlyCompanyOwnersAndAdmins =>
      'يمكن لمالكي الشركة والمشرفين فقط إدارة الاشتراك.';

  @override
  String get companycheckAgain => 'تحقق مرة أخرى';

  @override
  String get companyrequestAFullTeam => 'اطلب فريقًا كاملًا';

  @override
  String get companyhiringWorkspace => 'مساحة عمل التوظيف';

  @override
  String get companyrecruitmentPipeline => 'مسار التوظيف';

  @override
  String get companywithdrawnApplicationsAreExcludedFrom =>
      'الطلبات المسحوبة مستبعدة من المسار ومن أعدادها.';

  @override
  String get companytalentRecommendations => 'ترشيحات المواهب';

  @override
  String get companyrankedVerifiedFreelancersFromThe =>
      'مستقلون موثّقون مرتّبون من دليل حزمة الأعمال.';

  @override
  String get companyteamRequests => 'طلبات الفريق';

  @override
  String get companycreateTeamRequest => 'أنشئ طلب فريق';

  @override
  String get companyuploadAProjectBriefSelect =>
      'ارفع موجز المشروع واختر الأدوار التي تحتاجها واطلب فريقًا موصى به.';

  @override
  String get companynoTeamRequestsYet => 'لا توجد طلبات فريق بعد.';

  @override
  String get companyteamContracts => 'عقود الفريق';

  @override
  String get companycreateContract => 'أنشئ عقدًا';

  @override
  String get companycontractsAreCreatedAsDrafts =>
      'تُنشأ العقود كمسوّدات ثم تُرسل إلى كل مشارك للقبول.';

  @override
  String get companynoTeamContractsYet => 'لا توجد عقود فريق بعد.';

  @override
  String get companysendToParticipants => 'أرسل إلى المشاركين';

  @override
  String get companycancelContract => 'إلغاء العقد';

  @override
  String get companyprojectTeamRequest => 'طلب فريق لمشروع';

  @override
  String get companyrolesNeeded => 'الأدوار المطلوبة';

  @override
  String get companyattachProjectBrief => 'أرفق موجز المشروع';

  @override
  String get companybriefDocumentsAreUploadedTo =>
      'تُرفع مستندات الموجز إلى ووركفوليو قبل إرسال الطلب.';

  @override
  String get companysendRequest => 'أرسل الطلب';

  @override
  String get companyfullTeamContract => 'عقد فريق كامل';

  @override
  String get companyparticipantsAndShares => 'المشاركون والحصص';

  @override
  String get companytheContractIsADraft =>
      'العقد مسوّدة حتى ترسله. يقبل كل مشارك حصته أو يرفضها.';

  @override
  String get authcompanyTermsConditionsEgp25 =>
      'شروط وأحكام الشركة · 25,000 جنيه مصري / سنة';

  @override
  String get onboardingcouldNotOpenDocumentPicker =>
      'تعذّر فتح منتقي المستندات.';

  @override
  String get onboardingenterAValidBusinessEmail =>
      'أدخل بريدًا إلكترونيًا تجاريًا صالحًا.';

  @override
  String get onboardingeducation => 'التعليم';

  @override
  String get onboardingprofessionalLinks => 'روابط مهنية';

  @override
  String get onboardingcompleteYourProfile => 'أكمل ملفك الشخصي';

  @override
  String get onboardingchooseYourAccountTypeAnd =>
      'اختر نوع حسابك وأضف بياناتك المهنية.';

  @override
  String get onboardingemailVerificationNotVerified =>
      'التحقق من البريد: غير موثّق';

  @override
  String get onboardingverificationEmailSentCheckYour =>
      'أُرسل بريد التحقق. تحقق من صندوق الوارد.';

  @override
  String get onboardingcouldNotSendTheVerification =>
      'تعذّر إرسال بريد التحقق.';

  @override
  String get onboardingresendVerificationEmail => 'أعد إرسال بريد التحقق';

  @override
  String get onboardinglegalDocumentation => 'المستندات القانونية';

  @override
  String get onboardingbothDocumentCategoriesAreRequired =>
      'فئتا المستندات مطلوبتان قبل قبول شروط الشركة.';

  @override
  String get onboardingselectLegalDocuments => 'اختر المستندات القانونية';

  @override
  String get onboardingfrontendPreviewSelectSampleDocuments =>
      'معاينة الواجهة: اختر مستندات تجريبية فقط. رفع المستندات القانونية والمراجعة الحقيقية يتطلبان الخادم.';

  @override
  String get onboardingidentityAndSelfieVerificationAre =>
      'التحقق من الهوية والصورة الشخصية مطلوب قبل فتح الميزات المقيّدة.';

  @override
  String get onboardingprofileDetailsAreStoredOn =>
      'تُحفظ بيانات ملفك الشخصي في حسابك على Workfolio عند المتابعة.';

  @override
  String get onboardingcompleteTheHighlightedField =>
      'كمّل الخانة المحددة عشان تتابع.';

  @override
  String get onboardingselectBothCategoriesOf =>
      'اختار المستندات المطلوبة في القسمين.';

  @override
  String get onboardingselectAnAccountType => 'اختار نوع الحساب';

  @override
  String get onboardingenterAValidPhoneNumber => 'اكتب رقم تليفون صحيح';

  @override
  String get onboardingenterAValidEgyptianPhone => 'اكتب رقم تليفون مصري صحيح';

  @override
  String get onboardingCompanyLogo => 'شعار الشركة';

  @override
  String get onboardingProfilePicture => 'صورة الملف الشخصي';

  @override
  String get profileAvailableForWork => 'متاح للعمل';

  @override
  String get chatYou => 'أنت';

  @override
  String get chatReactToMessage => 'تفاعل مع الرسالة';

  @override
  String get chatReplyToMessage => 'رد على الرسالة';

  @override
  String get chatRemoveReaction => 'إزالة التفاعل';

  @override
  String get chatReactionWow => 'اندهاش';

  @override
  String get chatReactionSad => 'حزن';

  @override
  String get chatReactionApplause => 'تصفيق';

  @override
  String chatReactionCount(String emoji, int count) {
    return '$emoji $count';
  }

  @override
  String get consultmyConsultations => 'استشاراتي';

  @override
  String get consultnewConsultation => 'استشارة جديدة';

  @override
  String get consultteamResponse => 'رد الفريق';

  @override
  String get consultwriteAResponse => 'اكتب ردًا';

  @override
  String get consultsubmitResponse => 'أرسل الرد';

  @override
  String get consultattachmentsComingSoon => 'المرفقات قريبًا';

  @override
  String get consultsubmitRequest => 'أرسل الطلب';

  @override
  String get workspaceaddEvidence => 'أضف دليلًا';

  @override
  String get workspaceattachEvidence => 'أرفق دليلًا';

  @override
  String get workspacedispute => 'نزاع';

  @override
  String get workspaceresolutionIsHandledByPlatform =>
      'يتولى مشرفو المنصة الحل.';

  @override
  String get workspaceevidence => 'الأدلة';

  @override
  String get workspacenoEvidenceAttachedYet => 'لا توجد أدلة مرفقة بعد.';

  @override
  String get workspacecopyDownloadLink => 'انسخ رابط التنزيل';

  @override
  String get feedexplore => 'استكشف';

  @override
  String get feedloadMore => 'تحميل المزيد';

  @override
  String get feedcreateAPost => 'أنشئ منشورًا';

  @override
  String get feedmeetYourCommunityFindYour =>
      'تعرّف على مجتمعك. اعثر على فرصتك القادمة.';

  @override
  String get feedexploreJobs => 'استكشف الوظائف';

  @override
  String get feedpeopleToKnow => 'أشخاص تعرفهم';

  @override
  String get feednoFreelancersLoadedYet => 'لم يتم تحميل مستقلين بعد.';

  @override
  String get feedseeAllTalent => 'عرض كل المواهب ←';

  @override
  String get feedtrendingSkills => 'المهارات الرائجة';

  @override
  String get feednoSkillsYet => 'لا توجد مهارات بعد.';

  @override
  String get hiringsponsoredJobAdvertisements => 'إعلانات وظائف مدفوعة';

  @override
  String get hiringhiringProjects => 'التوظيف والمشاريع';

  @override
  String get hiringmyOpportunities => 'فرصي';

  @override
  String get hiringfindTheRightCreative => 'اعثر على المبدع المناسب';

  @override
  String get hiringbringYourIdeasToLife =>
      'اجعل أفكارك حقيقة مع موهوبين مستعدين لتحقيقها.';

  @override
  String get hiringmakeYourNextIdeaReal => 'اجعل فكرتك القادمة حقيقية.';

  @override
  String get hiringbrowseBySpecialty => 'تصفّح حسب التخصص';

  @override
  String get hiringchooseACategory => 'اختر فئة';

  @override
  String get hiringrecommendedFreelancers => 'مستقلون موصى بهم';

  @override
  String get hiringviewProfile => 'عرض الملف';

  @override
  String get hiringshowAllFreelancers => 'عرض جميع المستقلين';

  @override
  String get jobsfindYourNextOpportunity => 'اعثر على فرصتك القادمة';

  @override
  String get jobscuratedRolesWhereYourIdeas =>
      'أدوار مختارة يمكن لأفكارك أن تحدث فيها فرقًا.';

  @override
  String get jobsbrowse => 'تصفّح';

  @override
  String get jobsmanage => 'إدارة';

  @override
  String get jobsjobVacancies => 'وظائف شاغرة';

  @override
  String get jobsfreelanceProjects => 'مشاريع عمل حر';

  @override
  String get jobsfilters => 'عوامل التصفية';

  @override
  String get jobsnoOpportunitiesFound => 'لا توجد فرص';

  @override
  String get jobstryChangingYourSearchOr =>
      'جرّب تغيير البحث أو عوامل التصفية.';

  @override
  String get authworkfolio => 'ووركفوليو';

  @override
  String get messagescouldNotSendTheMessage => 'تعذّر إرسال الرسالة.';

  @override
  String get messagesreportConversation => 'الإبلاغ عن المحادثة';

  @override
  String get messagesreportASuspectedViolationHarassment =>
      'أبلغ عن مخالفة مشتبه بها أو تحرش أو مشكلة دفع أو نزاع في مشروع.';

  @override
  String get messagesreport => 'إبلاغ';

  @override
  String get messagescouldNotSubmitTheReport => 'تعذّر إرسال البلاغ.';

  @override
  String get messagescouldNotStartTheConversation => 'تعذّر بدء المحادثة.';

  @override
  String get messagespickUpWhereYourNext =>
      'أكمل من حيث يبدأ تعاونك الرائع القادم.';

  @override
  String get messagesofficialOffer => 'عرض رسمي';

  @override
  String get messagesprojectWorkspace => 'مساحة عمل المشروع';

  @override
  String get messagespreviewThisLooksLikeIt =>
      'معاينة: يبدو أن هذا يحتوي على بيانات تواصل أو دفع. يتحقق منها ووركفوليو عند الإرسال.';

  @override
  String get messagesnewConversation => 'محادثة جديدة';

  @override
  String get notificationscouldNotMarkNotificationsRead =>
      'تعذّر تعليم الإشعارات كمقروءة.';

  @override
  String get notificationsmarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationslikesRepostsCommentsReactionsFollows =>
      'إعجابات وإعادات نشر وتعليقات وتفاعلات ومتابعات وأكثر.';

  @override
  String get workspaceopportunityPublished => 'نُشرت الفرصة.';

  @override
  String get workspaceunlimitedOffersBusinessSuitePro =>
      'عروض غير محدودة · حزمة الأعمال برو';

  @override
  String get workspacejobVacancy => 'وظيفة شاغرة';

  @override
  String get workspacefreelanceProject => 'مشروع عمل حر';

  @override
  String get workspaceonlyVerifiedIndividualHirersAnd =>
      'يمكن لصائدي العمل الأفراد الموثّقين وشركات حزمة الأعمال برو الفعّالة فقط نشر الفرص.';

  @override
  String get workspaceback => 'رجوع';

  @override
  String get workspacedeleteThisOpportunity => 'حذف هذه الفرصة؟';

  @override
  String get workspacedelete => 'حذف';

  @override
  String get workspacemyJobs => 'وظائفي';

  @override
  String get workspacemyProjects => 'مشاريعي';

  @override
  String get workspaceedit => 'تعديل';

  @override
  String get workspaceapplications => 'الطلبات';

  @override
  String get profileuploadPortfolioWork => 'ارفع عملًا إلى المعرض';

  @override
  String get profilephotos => 'صور';

  @override
  String get profilefiles => 'ملفات';

  @override
  String get profilephotosOrFilesUpTo =>
      'صور أو ملفات · حتى 2 ميغابايت لكل مرفق للتخزين المحلي.';

  @override
  String get profileaddToPortfolio => 'أضف إلى المعرض';

  @override
  String get profileclose => 'إغلاق';

  @override
  String get profileprofessionalInformation => 'المعلومات المهنية';

  @override
  String get profilepinned => 'مثبّت';

  @override
  String get profilepostsAndReposts => 'المنشورات وإعادات النشر';

  @override
  String get workspaceofficialOffersLiveProjectsDeliverables =>
      'عروض رسمية ومشاريع جارية وتسليمات وتمديدات ونزاعات.';

  @override
  String get workspacemyTeamContracts => 'عقود فريقي';

  @override
  String get workspaceopenDispute => 'افتح نزاعًا';

  @override
  String get workspaceopenWorkspace => 'افتح مساحة العمل';

  @override
  String get workspacefundEscrow => 'موّل حساب الضمان';

  @override
  String get workspacesend => 'إرسال';

  @override
  String get workspacewithdraw => 'سحب';

  @override
  String get workspaceaccept => 'قبول';

  @override
  String get workspacedecline => 'رفض';

  @override
  String get workspacethisProfileHasNoServer =>
      'لا يملك هذا الملف حساب خادم للتوظيف.';

  @override
  String get workspacesaveDraft => 'حفظ المسودة';

  @override
  String get workspacesaveSend => 'حفظ وإرسال';

  @override
  String get notificationspushDeliveryIsNotConfigured =>
      'تسليم الإشعارات الفورية غير مُهيّأ في هذا الإصدار. ثبّت PushTokenAdapter لتسجيل هذا الجهاز.';

  @override
  String get notificationsthisDeviceIsRegistered => 'هذا الجهاز مسجّل.';

  @override
  String get notificationsphonesAndTabletsThatReceive =>
      'الهواتف والأجهزة اللوحية التي تستقبل إشعارات ووركفوليو الفورية.';

  @override
  String get notificationsnoDevicesRegisteredYet => 'لا توجد أجهزة مسجّلة بعد.';

  @override
  String get notificationsregisterThisDevice => 'سجّل هذا الجهاز';

  @override
  String get workspaceunblock => 'إلغاء الحظر';

  @override
  String get searchsearchDiscovery => 'البحث والاستكشاف';

  @override
  String get searchopenJobs => 'وظائف مفتوحة';

  @override
  String get searchsearchAllJobs => 'ابحث في جميع الوظائف';

  @override
  String get searchdescription => 'الوصف';

  @override
  String get profilereportThisProfile => 'الإبلاغ عن هذا الملف';

  @override
  String get profilerateThisTalent => 'قيّم هذه الموهبة';

  @override
  String get profilesubmitReview => 'أرسل التقييم';

  @override
  String get profilebackToTalent => 'العودة إلى المواهب';

  @override
  String get profileabout => 'حول';

  @override
  String get profileskills => 'المهارات';

  @override
  String get profilerate => 'تقييم';

  @override
  String get profileselectedWork => 'أعمال مختارة';

  @override
  String get workspaceteamContractsAssignedToYou =>
      'عقود فريق مسندة إليك. اقبل حصتك أو ارفضها عندما ترسل شركة عقدًا.';

  @override
  String get workspaceauthorizedDownloadLink => 'رابط تنزيل مصرّح به';

  @override
  String get workspacecopyLink => 'انسخ الرابط';

  @override
  String get workspaceopenADispute => 'افتح نزاعًا';

  @override
  String get workspaceanOpenDisputeFreezesDeliverable =>
      'النزاع المفتوح يجمّد إجراءات التسليم والتمديد.';

  @override
  String get workspacesubmitDeliverable => 'أرسل التسليم';

  @override
  String get workspacerequestExtension => 'اطلب تمديدًا';

  @override
  String get workspacedeliverables => 'التسليمات';

  @override
  String get workspaceapprove => 'موافقة';

  @override
  String get workspacerequestRevision => 'اطلب مراجعة';

  @override
  String get workspacedeadlineExtensions => 'تمديدات الموعد النهائي';

  @override
  String get workspacereject => 'رفض';

  @override
  String get adminquestionsSentToTheWorkfolio =>
      'أسئلة مرسلة إلى فريق ووركفوليو.';

  @override
  String get adminsendAnswer => 'أرسل الإجابة';

  @override
  String get adminworkspaceDisputesResolvingSettlesHeld =>
      'نزاعات مساحات العمل. الحل يستوفي مبالغ الضمان المحتجزة.';

  @override
  String get admininspect => 'فحص';

  @override
  String get adminnoEvidenceAttached => 'لا توجد أدلة مرفقة.';

  @override
  String get adminresolveDispute => 'حل النزاع';

  @override
  String get adminreleaseToFreelancer => 'حرّر للمستقل';

  @override
  String get adminrefundToClient => 'استرداد للعميل';

  @override
  String get adminpartialSplit => 'تقسيم جزئي';

  @override
  String get adminresolve => 'حل';

  @override
  String get adminproductFeedbackSubmittedByUsers =>
      'ملاحظات المنتج المرسلة من المستخدمين.';

  @override
  String get admintriage => 'فرز';

  @override
  String get adminopen => 'مفتوح';

  @override
  String get admintriaged => 'مفروز';

  @override
  String get adminresolved => 'محلول';

  @override
  String get admindismissed => 'مستبعد';

  @override
  String get adminsaveTriage => 'حفظ الفرز';

  @override
  String get adminwithdrawalRequestsPayingWritesA =>
      'طلبات سحب. الدفع يكتب قيدًا في دفتر الحسابات.';

  @override
  String get adminprocess => 'معالجة';

  @override
  String get adminprocessPayout => 'معالجة الصرف';

  @override
  String get adminthisRequestHasAlreadyBeen => 'تم إنهاء هذا الطلب بالفعل.';

  @override
  String get adminapply => 'تطبيق';

  @override
  String get adminuserReportsWithOptionalTakedown =>
      'بلاغات المستخدمين مع إمكانية إزالة المحتوى أو حظر الكاتب.';

  @override
  String get adminresolveReport => 'حل البلاغ';

  @override
  String get adminreviewed => 'تمت المراجعة';

  @override
  String get adminnoAction => 'لا إجراء';

  @override
  String get admintakeDownContent => 'إزالة المحتوى';

  @override
  String get adminbanAuthor => 'حظر الكاتب';

  @override
  String get adminflaggedConversationsMessageInspectionIs =>
      'محادثات معلّمة. يُسجّل فحص الرسائل في سجل التدقيق.';

  @override
  String get adminparticipants => 'المشاركون: ';

  @override
  String get admininspectMessages => 'فحص الرسائل';

  @override
  String get adminconversationMessages => 'رسائل المحادثة';

  @override
  String get adminaccessToTheseMessagesIs =>
      'يُسجّل الوصول إلى هذه الرسائل في سجل الإشراف';

  @override
  String get adminnoMessagesFound => 'لا توجد رسائل.';

  @override
  String get adminflaggedMessage => 'رسالة معلّمة';

  @override
  String get adminresolveSafetyAlert => 'حل تنبيه الأمان';

  @override
  String get adminpreviewUnavailableForThisFile =>
      'المعاينة غير متاحة لنوع هذا الملف';

  @override
  String get adminsignedLinkCopied => 'نُسخ الرابط الموقّع.';

  @override
  String get admincopySignedLink => 'انسخ الرابط الموقّع';

  @override
  String get adminbanSuspendOrUnbanA => 'حظر مستخدم أو تعليقه أو إلغاء حظره';

  @override
  String get admintheServerModeratesByUser =>
      'يدير الخادم المحتوى حسب معرّف المستخدم: افتح ملفًا أو بلاغًا أو ';

  @override
  String get adminbanSuspend => 'حظر / تعليق';

  @override
  String get adminunban => 'إلغاء الحظر';

  @override
  String get adminapplyModeration => 'تطبيق الإشراف';

  @override
  String get adminidentityAndCompanyDocumentsAwaiting =>
      'مستندات هوية وشركة بانتظار المراجعة.';

  @override
  String get adminsignedDocumentPreviews => 'معاينات المستندات الموقّعة';

  @override
  String get jobsmyApplications => 'طلباتي';

  @override
  String get jobsjobApplications => 'طلبات الوظائف';

  @override
  String get jobsnoJobApplications => 'لا توجد طلبات وظائف.';

  @override
  String get jobsprojectProposals => 'مقترحات المشاريع';

  @override
  String get jobsnoProjectProposals => 'لا توجد مقترحات مشاريع.';

  @override
  String get jobsaboutThisOpportunity => 'عن هذه الفرصة';

  @override
  String get jobswithdrawApplication => 'اسحب الطلب';

  @override
  String get jobsapplyNow => 'قدّم الآن';

  @override
  String get jobsfilter => 'تصفية';

  @override
  String get jobsworkMode => 'نمط العمل';

  @override
  String get jobsreset => 'إعادة ضبط';

  @override
  String get jobsapplyFilters => 'تطبيق التصفية';

  @override
  String get jobsremoveFromSaved => 'إزالة من المحفوظات';

  @override
  String get jobssavedOpportunities => 'الفرص المحفوظة';

  @override
  String get jobssavedJobs => 'الوظائف المحفوظة';

  @override
  String get jobsnoSavedJobs => 'لا توجد وظائف محفوظة.';

  @override
  String get jobssavedProjects => 'المشاريع المحفوظة';

  @override
  String get jobsnoSavedProjects => 'لا توجد مشاريع محفوظة.';

  @override
  String get paymentssecureCheckout => 'دفع آمن';

  @override
  String get paymentspaymentIsCompletedOnThe =>
      'يكتمل الدفع على صفحة مزوّد الخدمة';

  @override
  String get paymentsopenCheckout => 'افتح صفحة الدفع';

  @override
  String get paymentscontinueToPayment => 'المتابعة إلى الدفع';

  @override
  String get paymentssponsorAJob => 'رعاية وظيفة';

  @override
  String get paymentspublishAJobFirstThen =>
      'انشر وظيفة أولًا ثم يمكنك رعايتها.';

  @override
  String get paymentsclosed => 'مغلق';

  @override
  String get paymentspayments => 'المدفوعات';

  @override
  String get paymentspaymentCenter => 'مركز المدفوعات';

  @override
  String get paymentsbalancesSubscriptionsPayoutsAndReceipts =>
      'الأرصدة والاشتراكات والمدفوعات والإيصالات من الخادم.';

  @override
  String get paymentspayoutMethods => 'طرق الصرف';

  @override
  String get paymentsaddPayoutMethod => 'أضف طريقة صرف';

  @override
  String get paymentspayoutRequests => 'طلبات الصرف';

  @override
  String get paymentsrequestPayout => 'اطلب صرفًا';

  @override
  String get paymentsaddAPayoutMethodTo => 'أضف طريقة صرف لطلب السحب.';

  @override
  String get paymentsbank => 'بنك';

  @override
  String get paymentswallet => 'محفظة';

  @override
  String get paymentsmakeThisTheDefaultMethod => 'اجعلها الطريقة الافتراضية';

  @override
  String get paymentsrequest => 'طلب';

  @override
  String get paymentsfeatureAnOpenJobIn =>
      'أبرز وظيفة مفتوحة في الرئيسية. تُشترى الرعاية لكل وظيفة وتُفعّل بعد تأكيد الدفع من المزوّد.';

  @override
  String get paymentstransactionHistory => 'سجل المعاملات';

  @override
  String get profileeditProfile => 'تعديل الملف';

  @override
  String get profileuploadProfilePhoto => 'ارفع صورة الملف';

  @override
  String get profilecreatePost => 'أنشئ منشورًا';

  @override
  String get profileuploadPortfolioMedia => 'ارفع وسائط المعرض';

  @override
  String get profilemediaPortfolio => 'الوسائط / المعرض';

  @override
  String get profileuploadMedia => 'ارفع وسائط';

  @override
  String get profiledownloadFile => 'نزّل الملف';

  @override
  String get profileexclusiveHiringDashboardUnlimitedPosts =>
      'لوحة توظيف حصرية ومنشورات وعروض غير محدودة وترشيحات مرشحين ومطابقة كاملة لفريق المشروع.';

  @override
  String get profilesubmittedForReviewPending =>
      'أُرسل للمراجعة · قيد الانتظار';

  @override
  String get profilesubmitForReview => 'أرسل للمراجعة';

  @override
  String get profilecommercialRegistration => 'السجل التجاري';

  @override
  String get profiletaxSupportingDocuments => 'المستندات الضريبية / الداعمة';

  @override
  String get profilebothCategoriesAreRequiredDocuments =>
      'الفئتان مطلوبتان. تُرفع المستندات بأمان عند الإرسال.';

  @override
  String get profilesubmitCompanyVerification => 'أرسل توثيق الشركة';

  @override
  String get settings100 => '1.0.0';

  @override
  String get settingsflutter => 'Flutter';

  @override
  String get feedprojectOpportunity => 'فرصة مشروع';

  @override
  String get adminAction => 'الإجراء';

  @override
  String get adminDuration => 'المدة';

  @override
  String get adminUserId => 'معرّف المستخدم';

  @override
  String get adminModerationAction => 'إجراء الإشراف';

  @override
  String get adminReasonStored => 'السبب (محفوظ على الحساب)';

  @override
  String get adminReasonNoteAudit => 'السبب / ملاحظة (سجل التدقيق)';

  @override
  String get adminBanDurationDays => 'مدة الحظر بالأيام (فارغ = دائم)';

  @override
  String get adminResolutionStatus => 'حالة الحل';

  @override
  String get adminReviewNote => 'ملاحظة المراجعة';

  @override
  String get adminReviewNoteShared => 'ملاحظة المراجعة (تُشارك مع الحساب)';

  @override
  String get adminIdPhoto => 'صورة الهوية';

  @override
  String get adminSelfie => 'صورة شخصية';

  @override
  String get adminOutcome => 'النتيجة';

  @override
  String get adminReleaseEgp => 'تحرير (جنيه)';

  @override
  String get adminRefundEgp => 'استرداد (جنيه)';

  @override
  String get adminResolutionNoteAudit => 'ملاحظة الحل (سجل التدقيق)';

  @override
  String get adminNewStatus => 'الحالة الجديدة';

  @override
  String get adminProcessingNote => 'ملاحظة المعالجة';

  @override
  String get adminResponse => 'الرد';

  @override
  String get adminSendAnswerConfirm => 'إرسال هذه الإجابة؟';

  @override
  String get adminConsultationAnsweredNotice =>
      'يُخطَر المستخدم وتصبح الاستشارة مجابة. لا يمكن تعديل الإجابات من هذه الشاشة.';

  @override
  String get adminStatus => 'الحالة';

  @override
  String get paymentsAccountName => 'اسم الحساب';

  @override
  String get paymentsAccountNumber => 'رقم الحساب';

  @override
  String get paymentsLabel => 'التسمية';

  @override
  String get paymentsAmountEgp => 'المبلغ (جنيه)';

  @override
  String get paymentsNote => 'ملاحظة';

  @override
  String get paymentsPayoutMethod => 'طريقة الصرف';

  @override
  String get paymentsType => 'النوع';

  @override
  String get paymentsSponsoredJobAdvertisement => 'إعلان وظيفة مدفوع';

  @override
  String get sharedEgpHint => 'مثال: 5000';

  @override
  String get sharedUrlHint => 'https://…';

  @override
  String get onboardingAccountType => 'نوع الحساب';

  @override
  String get onboardingAddAnotherLink => 'أضف رابطًا آخر';

  @override
  String get onboardingEgyptianUniversities => 'جامعات مصرية';

  @override
  String get onboardingPhoneNumber => 'رقم الهاتف';

  @override
  String get onboardingRemoveDocument => 'إزالة المستند';

  @override
  String get onboardingRemoveLink => 'إزالة الرابط';

  @override
  String get onboardingSelectCountry => 'اختر الدولة';

  @override
  String get onboardingSelectGovernorate => 'اختر المحافظة';

  @override
  String get onboardingSelectMajor => 'اختر التخصص الدراسي';

  @override
  String get onboardingSelectWebsite => 'اختر الموقع';

  @override
  String get onboardingWebsiteName => 'اسم الموقع';

  @override
  String get companyAddAnotherRole => 'أضف دورًا آخر';

  @override
  String get companyAddRole => 'أضف دورًا';

  @override
  String get companyAdvanceStage => 'المرحلة التالية';

  @override
  String get companyContractTerms => 'شروط العقد والمسؤوليات';

  @override
  String get companyContractTitle => 'عنوان العقد';

  @override
  String get companyProjectBriefDeliverables =>
      'موجز المشروع والتسليمات المطلوبة';

  @override
  String get companyProjectTitle => 'عنوان المشروع';

  @override
  String get companyScopeDeliverables => 'النطاق والتسليمات';

  @override
  String get companyShareEgp => 'الحصة (جنيه)';

  @override
  String get hiringAll => 'الكل';

  @override
  String get hiringGraphicDesign => 'التصميم الجرافيكي';

  @override
  String get hiringUiUxDesign => 'تصميم واجهة وتجربة المستخدم';

  @override
  String get hiringIllustration => 'الرسم التوضيحي';

  @override
  String get hiringMotionDesign => 'تصميم الحركة';

  @override
  String get hiringPhotography => 'التصوير الفوتوغرافي';

  @override
  String get hiringWriting => 'الكتابة';

  @override
  String get jobsApplyForThisJob => 'التقديم على هذه الوظيفة؟';

  @override
  String get jobsSubmitProposal => 'أرسل عرضًا';

  @override
  String get workspaceRefresh => 'تحديث';

  @override
  String get workspaceNoteForClient => 'ملاحظة للعميل (اختياري)';

  @override
  String get workspaceReason => 'السبب';

  @override
  String get workspaceRequestDeadlineExtension => 'اطلب تمديد الموعد النهائي';

  @override
  String get workspaceWhatHappened => 'ماذا حدث؟';

  @override
  String get workspaceWhatShouldChange => 'ما الذي ينبغي تغييره؟';

  @override
  String get workspaceWhyMoreTime => 'لماذا تحتاج وقتًا أطول؟';

  @override
  String get messagesSearchPeople => 'ابحث عن أشخاص';

  @override
  String get messagesWhatHappenedOptional => 'ماذا حدث؟ (اختياري)';

  @override
  String get feedSearchTheFeed => 'ابحث في الرئيسية';

  @override
  String get profileProjectTitle => 'عنوان المشروع';

  @override
  String get profileWhatWouldYouLikeToShare => 'ماذا تريد أن تشارك؟';

  @override
  String get profileYourPost => 'منشورك';

  @override
  String get profileShareExperienceOptional => 'شارك تجربتك (اختياري)';

  @override
  String get profileWhatIsTheProblem => 'ما المشكلة؟';

  @override
  String get notificationsUnregisterDevice => 'إلغاء تسجيل الجهاز';

  @override
  String get searchProfessionalsSkillsCompanies =>
      'محترفون ومهارات وشركات وفرص';

  @override
  String get opportunitySpecialty => 'التخصص';

  @override
  String get opportunityEmploymentType => 'نوع التوظيف';

  @override
  String get opportunitySalaryPeriod => 'فترة الراتب';

  @override
  String get disputeWhatDoesFileShow => 'ماذا يُظهر هذا الملف؟ (اختياري)';

  @override
  String get workspaceRequestRevisionTitle => 'اطلب مراجعة';

  @override
  String onboardingLinksCount(int count) {
    return '$count/5';
  }

  @override
  String profileFileSizeKb(String size) {
    return '$size ك.ب';
  }

  @override
  String get adminMessagesAccessNotice =>
      'يُسجّل الوصول إلى هذه الرسائل في سجل الإشراف مع معرّف المشرف الخاص بك.';

  @override
  String adminMarkAlertConfirm(String status) {
    return 'تعليم التنبيه كـ$status؟';
  }

  @override
  String get adminReviewedDismissedNote =>
      'يُحفظ معرّف المشرف على التنبيه. استخدم «تمت المراجعة» عندما اتخذت إجراءً و«مستبعد» عندما كان التنبيه خاطئًا.';

  @override
  String adminResolveDisputeConfirm(String outcome) {
    return 'حل النزاع: $outcome؟';
  }

  @override
  String jobsApplyConfirm(String title) {
    return 'أنت على وشك التقديم على $title.';
  }

  @override
  String jobsTellApproach(String owner, String title) {
    return 'أخبر $owner كيف ستتعامل مع $title.';
  }

  @override
  String profileUseQuery(String query) {
    return 'استخدم \"$query\"';
  }

  @override
  String get hiringTheOwner => 'المالك';

  @override
  String get jobsJobLabel => 'وظيفة';

  @override
  String get jobsSearchHint => 'المسمى أو المهارة أو الشركة';

  @override
  String get jobsSaveJob => 'حفظ الوظيفة';

  @override
  String get commonRemove => 'إزالة';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonRequired => 'مطلوب';

  @override
  String get feedAddImage => 'أضف صورة';

  @override
  String get consultResponseHint => 'اكتب ردك...';

  @override
  String get consultCategory => 'الفئة';

  @override
  String get consultYourQuestion => 'سؤالك';

  @override
  String get messagesSearchMessages => 'ابحث في الرسائل';

  @override
  String get messagesWriteMessage => 'اكتب رسالة...';

  @override
  String get profileJobTitle => 'المسمى الوظيفي';

  @override
  String pleaseEnterLabel(String label) {
    return 'يرجى إدخال $label';
  }

  @override
  String get writeReply => 'اكتب ردًا...';

  @override
  String get sendReply => 'أرسل الرد';

  @override
  String get onboardingLegalCompanyName => 'الاسم القانوني للشركة';

  @override
  String get onboardingCompanyRegistrationNumber => 'رقم تسجيل الشركة';

  @override
  String get onboardingOfficialBusinessEmail =>
      'البريد الإلكتروني الرسمي للعمل';

  @override
  String get onboardingCompanyIndustry => 'مجال الشركة';

  @override
  String get onboardingAboutCompany => 'عن الشركة';

  @override
  String get onboardingCompanyWebsite => 'موقع الشركة';

  @override
  String get onboardingBioAboutMe => 'نبذة / عني';

  @override
  String get onboardingExperience => 'الخبرة';

  @override
  String get opportunityProjectDescription => 'وصف المشروع';

  @override
  String get opportunityJobDescription => 'وصف الوظيفة';

  @override
  String get opportunityRequiredSkills => 'المهارات المطلوبة';

  @override
  String get opportunitySkillsHint => 'Figma، تصميم واجهات';

  @override
  String get opportunityExpectedDeliverables => 'التسليمات المتوقعة';

  @override
  String get opportunityAdditionalRequirements => 'متطلبات إضافية';

  @override
  String get opportunityExperienceLevel => 'مستوى الخبرة';

  @override
  String get opportunityWorkLocation => 'مكان العمل';

  @override
  String get opportunityApplicationRequirements => 'متطلبات التقديم';

  @override
  String get opportunityTotalProjectFeeRequired =>
      'إجمالي قيمة المشروع (جنيه) · مطلوب';

  @override
  String get opportunitySalaryRequired => 'الراتب (جنيه) · مطلوب';

  @override
  String get workspaceProjectOpensOnOffer =>
      'يفتح المشروع هنا عند قبول عرض رسمي.';

  @override
  String get paymentsPromoteJobRequiresVerified =>
      'يلزم حساب صاحب عمل موثّق أو شركة نشطة في حزمة الأعمال برو لترويج وظيفة.';

  @override
  String get companyActiveBusinessSuitePro => 'نشط · حزمة الأعمال برو';

  @override
  String get workspaceHirerNoteOptional => 'أضف ملاحظة لصاحب العمل (اختياري)';

  @override
  String get paymentsAgreedPriceEgp => 'السعر المتفق عليه (جنيه)';

  @override
  String get onboardingAllowCamera =>
      'اسمح بالوصول إلى الكاميرا لالتقاط صورة التحقق.';

  @override
  String get jobsApplicationSubmitted => 'تم إرسال الطلب.';

  @override
  String get jobsApplicationWithdrawn => 'تم سحب الطلب.';

  @override
  String get adminApprovePayoutConfirm => 'اعتماد هذا الصرف؟';

  @override
  String get adminApproveVerificationConfirm => 'اعتماد التوثيق؟';

  @override
  String get adminBanReportedAuthorConfirm => 'حظر الكاتب المُبلَّغ عنه؟';

  @override
  String get adminBanUserConfirm => 'حظر هذا المستخدم؟';

  @override
  String get messagesNoPaymentDetails =>
      'لا يُسمح ببيانات البنك أو البطاقة أو الدفع في الرسائل.';

  @override
  String get paymentsCheckoutNewTab =>
      'فُتحت صفحة الدفع في تبويب جديد. أكمل الدفع مع المزوّد.';

  @override
  String get paymentsCheckoutBrowser => 'فُتحت صفحة الدفع في متصفحك.';

  @override
  String get profileChooseFileUnder2Mb =>
      'اختر ملفًا غير فارغ أقل من 2 ميغابايت.';

  @override
  String get paymentsChoosePublishedJob =>
      'اختر وظيفة منشورة قبل شراء الترويج.';

  @override
  String get authContinueToTerms => 'المتابعة إلى الشروط والأحكام';

  @override
  String get workspaceContractsPayments => 'العقود والمدفوعات';

  @override
  String get noticeCouldNotLoadApplications => 'تعذّر تحميل الطلبات.';

  @override
  String get noticeCouldNotLoadBlockedUsers =>
      'تعذّر تحميل المستخدمين المحظورين.';

  @override
  String get noticeCouldNotLoadConsultations => 'تعذّر تحميل الاستشارات.';

  @override
  String get noticeCouldNotLoadConversations => 'تعذّر تحميل المحادثات.';

  @override
  String get noticeCouldNotLoadFreelancers => 'تعذّر تحميل المستقلين.';

  @override
  String get noticeCouldNotLoadJobs => 'تعذّر تحميل الوظائف.';

  @override
  String get noticeCouldNotLoadMoreTransactions =>
      'تعذّر تحميل المزيد من المعاملات.';

  @override
  String get noticeCouldNotLoadNotifications => 'تعذّر تحميل الإشعارات.';

  @override
  String get noticeCouldNotLoadProjects => 'تعذّر تحميل المشاريع.';

  @override
  String get noticeCouldNotLoadReceipts => 'تعذّر تحميل الإيصالات.';

  @override
  String get noticeCouldNotLoadSavedOpportunities =>
      'تعذّر تحميل الفرص المحفوظة.';

  @override
  String get noticeCouldNotLoadSavedPosts => 'تعذّر تحميل المنشورات المحفوظة.';

  @override
  String get noticeCouldNotLoadSavedTalent => 'تعذّر تحميل المواهب المحفوظة.';

  @override
  String get noticeCouldNotLoadSearchResults => 'تعذّر تحميل نتائج البحث.';

  @override
  String get noticeCouldNotLoadBusinessSuite =>
      'تعذّر تحميل حزمة الأعمال. تحقق من اتصالك.';

  @override
  String get noticeCouldNotLoadConsultationDashboard =>
      'تعذّر تحميل لوحة الاستشارات.';

  @override
  String get noticeCouldNotLoadConversation => 'تعذّر تحميل هذه المحادثة.';

  @override
  String get noticeCouldNotLoadDispute =>
      'تعذّر تحميل هذا النزاع. تحقق من اتصالك.';

  @override
  String get noticeCouldNotLoadProfile => 'تعذّر تحميل هذا الملف.';

  @override
  String get noticeCouldNotLoadProject =>
      'تعذّر تحميل هذا المشروع. تحقق من اتصالك.';

  @override
  String get noticeCouldNotLoadYourApplications => 'تعذّر تحميل طلباتك.';

  @override
  String get noticeCouldNotLoadYourDevices => 'تعذّر تحميل أجهزتك.';

  @override
  String get noticeCouldNotLoadYourJobs => 'تعذّر تحميل وظائفك.';

  @override
  String get noticeCouldNotLoadYourOpportunities => 'تعذّر تحميل فرصك.';

  @override
  String get noticeCouldNotLoadYourPayments =>
      'تعذّر تحميل مدفوعاتك. تحقق من اتصالك.';

  @override
  String get noticeCouldNotLoadTeamContracts =>
      'تعذّر تحميل عقود فريقك. تحقق من اتصالك.';

  @override
  String get noticeCouldNotLoadWorkspace =>
      'تعذّر تحميل مساحة عملك. تحقق من اتصالك.';

  @override
  String get noticeCouldNotOpenMediaPicker =>
      'تعذّر فتح منتقي الوسائط. حاول مجددًا.';

  @override
  String get noticeCouldNotRepost => 'تعذّرت إعادة النشر.';

  @override
  String get noticeCouldNotSaveFile => 'تعذّر حفظ الملف.';

  @override
  String get noticeCouldNotSaveOpportunity => 'تعذّر حفظ الفرصة. حاول مجددًا.';

  @override
  String get noticeCouldNotSavePost => 'تعذّر حفظ المنشور.';

  @override
  String get noticeSavedLocally =>
      'تعذّر الحفظ على الخادم. احتفظنا بالتغييرات محليًا.';

  @override
  String get noticeCouldNotSearchPeople => 'تعذّر البحث عن أشخاص.';

  @override
  String get noticeCouldNotSubmitVerification => 'تعذّر إرسال التوثيق.';

  @override
  String get noticeCouldNotUpdateLike => 'تعذّر تحديث الإعجاب.';

  @override
  String get messagesCreateConversationFrom =>
      'أنشئ محادثة من ملف موهبة أو رسالة أو صفحة التوظيف.';

  @override
  String get workspaceDeliverableApproved => 'تم اعتماد التسليم.';

  @override
  String get workspaceDeliverableSubmitted => 'أُرسل التسليم للمراجعة.';

  @override
  String get hireDiscoverCreatives => 'اكتشف مبدعين قد ترغب في العمل معهم.';

  @override
  String get workspaceDisputeOpenedFrozen =>
      'فُتح النزاع. إجراءات مساحة العمل مجمّدة.';

  @override
  String get paymentsEnterPositiveAmount => 'أدخل مبلغًا موجبًا.';

  @override
  String get profileEnterProjectTitleAttachment =>
      'أدخل عنوان المشروع واختر مرفقًا.';

  @override
  String get paymentsEnterValidPrice => 'أدخل سعرًا صالحًا.';

  @override
  String get adminEnterUserId => 'أدخل معرّف المستخدم.';

  @override
  String get workspaceEscrowEmpty =>
      'يظهر تمويل الضمان والإيصالات عند وجود مشروع نشط.';

  @override
  String get workspaceEvidenceAdded => 'أُضيف الدليل.';

  @override
  String get companyExpirationRenewal => 'انتهاء الاشتراك / التجديد: —';

  @override
  String get hireExploreSpecialists =>
      'استكشف المبدعين المتخصصين واعثر على المطابقة المثالية.';

  @override
  String get workspaceExtensionRequested => 'طُلب التمديد.';

  @override
  String get messagesNoExternalContacts =>
      'لا يُسمح ببيانات التواصل الخارجية في الرسائل.';

  @override
  String get paymentsFreelancerNet => 'صافي أرباح المستقل (94%)';

  @override
  String get consultGetGuidance => 'احصل على إرشاد من فريق ووركفوليو.';

  @override
  String get profileImageUploadNotConnected => 'رفع الصور غير متصل بعد.';

  @override
  String get feedInterestedCheck => 'مهتم ✓';

  @override
  String get messagesKeepChatsPrivate =>
      'حافظ على خصوصية المحادثات: لا تشارك بيانات التواصل أو الهاتف أو البنك.';

  @override
  String get companyLegalVerificationBeforePayment =>
      'يجب اعتماد توثيق الشركة القانوني قبل الدفع.';

  @override
  String get commonLinkCopied => 'نُسخ الرابط.';

  @override
  String get companyLockedLegalApproval => 'مغلق · يلزم اعتماد قانوني';

  @override
  String get onboardingMajorFieldOfStudy => 'التخصص الدراسي / مجال الدراسة';

  @override
  String get companyRecruitmentDescription =>
      'أدر التوظيف واكتشف المرشحين وجمّع فرق المشاريع.';

  @override
  String get adminMarkPayoutPaidConfirm => 'تعليم الصرف كمدفوع؟';

  @override
  String get messagesUnavailableConversation =>
      'المراسلة غير متاحة لهذه المحادثة.';

  @override
  String get paymentsNoCheckoutLink => 'لم يُرجع رابط الدفع.';

  @override
  String get consultNoConsultationsFilter => 'لا توجد استشارات في هذا التصفية.';

  @override
  String get adminNoDisputesFilter => 'لا توجد نزاعات في هذا التصفية.';

  @override
  String get adminNoFeedbackFilter => 'لا توجد ملاحظات في هذا التصفية.';

  @override
  String get profileNoFilesUploaded => 'لم تُرفع ملفات بعد.';

  @override
  String get jobsNoJobsFound => 'لا توجد وظائف.';

  @override
  String get adminNoPayoutRequestsFilter => 'لا توجد طلبات صرف في هذا التصفية.';

  @override
  String get profileNoPhotosUploaded => 'لم تُرفع صور بعد.';

  @override
  String get adminNoReportsFilter => 'لا توجد بلاغات في هذا التصفية.';

  @override
  String get adminNoSafetyAlertsFilter =>
      'لا توجد تنبيهات أمان في هذا التصفية.';

  @override
  String get adminNoVerificationRequestsFilter =>
      'لا توجد طلبات توثيق في هذا التصفية.';

  @override
  String get workspaceOfferAccepted => 'قُبل العرض. مساحة عمل المشروع مفتوحة.';

  @override
  String get workspaceOfferDeclined => 'رُفض العرض.';

  @override
  String get workspaceOfferSent => 'أُرسل العرض.';

  @override
  String get workspaceOfferWithdrawn => 'سُحب العرض.';

  @override
  String get companyOnlyCompanyAccountsSubscribe =>
      'يمكن لحسابات الشركات فقط الاشتراك في حزمة الأعمال برو.';

  @override
  String get workspaceOpenDisputeHint =>
      'افتح نزاعًا من مشروع نشط عند الاعتراض على تسليم أو دفع.';

  @override
  String get workspaceOpenEscrowHint =>
      'افتح الضمان من تبويب المدفوعات في مساحة عمل المشروع.';

  @override
  String get messagesOpenToStart => 'افتح الرسائل لبدء محادثة.';

  @override
  String get paymentsPayoutMethodAdded => 'أُضيفت طريقة الصرف.';

  @override
  String get paymentsPayoutMethodRemoved => 'أُزيلت طريقة الصرف.';

  @override
  String get paymentsPayoutRequested => 'طُلب الصرف.';

  @override
  String get profilePhotoTooLarge =>
      'الصورة تتجاوز حد 2 ميغابايت للتخزين المحلي.';

  @override
  String get profilePhotoPreviewOnly =>
      'حُفظت معاينة الصورة لهذه الجلسة. الرفع الآمن غير متصل.';

  @override
  String get profilePortfolioAdded => 'أُضيف العمل إلى المعرض.';

  @override
  String get hirePostProjectDescription =>
      'انشر مشروعك واستكشف المبدعين المتخصصين واعثر على المطابقة المثالية.';

  @override
  String get profileAndPortfolio => 'الملف الشخصي والمعرض';

  @override
  String get profileDetailsCopied => 'نُسخت تفاصيل الملف إلى الحافظة.';

  @override
  String get profileUpdated => 'حُدّث الملف بنجاح.';

  @override
  String get jobsProposalSent => 'أُرسل العرض.';

  @override
  String get jobsProposalsAppearHere =>
      'تظهر هنا عروضك المرسلة إلى إعلانات المشاريع مع حالتها.';

  @override
  String get workspacePublishing => 'جارٍ النشر…';

  @override
  String get consultReadAndRespond => 'اقرأ السؤال وأرسل ردًا أدناه.';

  @override
  String get adminRejectPayoutConfirm => 'رفض هذا الصرف؟';

  @override
  String get adminRejectVerificationConfirm => 'رفض التوثيق؟';

  @override
  String get adminResolveReportConfirm => 'حل هذا البلاغ؟';

  @override
  String get consultReviewQuestions => 'راجع الأسئلة وأرسل ردًا.';

  @override
  String get workspaceRevisionRequested => 'طُلبت مراجعة.';

  @override
  String get messagesSafetyAlertRecorded => 'سُجّل تنبيه أمان في هذه المحادثة.';

  @override
  String get commonSaving => 'جارٍ الحفظ…';

  @override
  String get workspaceSelectDeadlineContinue =>
      'اختر موعدًا نهائيًا قبل المتابعة.';

  @override
  String get workspaceSelectDeadlinePublish => 'اختر موعدًا نهائيًا قبل النشر.';

  @override
  String get feedShareUpdatePlaceholder => 'شارك تحديثًا أو مشروعًا...';

  @override
  String get adminTakeDownContentConfirm => 'إزالة المحتوى المُبلَّغ عنه؟';

  @override
  String get onboardingTaxRegistrationDocs =>
      'التسجيل الضريبي / المستندات القانونية الداعمة';

  @override
  String get workspaceTeamContractAccepted => 'قُبل عقد الفريق.';

  @override
  String get workspaceTeamContractCancelled => 'أُلغي عقد الفريق.';

  @override
  String get workspaceTeamContractCreated => 'أُنشئ عقد الفريق.';

  @override
  String get workspaceTeamContractDeclined => 'رُفض عقد الفريق.';

  @override
  String get workspaceTeamContractSent => 'أُرسل عقد الفريق.';

  @override
  String get workspaceTeamRequestSent => 'أُرسل طلب الفريق.';

  @override
  String get paymentsAmountExceedsBalance => 'المبلغ يتجاوز رصيدك المتاح.';

  @override
  String get adminBanLifted => 'رُفع الحظر ويمكن للمستخدم تسجيل الدخول مجددًا.';

  @override
  String get adminReasonStoredOnAccount => 'يُحفظ السبب على الحساب.';

  @override
  String get adminReportedContentRemoved =>
      'يُحذف المحتوى المُبلَّغ عنه حذفًا ناعمًا ويختفي من التطبيق.';

  @override
  String get consultTeamNotAnswered => 'لم يجب الفريق بعد.';

  @override
  String get messagesConversationBlocked =>
      'هذه المحادثة غير متاحة لأن أحدكما حظر الآخر.';

  @override
  String get messagesConversationReported => 'تم الإبلاغ عن هذه المحادثة.';

  @override
  String get adminDecisionRecorded =>
      'يُسجّل هذا القرار على حساب المشرف الخاص بك.';

  @override
  String get paymentsCannotOpenLink =>
      'لا يمكن لهذا الجهاز فتح الروابط تلقائيًا. انسخ رابط الدفع أدناه.';

  @override
  String get messagesRejectedBySafety =>
      'رُفضت هذه الرسالة بواسطة فحوصات الأمان في ووركفوليو.';

  @override
  String get adminPayoutIrreversible =>
      'يسجّل هذا الدفع في دفتر الحسابات ويُخطر المستقل. لا يمكن التراجع عنه.';

  @override
  String get adminUnbanUserConfirm => 'إلغاء حظر هذا المستخدم؟';

  @override
  String get adminUserNotBanned => 'المستخدم غير محظور.';

  @override
  String get profileVerificationSubmittedPending =>
      'أُرسل التوثيق. حالتك قيد الانتظار.';

  @override
  String get paymentsCommission => 'عمولة ووركفوليو (6%)';

  @override
  String get adminNoPermission =>
      'ليس لديك إذن لعرض شاشات الإدارة أو بياناتها.';

  @override
  String get settingsNoBlockedUsers => 'لم تحظر أي شخص.';

  @override
  String get workspaceNoPublishedJobs => 'لم تنشر أي وظائف بعد.';

  @override
  String get workspaceNoPublishedProjects => 'لم تنشر أي مشاريع بعد.';

  @override
  String get companySubscriptionAlreadyActive =>
      'اشتراكك في حزمة الأعمال برو نشط بالفعل.';

  @override
  String get feedPostPublished => 'نُشر منشورك!';

  @override
  String get authSessionExpired => 'انتهت جلستك. سجّل الدخول مجددًا.';

  @override
  String get workspaceWeeklyOfferLimit => 'وصلت إلى الحد الأسبوعي للعروض.';

  @override
  String get adminAccessRestrictedFull =>
      'هذه المنطقة مخصّصة لمشرفي المنصة فقط. ليس لديك إذن لعرض شاشات الإدارة أو بياناتها.';

  @override
  String adminAccessRequired403(String message) {
    return 'الوصول مطلوب للمشرف (403): $message';
  }

  @override
  String adminSuspendUserDays(int days) {
    return 'تعليق هذا المستخدم لمدة $days أيام؟';
  }

  @override
  String get adminBanMessagePermanent =>
      'يُسجَّل خروج المستخدم من التطبيق حتى يلغي المشرف حظره. يُحفظ السبب على الحساب.';

  @override
  String get adminBanMessageDays =>
      'يُسجَّل خروج المستخدم من التطبيق حتى تنتهي مدة التعليق. يُحفظ السبب على الحساب.';

  @override
  String get adminBanLabel => 'حظر';

  @override
  String get adminSuspendLabel => 'تعليق';

  @override
  String deadlineLabel(String date) {
    return 'الموعد النهائي: $date';
  }

  @override
  String availableAmount(String amount) {
    return 'المتاح: $amount';
  }

  @override
  String totalProjectFee(String amount) {
    return 'إجمالي قيمة المشروع: $amount';
  }

  @override
  String commissionAmount(String amount) {
    return 'عمولة ووركفوليو (6%): $amount';
  }

  @override
  String freelancerNetEarnings(String amount) {
    return 'صافي أرباح المستقل (94%): $amount';
  }

  @override
  String netFreelancerEarnings(String amount) {
    return 'صافي أرباح المستقل (94%): $amount';
  }

  @override
  String perYear(String amount) {
    return '$amount / سنة';
  }

  @override
  String foundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا نتائج',
    );
    return '$_temp0';
  }

  @override
  String briefsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موجز',
      many: '$count موجزًا',
      few: '$count موجزات',
      two: 'موجزان',
      one: 'موجز واحد',
      zero: 'لا موجزات',
    );
    return '$_temp0';
  }

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اختيار',
      many: '$count اختيارًا',
      few: '$count اختيارات',
      two: 'اختياران',
      one: 'اختيار واحد',
      zero: 'لم يتم اختيار شيء',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يوم',
      many: 'منذ $count يومًا',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      many: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      many: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String showingFreelancersIn(String specialty) {
    return 'عرض المستقلين في $specialty.';
  }

  @override
  String noRecommendedFreelancersIn(String specialty) {
    return 'لا يوجد مستقلون موصى بهم في $specialty الآن.';
  }

  @override
  String websiteNumber(int number) {
    return 'الموقع $number';
  }

  @override
  String get timeJustNow => 'الآن';

  @override
  String get enumUnknown => 'غير معروف';

  @override
  String get enumUnverified => 'غير موثّق';

  @override
  String get enumPending => 'قيد الانتظار';

  @override
  String get enumVerified => 'موثّق';

  @override
  String get enumRejected => 'مرفوض';

  @override
  String get enumUser => 'مستخدم';

  @override
  String get enumOrganization => 'مؤسسة';

  @override
  String get enumApproved => 'معتمد';

  @override
  String get enumText => 'نص';

  @override
  String get enumProject => 'مشروع';

  @override
  String get enumRepost => 'إعادة نشر';

  @override
  String get enumLike => 'إعجاب';

  @override
  String get enumLove => 'حب';

  @override
  String get enumAppreciate => 'تقدير';

  @override
  String get enumLaugh => 'ضحك';

  @override
  String get enumPost => 'منشور';

  @override
  String get enumComment => 'تعليق';

  @override
  String get enumConversation => 'محادثة';

  @override
  String get enumOpen => 'مفتوح';

  @override
  String get enumReviewed => 'تمت المراجعة';

  @override
  String get enumDismissed => 'مستبعد';

  @override
  String get enumExternalContact => 'تواصل خارجي';

  @override
  String get enumPaymentDetails => 'بيانات دفع';

  @override
  String get enumUserReport => 'بلاغ مستخدم';

  @override
  String get enumOffer => 'عرض';

  @override
  String get enumSystem => 'نظام';

  @override
  String get enumFollow => 'متابعة';

  @override
  String get enumCommentReply => 'رد على تعليق';

  @override
  String get enumCommentReaction => 'تفاعل مع تعليق';

  @override
  String get enumJobApplication => 'طلب وظيفة';

  @override
  String get enumProjectApplication => 'طلب مشروع';

  @override
  String get enumApplicationUpdate => 'تحديث طلب';

  @override
  String get enumProjectInterest => 'اهتمام بمشروع';

  @override
  String get enumMessage => 'رسالة';

  @override
  String get enumVerification => 'توثيق';

  @override
  String get enumConsultation => 'استشارة';

  @override
  String get enumIos => 'iOS';

  @override
  String get enumAndroid => 'أندرويد';

  @override
  String get enumWeb => 'الويب';

  @override
  String get enumRemote => 'عن بُعد';

  @override
  String get enumOnsite => 'في الموقع';

  @override
  String get enumHybrid => 'هجين';

  @override
  String get enumFullTime => 'دوام كامل';

  @override
  String get enumPartTime => 'دوام جزئي';

  @override
  String get enumFreelance => 'عمل حر';

  @override
  String get enumContract => 'عقد';

  @override
  String get enumClosed => 'مغلق';

  @override
  String get enumSubmitted => 'مُسلَّم';

  @override
  String get enumReviewing => 'قيد المراجعة';

  @override
  String get enumAccepted => 'مقبول';

  @override
  String get enumWithdrawn => 'مسحوب';

  @override
  String get enumInProgress => 'قيد التنفيذ';

  @override
  String get enumApplications => 'الطلبات';

  @override
  String get enumShortlisted => 'القائمة القصيرة';

  @override
  String get enumInterviews => 'المقابلات';

  @override
  String get enumOffers => 'العروض';

  @override
  String get enumHired => 'تم التعيين';

  @override
  String get enumMatched => 'تمت المطابقة';

  @override
  String get enumContracted => 'متعاقد';

  @override
  String get enumDraft => 'مسودة';

  @override
  String get enumSent => 'مُرسَل';

  @override
  String get enumDeclined => 'معتذَر عنه';

  @override
  String get enumCancelled => 'ملغى';

  @override
  String get enumInvited => 'مدعو';

  @override
  String get enumUnfunded => 'غير ممول';

  @override
  String get enumHeld => 'محتجز';

  @override
  String get enumReleased => 'محرَّر';

  @override
  String get enumRefunded => 'مسترد';

  @override
  String get enumPartiallyRefunded => 'مسترد جزئياً';

  @override
  String get enumActive => 'نشط';

  @override
  String get enumRevisionRequested => 'طلب تعديل';

  @override
  String get enumCompleted => 'مكتمل';

  @override
  String get enumDisputed => 'متنازع عليه';

  @override
  String get enumResolvedRelease => 'محلول بالتحرير';

  @override
  String get enumResolvedRefund => 'محلول بالاسترداد';

  @override
  String get enumResolvedPartial => 'محلول جزئياً';

  @override
  String get enumProjectEscrow => 'ضمان مشروع';

  @override
  String get enumCompanySubscription => 'اشتراك شركة';

  @override
  String get enumSponsoredJob => 'وظيفة مروّجة';

  @override
  String get enumRequiresAction => 'يتطلب إجراء';

  @override
  String get enumSucceeded => 'ناجح';

  @override
  String get enumFailed => 'فشل';

  @override
  String get enumExpired => 'منتهي';

  @override
  String get enumReceived => 'مستلم';

  @override
  String get enumProcessed => 'معالَج';

  @override
  String get enumEscrowIn => 'إيداع ضمان';

  @override
  String get enumCommission => 'عمولة';

  @override
  String get enumFreelancerCredit => 'رصيد المستقل';

  @override
  String get enumClientRefund => 'استرداد العميل';

  @override
  String get enumPayoutPaid => 'دفعة مدفوعة';

  @override
  String get enumSubscription => 'اشتراك';

  @override
  String get enumSponsoredAd => 'إعلان مروّج';

  @override
  String get enumBank => 'بنك';

  @override
  String get enumWallet => 'محفظة';

  @override
  String get enumPaid => 'مدفوع';

  @override
  String get enumPendingPayment => 'بانتظار الدفع';

  @override
  String get enumCareerGuidance => 'توجيه مهني';

  @override
  String get enumContractsPayments => 'العقود والمدفوعات';

  @override
  String get enumProfilePortfolio => 'الملف والأعمال';

  @override
  String get enumPlatformSupport => 'دعم المنصة';

  @override
  String get enumOther => 'أخرى';

  @override
  String get enumAnswered => 'تمت الإجابة';

  @override
  String get enumSuggestion => 'اقتراح';

  @override
  String get enumBug => 'خلل';

  @override
  String get enumTriaged => 'قيد الفرز';

  @override
  String get enumResolved => 'محلول';

  @override
  String get enumIndividualTerms => 'الشروط الفردية';

  @override
  String get enumPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get enumCompanyTerms => 'شروط الشركات';

  @override
  String get enumOwner => 'مالك';

  @override
  String get enumAdmin => 'مشرف';

  @override
  String get enumMember => 'عضو';

  @override
  String get enumClient => 'عميل';

  @override
  String get enumFreelancer => 'مستقل';

  @override
  String get enumParticipant => 'مشارك';

  @override
  String get enumArbiter => 'محكّم';

  @override
  String get enumViewer => 'مشاهد';

  @override
  String get enumBlocked => 'محظور';

  @override
  String get enumMuted => 'مكتوم';

  @override
  String get enumBanned => 'محظور';

  @override
  String get enumSuspended => 'موقوف';

  @override
  String get enumPaused => 'متوقف مؤقتاً';

  @override
  String get enumTrialing => 'تجريبي';

  @override
  String get enumPastDue => 'متأخر';

  @override
  String get enumOverdue => 'متجاوز الموعد';

  @override
  String get enumQueued => 'في الانتظار';

  @override
  String get enumEscalated => 'تم التصعيد';

  @override
  String get enumExpiring => 'قارب الانتهاء';

  @override
  String get enumUnpaid => 'غير مدفوع';

  @override
  String get enumProcessing => 'قيد المعالجة';

  @override
  String get enumCanceled => 'ملغى';

  @override
  String get enumWarning => 'تحذير';

  @override
  String get enumError => 'خطأ';

  @override
  String get enumInfo => 'معلومة';

  @override
  String get enumLow => 'منخفض';

  @override
  String get enumMedium => 'متوسط';

  @override
  String get enumHigh => 'مرتفع';

  @override
  String get enumCritical => 'حرج';

  @override
  String get enumRead => 'مقروء';

  @override
  String get enumUnread => 'غير مقروء';

  @override
  String workspaceParties(String client, String freelancer) {
    return '$client (عميل) · $freelancer (مستقل)';
  }

  @override
  String workspaceContractSummary(
    String contract,
    String commission,
    String net,
  ) {
    return 'العقد $contract · العمولة $commission · الصافي $net';
  }

  @override
  String workspacePaymentStatus(String status) {
    return 'الدفع: $status';
  }

  @override
  String workspaceYourRole(String role) {
    return 'أنت $role';
  }

  @override
  String workspaceSubmittedOn(String date) {
    return 'سُلِّم في $date';
  }

  @override
  String workspaceReviewNote(String note) {
    return 'ملاحظة المراجعة: $note';
  }

  @override
  String workspaceProposedDeadline(String date) {
    return 'مقترح: $date';
  }

  @override
  String workspacePaymentAmountStatus(String amount, String status) {
    return '$amount · الدفع $status';
  }

  @override
  String workspaceOfferParties(String sender, String recipient) {
    return 'من $sender إلى $recipient';
  }

  @override
  String workspaceOfferAmountSummary(
    String amount,
    String commission,
    String net,
  ) {
    return '$amount · العمولة $commission · الصافي $net';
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
    return 'عرض رسمي · $name';
  }

  @override
  String workspaceOfferDialogEditTitle(String name) {
    return 'تعديل العرض · $name';
  }

  @override
  String get workspaceProjectProposal => 'طلب مشروع';

  @override
  String get workspaceDisputeTitle => 'نزاع على مساحة العمل';

  @override
  String disputeViewerRole(String role) {
    return 'دور المشاهد: $role';
  }

  @override
  String disputeWorkspaceMeta(String title, String amount) {
    return 'مساحة العمل: $title · $amount';
  }

  @override
  String disputeEvidenceFile(String name) {
    return 'ملف: $name';
  }

  @override
  String get commonSender => 'المرسل';

  @override
  String get commonRecipient => 'المستلم';

  @override
  String get commonCompany => 'الشركة';

  @override
  String get commonTeamMember => 'عضو الفريق';

  @override
  String get commonApplicant => 'متقدم';

  @override
  String get commonCreative => 'مبدع';

  @override
  String get commonJob => 'وظيفة';

  @override
  String get commonTeamRequest => 'طلب فريق';

  @override
  String get commonUser => 'مستخدم';

  @override
  String get workspaceTeamContractTitle => 'عقد فريق';

  @override
  String workspaceMyResponse(String label) {
    return 'ردّي: $label';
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
  String get companyDashboard => 'لوحة تحكم الشركة';

  @override
  String companyDashboardNamed(String name) {
    return 'لوحة تحكم $name';
  }

  @override
  String companyMemberViewDescription(String role) {
    return 'عرض الشركة بصفتك $role: اطّلع على مسار التوظيف والمواهب الموصى بها. الإدارة متاحة للمالكين والمشرفين فقط.';
  }

  @override
  String companyMoveToStage(String stage) {
    return 'نقل إلى $stage';
  }

  @override
  String companyRecommendationStats(String rating, int reviews, int projects) {
    String _temp0 = intl.Intl.pluralLogic(
      reviews,
      locale: localeName,
      other: '$reviews مراجعة',
      many: '$reviews مراجعة',
      few: '$reviews مراجعات',
      two: 'مراجعتان',
      one: 'مراجعة واحدة',
      zero: 'لا مراجعات',
    );
    String _temp1 = intl.Intl.pluralLogic(
      projects,
      locale: localeName,
      other: '$projects مشروع',
      many: '$projects مشروعاً',
      few: '$projects مشاريع',
      two: 'مشروعان',
      one: 'مشروع واحد',
      zero: 'لا مشاريع',
    );
    return '$rating · $_temp0 · $_temp1';
  }

  @override
  String get companyNewTalent => 'جديد';

  @override
  String companyTotalContractValue(String amount) {
    return 'إجمالي قيمة العقد: $amount';
  }

  @override
  String adminVerificationMeta(String type, String id, String date) {
    return '$type · $id · سُلِّم في $date';
  }

  @override
  String adminReviewNoteValue(String note) {
    return 'ملاحظة المراجعة: $note';
  }

  @override
  String adminVerificationApproveMessage(String name) {
    return 'يمنح هذا $name حالة موثّق. يُسجَّل القرار ويُبلَّغ الحساب.';
  }

  @override
  String adminVerificationRejectMessage(String name) {
    return 'يعلّم هذا $name كمرفوض. أضف ملاحظة ليعرف الحساب ما يجب إصلاحه.';
  }

  @override
  String adminAnswerValue(String answer) {
    return 'الإجابة: $answer';
  }

  @override
  String adminExistingAnswer(String answer) {
    return 'الإجابة الحالية: $answer';
  }

  @override
  String adminReportTitle(String type) {
    return 'بلاغ $type';
  }

  @override
  String adminReportTarget(String id, String date) {
    return 'الهدف $id · أُبلغ في $date';
  }

  @override
  String adminPreviousAction(String action) {
    return 'الإجراء السابق: $action';
  }

  @override
  String get adminReportedAuthorBannedPermanently =>
      'صاحب المحتوى المُبلَّغ عنه محظور نهائياً. السبب محفوظ على الحساب.';

  @override
  String adminReportedAuthorBannedDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يوماً',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return 'صاحب المحتوى المُبلَّغ عنه محظور لمدة $_temp0. السبب محفوظ على الحساب.';
  }

  @override
  String adminSafetyMeta(String sender, String reporter, String date) {
    return 'المرسل $sender · المُبلِّغ $reporter · $date';
  }

  @override
  String adminQuotedExcerpt(String excerpt) {
    return '«$excerpt»';
  }

  @override
  String adminSenderId(String id) {
    return 'المرسل $id';
  }

  @override
  String adminMessageKind(String kind) {
    return '($kind)';
  }

  @override
  String adminPayoutMeta(String amount, String method, String date) {
    return '$amount · الوسيلة $method · $date';
  }

  @override
  String adminDisputeMeta(String reason, String date) {
    return '$reason · فُتح في $date';
  }

  @override
  String adminDisputeAmounts(String release, String refund) {
    return 'تحرير $release · استرداد $refund';
  }

  @override
  String adminDisputeAmountsMustMatch(String amount) {
    return 'يجب أن يكون المبلغان موجبين ومجموعهما $amount.';
  }

  @override
  String adminDisputeReleaseMessage(String amount) {
    return 'يتلقى المستقل $amount. تُعلَّم مساحة العمل كمكتملة.';
  }

  @override
  String adminDisputeRefundMessage(String amount) {
    return 'يُسترد للعميل $amount. تُلغى مساحة العمل.';
  }

  @override
  String adminDisputePartialMessage(String release, String refund) {
    return 'تحرير $release واسترداد $refund. تُعلَّم مساحة العمل كمكتملة.';
  }

  @override
  String adminWorkspaceAmount(String amount) {
    return 'مبلغ مساحة العمل $amount';
  }

  @override
  String adminUserBannedReason(String reason) {
    return 'تم حظر المستخدم: $reason';
  }

  @override
  String adminBanExpires(String date) {
    return 'ينتهي $date';
  }

  @override
  String get adminDocumentLabel => 'مستند';

  @override
  String get commonGuest => 'ضيف';

  @override
  String get commonFeedback => 'ملاحظات';

  @override
  String adminReportWillBeMarked(String status) {
    return 'سيُعلَّم البلاغ كـ$status.';
  }

  @override
  String adminParticipantsNames(String names) {
    return 'المشاركون: $names';
  }

  @override
  String get commonNone => 'لا أحد';

  @override
  String adminPayoutMovesTo(String status) {
    return 'ينتقل الطلب إلى $status ويُبلَّغ المستقل.';
  }

  @override
  String get adminRecordResolution => 'تسجيل الحل';

  @override
  String get feedPostSaved => 'تم حفظ المنشور';

  @override
  String get feedPostUnsaved => 'أُزيل المنشور من المحفوظات';

  @override
  String get feedPostCopied => 'نُسخ المنشور';

  @override
  String get feedReportSubmitted => 'أُرسل البلاغ للمراجعة';

  @override
  String feedSharePostText(String author, String body) {
    return '$author على Workfolio: $body';
  }

  @override
  String get feedInterestRemoved => 'أُزيل الاهتمام';

  @override
  String get feedInterestExpressed => 'أعربت عن اهتمامك بهذا المشروع';

  @override
  String feedRepostedBy(String author) {
    return 'أعاد $author النشر';
  }

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingAfternoon => 'مساء الخير';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting، $name 👋';
  }

  @override
  String get adminDashboard => 'لوحة التحكم';

  @override
  String consultResponseDate(String date) {
    return 'تاريخ الرد · $date';
  }

  @override
  String jobsInterestedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهتم',
      many: '$count مهتماً',
      few: '$count مهتمين',
      two: 'مهتمان',
      one: 'مهتم واحد',
      zero: 'لا مهتمين',
    );
    return '$_temp0';
  }

  @override
  String jobsRequiredSkills(String skills) {
    return 'المهارات المطلوبة: $skills';
  }

  @override
  String jobsDeliverablesValue(String value) {
    return 'المخرجات: $value';
  }

  @override
  String jobsExperienceValue(String value) {
    return 'الخبرة: $value';
  }

  @override
  String jobsApplicationStatus(String status) {
    return 'حالة الطلب: $status';
  }

  @override
  String get jobsSponsored => 'مروّج';

  @override
  String jobsSponsoredUntil(String date) {
    return 'مروّج حتى $date';
  }

  @override
  String jobsSponsorshipExpired(String date) {
    return 'انتهى الترويج في $date';
  }

  @override
  String get jobsNotSponsored => 'غير مروّج';

  @override
  String get commonHirer => 'مستقطِب';

  @override
  String paymentsSummaryMeta(String currency, String percent) {
    return 'العملة $currency · العمولة $percent%';
  }

  @override
  String paymentsActiveUntil(String date) {
    return 'نشط حتى $date';
  }

  @override
  String get paymentsActiveUntilServerTermEnd =>
      'نشط حتى نهاية المدة من الخادم';

  @override
  String get paymentsNotSubscribed => 'غير مشترك';

  @override
  String paymentsStatus(String status) {
    return 'الحالة: $status';
  }

  @override
  String paymentsPayoutMethodTitle(String type) {
    return 'حساب $type';
  }

  @override
  String paymentsPayoutMethodMasked(String last4) {
    return '•••• $last4';
  }

  @override
  String get paymentsPayoutMethodDefault => 'افتراضي';

  @override
  String get paymentsEarningsOverview => 'نظرة على الأرباح';

  @override
  String get paymentsSpendingOverview => 'نظرة على الإنفاق';

  @override
  String paymentsPayoutMethodSummary(String type, String last4) {
    return '$type •••• $last4';
  }

  @override
  String get enumCompany => 'شركة';

  @override
  String get enumHirer => 'مستقطِب';

  @override
  String get enumIndividual => 'فرد';

  @override
  String profileAccountType(String type) {
    return 'نوع الحساب: $type';
  }

  @override
  String profileCategories(String categories) {
    return 'التصنيفات: $categories';
  }

  @override
  String profileHiringFor(String preference) {
    return 'التوظيف لـ: $preference';
  }

  @override
  String get profileVerificationRejected => 'مرفوض';

  @override
  String profileVerificationRejectedWithNote(String note) {
    return 'مرفوض: $note';
  }

  @override
  String profileLegalFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم اختيار $count مستند قانوني.',
      many: 'تم اختيار $count مستنداً قانونياً.',
      few: 'تم اختيار $count مستندات قانونية.',
      two: 'تم اختيار مستندين قانونيين.',
      one: 'تم اختيار مستند قانوني واحد.',
      zero: 'لم يتم اختيار مستندات قانونية.',
    );
    return '$_temp0';
  }

  @override
  String profileAwaitingPaymentStatus(String status) {
    return 'بانتظار الدفع · $status';
  }

  @override
  String profileSubscriptionStart(String date) {
    return 'بداية الاشتراك: $date';
  }

  @override
  String profileSubscriptionRenewal(String date) {
    return 'الانتهاء / التجديد: $date';
  }

  @override
  String profileRepostedPost(String author) {
    return 'أعاد $author نشر منشوره';
  }

  @override
  String get profilePinToProfile => 'تثبيت على الملف';

  @override
  String get profileUnpin => 'إلغاء التثبيت';

  @override
  String profileTools(String tools) {
    return 'الأدوات: $tools';
  }

  @override
  String timeShortMinutes(int count) {
    return '$count د';
  }

  @override
  String timeShortHours(int count) {
    return '$count س';
  }

  @override
  String timeShortDays(int count) {
    return '$count ي';
  }

  @override
  String messagesMessageBlocked(String reason) {
    return 'تم حظر الرسالة. $reason';
  }

  @override
  String messagesReportReference(String id) {
    return 'أُرسل البلاغ إلى Workfolio. المرجع $id.';
  }

  @override
  String workspaceOffersRemaining(int remaining, int limit) {
    return 'متبقي $remaining من $limit عرضاً هذا الأسبوع';
  }

  @override
  String workspaceOffersRemainingUsed(int remaining, int limit, int used) {
    return 'متبقي $remaining من $limit عرضاً هذا الأسبوع (استُخدم $used)';
  }

  @override
  String termsVersions(String terms, String privacy) {
    return 'نسخة الشروط $terms · نسخة الخصوصية $privacy';
  }

  @override
  String termsVersion(String version) {
    return 'النسخة $version';
  }

  @override
  String termsSectionNumber(int number, String title) {
    return '$number. $title';
  }

  @override
  String companyCurrentTermEnds(String date, String status) {
    return 'تنتهي المدة الحالية في $date · $status';
  }

  @override
  String get talentNoReviewsYet => 'لا مراجعات بعد';

  @override
  String talentReviewSummary(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مراجعة',
      many: '$count مراجعة',
      few: '$count مراجعات',
      two: 'مراجعتان',
      one: 'مراجعة واحدة',
    );
    return '$rating · $_temp0';
  }

  @override
  String get commonBlock => 'حظر';

  @override
  String get commonUnblock => 'إلغاء الحظر';

  @override
  String get onboardingSkipForNow => 'تخطٍ الآن';

  @override
  String get commonUntitled => 'بدون عنوان';

  @override
  String commonLabelValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String jobsDeadlineShort(String date) {
    return 'الموعد $date';
  }

  @override
  String companyApplicationsTitle(String title) {
    return 'الطلبات · $title';
  }

  @override
  String get commonDevice => 'جهاز';

  @override
  String get profileSharePortfolioHeader => 'الأعمال:';

  @override
  String profileShareProjectLine(String title) {
    return '• $title';
  }

  @override
  String get profileShareFooter => 'تمت المشاركة من Workfolio.';

  @override
  String get profileExperience => 'الخبرة';

  @override
  String get profileEducation => 'التعليم';

  @override
  String get profileLinks => 'روابط مهنية';

  @override
  String get commonReview => 'مراجعة';

  @override
  String get commonAccept => 'قبول';

  @override
  String get commonReject => 'رفض';

  @override
  String get profileWebsiteUrl => 'رابط الموقع';

  @override
  String profileNamedUrl(String name) {
    return 'رابط $name';
  }
}
