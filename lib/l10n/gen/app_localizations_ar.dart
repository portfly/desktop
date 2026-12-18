// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get logOutConfirm => 'تسجيل الخروج من Portfly على هذا الجهاز؟';

  @override
  String get loginWelcome => 'مرحبًا بعودتك';

  @override
  String get loginHint => 'سجّل الدخول باسم المستخدم أو رقم الهاتف';

  @override
  String get loginField => 'اسم المستخدم أو الهاتف';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordRepeat => 'تكرار كلمة المرور';

  @override
  String get passwordsDiffer => 'كلمتا المرور غير متطابقتين';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get noAccount => 'جديد على Portfly؟';

  @override
  String get haveAccount => 'لديك حساب بالفعل؟';

  @override
  String get verifyTitle => 'أكّد هويتك';

  @override
  String get methodTelegram => 'Telegram';

  @override
  String get methodTotp => 'تطبيق المصادقة';

  @override
  String get verifyTelegramHint => 'أدخل الرمز الذي أرسلناه إلى Telegram';

  @override
  String get verifyTotpHint => 'أدخل الرمز من تطبيق المصادقة';

  @override
  String get code => 'الرمز';

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String get codeSent => 'تم إرسال الرمز';

  @override
  String get useAnotherLogin => 'استخدام حساب آخر';

  @override
  String get signupTitle => 'انضم إلى Portfly';

  @override
  String get signupHint => 'ابحث عن عمل، وكوّن فريقًا، واعرض أعمالك';

  @override
  String get firstName => 'الاسم الأول';

  @override
  String get lastName => 'اسم العائلة';

  @override
  String get resetTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get resetHint => 'سنرسل رمزًا إلى حساب Telegram المرتبط بحسابك';

  @override
  String get resetCodeHint => 'أدخل الرمز من Telegram. إذا كنت تستخدم تطبيق المصادقة، فأدخل رمز الاسترداد بدلاً منه: سيتم إيقاف التطبيق.';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get newPassword => 'كلمة مرور جديدة';

  @override
  String get authenticatorCode => 'رمز المصادقة';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور. يمكنك تسجيل الدخول الآن.';

  @override
  String get errGeneric => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get errNetwork => 'لا يوجد اتصال بالخادم. تحقق من الإنترنت.';

  @override
  String get errUnauthorized => 'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errForbidden => 'ليس لديك صلاحية الوصول إلى هذا.';

  @override
  String get errNotFound => 'غير موجود.';

  @override
  String get errTooManyRequests => 'طلبات كثيرة جدًا. يرجى الانتظار قليلًا.';

  @override
  String get errServer => 'الخادم يواجه مشكلة. يرجى المحاولة قريبًا.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get save => 'حفظ';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get search => 'بحث';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get showMore => 'عرض المزيد';

  @override
  String get language => 'اللغة';

  @override
  String get minimize => 'تصغير';

  @override
  String get maximize => 'تكبير';

  @override
  String get restoreDown => 'استعادة الحجم';

  @override
  String get navPorts => 'البورتات';

  @override
  String get navTasks => 'المهام';

  @override
  String get navMessages => 'الرسائل';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get justNow => 'الآن';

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
      zero: 'منذ $count دقيقة',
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
      zero: 'منذ $count ساعة',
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
      zero: 'منذ $count يوم',
    );
    return '$_temp0';
  }

  @override
  String get phoneRequiredTitle => 'تحقق من هاتفك';

  @override
  String get phoneRequiredAction => 'فتح إعدادات الأمان';

  @override
  String get dateClear => 'مسح';

  @override
  String get dateToday => 'اليوم';

  @override
  String get datePreviousMonth => 'الشهر السابق';

  @override
  String get dateNextMonth => 'الشهر التالي';

  @override
  String get commonUsername => 'اسم المستخدم';

  @override
  String get commonAgreedAmount => 'المبلغ المتفق عليه';

  @override
  String get commonPaymentVerified => 'تم التحقق من الدفع';

  @override
  String commonMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو',
      many: '$count عضوًا',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
      zero: '$count عضو',
    );
    return '$_temp0';
  }

  @override
  String commonDueDate(String date) {
    return 'الموعد النهائي $date';
  }

  @override
  String get commonOpenPort => 'فتح البورت';

  @override
  String get commonRequestToJoin => 'طلب الانضمام';

  @override
  String get commonRole => 'الدور';

  @override
  String get commonEGFrontendEngineer => 'مثال: مطوّر واجهات أمامية';

  @override
  String get commonMessage => 'الرسالة';

  @override
  String get commonWhyYouAreA => 'لماذا أنت مناسب: الخبرة والتوفر والروابط';

  @override
  String get commonNoPhoneEMail => 'بدون هاتف أو بريد إلكتروني أو Telegram. ستتحدثون في دردشة البورت بعد القبول.';

  @override
  String commonPortPricePrice(String price) {
    return 'سعر البورت: $price';
  }

  @override
  String get commonDeliveryTime => 'مدة التسليم';

  @override
  String get commonDaysEG14 => 'بالأيام، مثال: 14';

  @override
  String get commonSendRequest => 'إرسال الطلب';

  @override
  String get commonAll => 'الكل';

  @override
  String get commonOpenToWork => 'متاح للعمل';

  @override
  String get commonPort => 'البورت';

  @override
  String get commonPriority => 'الأولوية';

  @override
  String get commonStatus => 'الحالة';

  @override
  String get commonToDo => 'للتنفيذ';

  @override
  String get commonInProgress => 'قيد التنفيذ';

  @override
  String get commonDone => 'مكتمل';

  @override
  String get commonAddToCandidates => 'إضافة إلى المرشحين';

  @override
  String get commonAccept => 'قبول';

  @override
  String get commonDecline => 'رفض';

  @override
  String get commonCopy => 'نسخ';

  @override
  String get commonManage => 'إدارة';

  @override
  String get commonYesterday => 'أمس';

  @override
  String get commonMembers => 'الأعضاء';

  @override
  String get commonOwner => 'المالك';

  @override
  String get commonMember => 'عضو';

  @override
  String get commonNoDescriptionYet => 'لا يوجد وصف بعد.';

  @override
  String get commonCompleted => 'مكتمل';

  @override
  String get commonAll2 => 'الكل';

  @override
  String get commonNotSet => 'غير محدد';

  @override
  String get commonUpload => 'رفع';

  @override
  String get commonOverview => 'نظرة عامة';

  @override
  String get commonAnalytics => 'الإحصائيات';

  @override
  String get commonType => 'النوع';

  @override
  String get commonImage => 'صورة';

  @override
  String get commonTitle => 'العنوان';

  @override
  String get commonDescription => 'الوصف';

  @override
  String get commonDocument => 'مستند';

  @override
  String commonPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص',
      many: '$count شخصًا',
      few: '$count أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
      zero: '$count شخص',
    );
    return '$_temp0';
  }

  @override
  String get commonTrafficSources => 'مصادر الزيارات';

  @override
  String get commonNewPort => 'بورت جديد';

  @override
  String get commonInReview => 'قيد المراجعة';

  @override
  String commonDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String get commonDueDate2 => 'الموعد النهائي';

  @override
  String get commonNoDueDate => 'بلا موعد نهائي';

  @override
  String get commonTeam => 'الفريق';

  @override
  String get commonProgress => 'التقدم';

  @override
  String get commonYou => 'أنت';

  @override
  String get commonInviteMember => 'دعوة عضو';

  @override
  String get commonStart => 'بدء';

  @override
  String commonDeleteName(String name) {
    return 'حذف $name؟';
  }

  @override
  String get commonCloseAndPayOut => 'الإغلاق والصرف';

  @override
  String get commonSignIn => 'تسجيل الدخول';

  @override
  String get commonNewTask => 'مهمة جديدة';

  @override
  String get commonBacklog => 'المهام المؤجلة';

  @override
  String get lightTheme => 'السمة الفاتحة';

  @override
  String get darkTheme => 'السمة الداكنة';

  @override
  String get fullScreen => 'ملء الشاشة';

  @override
  String get exitFullScreen => 'الخروج من ملء الشاشة';

  @override
  String get portfolioBadgeVerified => 'موثّق بالمستندات';

  @override
  String get portfolioBadgePremium => 'عضو Premium';

  @override
  String get homePlanPremium => 'Premium';

  @override
  String homePremiumUntil(String date) {
    return 'نشط حتى $date';
  }

  @override
  String confirmSolve(String problem) {
    return 'احسب للتأكيد: $problem';
  }

  @override
  String get confirmAnswer => 'الإجابة';

  @override
  String get trayOpen => 'فتح Portfly';

  @override
  String get trayQuit => 'إنهاء';

  @override
  String get desktopStillRunning => 'ما زال Portfly يعمل';

  @override
  String get desktopStillRunningHint => 'ستظهر الرسائل الجديدة هنا. لإغلاقه تمامًا، استخدم الأيقونة بجانب الساعة.';

  @override
  String updateAvailable(String version) {
    return 'يتوفر Portfly $version';
  }

  @override
  String updateInstall(String version) {
    return 'تثبيت $version';
  }

  @override
  String updateDownloading(String percent) {
    return 'جارٍ التنزيل $percent%';
  }

  @override
  String get updateInstalling => 'جارٍ التثبيت…';

  @override
  String get updateDownloadingPlain => 'جارٍ التنزيل…';

  @override
  String get updateFailed => 'تعذّر تثبيت التحديث. حاول مرة أخرى أو نزّله من portfly.me/download.';

  @override
  String get chatSearchHint => 'ابحث في البورتات والأعضاء';

  @override
  String get chatNoConversations => 'لا توجد محادثات بعد.';

  @override
  String chatNoMatches(String query) {
    return 'لا توجد محادثات تطابق «$query».';
  }

  @override
  String get chatNoConversationsTitle => 'لا توجد محادثات بعد';

  @override
  String get chatNoConversationsHint => 'لكل بورت دردشة للفريق. أنشئ بورتًا أو انضم إلى بورت لبدء الحديث مع الفريق.';

  @override
  String get chatPickTitle => 'اختر محادثة';

  @override
  String get chatPickHint => 'اختر بورتًا من القائمة لفتح دردشته.';

  @override
  String get chatCompleted => 'مكتمل';

  @override
  String get chatNoMessagesYet => 'لا توجد رسائل بعد';

  @override
  String get chatDeletedUser => 'مستخدم محذوف';

  @override
  String get chatPhoto => 'صورة';

  @override
  String chatPhotoFrom(String name) {
    return 'صورة من $name';
  }

  @override
  String get chatPhotoFromYou => 'صورة منك';

  @override
  String get chatImageFailed => 'تعذّر تحميل الصورة.';

  @override
  String get chatEdited => 'معدّل';

  @override
  String get chatEditing => 'تعديل الرسالة';

  @override
  String get chatReply => 'رد';

  @override
  String chatReplyingTo(String name) {
    return 'رد على $name';
  }

  @override
  String get chatCancelReply => 'إلغاء الرد';

  @override
  String get chatWriteHint => 'اكتب رسالة…';

  @override
  String get chatSend => 'إرسال';

  @override
  String get chatAttachImage => 'إرفاق صورة';

  @override
  String get chatRemoveImage => 'إزالة الصورة';

  @override
  String get chatImages => 'الصور';

  @override
  String get chatLoadOlder => 'تحميل الرسائل الأقدم';

  @override
  String get chatNoMessages => 'لا توجد رسائل.';

  @override
  String get chatSayHello => 'لا توجد رسائل بعد. ابدأ بالتحية!';

  @override
  String get chatClosedNote => 'هذا البورت مغلق. سجل الدردشة للقراءة فقط.';

  @override
  String get chatDeleteTitle => 'حذف هذه الرسالة؟';

  @override
  String get chatDeleteMessage => 'ستُحذف الرسالة لدى جميع من في البورت.';

  @override
  String get chatMessageDeleted => 'تم حذف الرسالة';

  @override
  String get chatTaskNoAccess => 'هذه المهمة غير معيّنة لك. يمكن لمالك البورت والمسؤولين والمكلّفين بها فقط فتحها.';

  @override
  String chatMemberYou(String name) {
    return '$name (أنت)';
  }

  @override
  String chatPortDue(String date) {
    return 'الموعد النهائي: $date';
  }

  @override
  String get chatOpenInPort => 'فتح في البورت';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رسالة غير مقروءة',
      many: '$count رسالة غير مقروءة',
      few: '$count رسائل غير مقروءة',
      two: 'رسالتان غير مقروءتين',
      one: 'رسالة واحدة غير مقروءة',
      zero: '$count رسالة غير مقروءة',
    );
    return '$_temp0';
  }

  @override
  String chatSizeBytes(String value) {
    return '$value بايت';
  }

  @override
  String chatSizeKb(String value) {
    return '$value كيلوبايت';
  }

  @override
  String chatSizeMb(String value) {
    return '$value ميغابايت';
  }

  @override
  String chatSizeGb(String value) {
    return '$value غيغابايت';
  }

  @override
  String get chatAttach => 'إرفاق';

  @override
  String get chatAttachFile => 'إرفاق ملف';

  @override
  String get chatPaste => 'لصق من الحافظة';

  @override
  String get chatCopied => 'تم النسخ';

  @override
  String get chatCopyFailed => 'تعذر النسخ';

  @override
  String get chatCopyText => 'نسخ النص';

  @override
  String get chatCopyImage => 'نسخ الصورة';

  @override
  String chatCopyFile(String name) {
    return 'نسخ $name';
  }

  @override
  String get notifUnread => 'غير المقروءة';

  @override
  String get notifMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get notifShowOlder => 'عرض الأقدم';

  @override
  String get notifCaughtUp => 'أنت على اطلاع بكل شيء';

  @override
  String get notifCaughtUpHint => 'لا توجد إشعارات غير مقروءة.';

  @override
  String get notifEmpty => 'لا توجد إشعارات بعد';

  @override
  String get notifEmptyHint => 'ستظهر هنا الدعوات والطلبات والعروض وتحديثات المهام.';

  @override
  String get portsSearchHint => 'بحث في البورتات';

  @override
  String get portsRoleOwner => 'المملوكة';

  @override
  String get portsRoleMember => 'المنضم إليها';

  @override
  String get portsEmptyTitle => 'لا توجد بورتات هنا';

  @override
  String get portsEmptyHint => 'جرّب فلترًا آخر أو أنشئ بورتًا جديدًا.';

  @override
  String get portStatusTrack => 'على المسار';

  @override
  String get portStatusRisk => 'معرّض للخطر';

  @override
  String get portVisibilityPublic => 'عام';

  @override
  String get portVisibilityLink => 'بالرابط';

  @override
  String get portVisibilityPrivate => 'خاص';

  @override
  String get portVisibilityPublicHint => 'مدرج في «استكشاف» ويمكن لأي شخص طلب الانضمام';

  @override
  String get portVisibilityLinkHint => 'غير مدرج، ويمكن لأي شخص لديه الرابط العرض والطلب';

  @override
  String get portVisibilityPrivateHint => 'فريقك فقط';

  @override
  String get portRoleAdmin => 'مسؤول';

  @override
  String portOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة مفتوحة',
      many: '$count مهمة مفتوحة',
      few: '$count مهام مفتوحة',
      two: 'مهمتان مفتوحتان',
      one: 'مهمة مفتوحة واحدة',
      zero: '$count مهمة مفتوحة',
    );
    return '$_temp0';
  }

  @override
  String get portNoOpenTasks => 'لا توجد مهام مفتوحة';

  @override
  String get portCreateAction => 'إنشاء البورت';

  @override
  String get portName => 'الاسم';

  @override
  String get portNameHint => 'مثال: إعادة تصميم تطبيق الجوال';

  @override
  String portPriceLabel(String currency) {
    return 'السعر، $currency';
  }

  @override
  String get portPriceHint => 'مثال: 1500';

  @override
  String get portOptional => 'اختياري';

  @override
  String get portDescriptionHint => 'الهدف والنطاق والروابط…';

  @override
  String get portVisibility => 'الظهور';

  @override
  String get portChat => 'دردشة البورت';

  @override
  String get portTabTimers => 'المؤقتات';

  @override
  String get portTabHiring => 'التوظيف';

  @override
  String get portTabDocuments => 'المستندات';

  @override
  String portOwnerLine(String name) {
    return 'المالك: $name';
  }

  @override
  String get portClosedNote => 'هذا البورت مغلق. يبقى سجله للقراءة فقط.';

  @override
  String get portAbout => 'عن هذا البورت';

  @override
  String get portPrice => 'السعر';

  @override
  String get portNoFixedPrice => 'بلا سعر ثابت';

  @override
  String get portHiringOpen => 'مفتوح';

  @override
  String get portHiringPaused => 'متوقف مؤقتًا';

  @override
  String get portHiringPausedButton => 'التوظيف متوقف مؤقتًا';

  @override
  String get portOpenRoles => 'الأدوار المطلوبة';

  @override
  String get portAnyRole => 'أي دور. أخبر المالك كيف يمكنك المساعدة.';

  @override
  String get portMyStatusRequest => 'تم إرسال الطلب، بانتظار المالك';

  @override
  String get portMyStatusCandidate => 'أنت ضمن المرشحين';

  @override
  String get portMyStatusRejected => 'تم رفض طلبك';

  @override
  String get portMyStatusInvited => 'تمت دعوتك إلى هذا البورت';

  @override
  String get portInvitationAccepted => 'انضممت إلى البورت';

  @override
  String get portViewOffer => 'الاطلاع على العرض';

  @override
  String get portRequestSent => 'تم إرسال الطلب';

  @override
  String get portJoinTitle => 'طلب الانضمام';

  @override
  String portJoinHint(String name) {
    return 'يراجع مالك $name طلبك.';
  }

  @override
  String portJoinPrice(String currency) {
    return 'سعرك، $currency';
  }

  @override
  String get portStatProgressHint => 'موزون بمستوى المهام';

  @override
  String get portStatOpen => 'المهام المفتوحة';

  @override
  String portStatOpenHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count في المهام المؤجلة',
      many: '$count في المهام المؤجلة',
      few: '$count في المهام المؤجلة',
      two: 'اثنتان في المهام المؤجلة',
      one: 'واحدة في المهام المؤجلة',
      zero: 'لا شيء في المهام المؤجلة',
    );
    return '$_temp0';
  }

  @override
  String get portStatReview => 'بانتظار المراجعة';

  @override
  String get portStatNothingWaiting => 'لا شيء بالانتظار';

  @override
  String get portPaid => 'مدفوع';

  @override
  String portPaidOf(String paid, String total) {
    return '$paid من $total';
  }

  @override
  String get portUpdated => 'آخر تحديث';

  @override
  String get portView => 'عرض';

  @override
  String get portOpenTasksAction => 'فتح المهام';

  @override
  String get portOnlyOwnerManages => 'يمكن لمالك البورت فقط إضافة الأعضاء أو إزالتهم';

  @override
  String get portInviteHint => 'يصله إشعار وينضم بعد القبول.';

  @override
  String get portInviteSend => 'إرسال الدعوة';

  @override
  String portInviteSent(String name) {
    return 'تم إرسال الدعوة إلى $name';
  }

  @override
  String get portUsernameHint => 'مثال: omar_haddad';

  @override
  String get portMemberTitle => 'المسمى';

  @override
  String portAgreed(String amount) {
    return 'المتفق عليه $amount';
  }

  @override
  String get portLockedUntilClose => 'مقفل حتى إغلاق البورت';

  @override
  String portAdminOn(String name) {
    return 'أصبح $name مسؤولًا';
  }

  @override
  String portAdminOff(String name) {
    return 'لم يعد $name مسؤولًا';
  }

  @override
  String get portRemove => 'إزالة';

  @override
  String portRemoveTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get portRemoveMessage => 'سيفقد الوصول إلى هذا البورت.';

  @override
  String portRemoved(String name) {
    return 'تمت إزالة $name';
  }

  @override
  String get portPendingInvites => 'دعوات معلّقة';

  @override
  String portInvitedAgo(String time) {
    return 'دُعي $time';
  }

  @override
  String get portWaiting => 'بالانتظار';

  @override
  String get portKeep => 'إبقاء';

  @override
  String get portInviteCancel => 'إلغاء الدعوة';

  @override
  String portInviteCancelTitle(String name) {
    return 'إلغاء دعوة $name؟';
  }

  @override
  String get portInviteCancelMessage => 'ستتوقف الدعوة عن العمل. يمكنك دعوته مرة أخرى لاحقًا.';

  @override
  String get portInviteCancelled => 'تم إلغاء الدعوة';

  @override
  String get portStageRequested => 'الطلبات';

  @override
  String get portStageCandidates => 'المرشحون';

  @override
  String get portStageAccepted => 'المقبولون';

  @override
  String get portStageRejected => 'المرفوضون';

  @override
  String get portStageRequestedEmpty => 'لا توجد طلبات جديدة.';

  @override
  String get portStageCandidatesEmpty => 'لا يوجد مرشحون بعد. أضف أشخاصًا من «الطلبات».';

  @override
  String get portStageAcceptedEmpty => 'لم يُقبل أحد بعد.';

  @override
  String get portStageRejectedEmpty => 'لا توجد طلبات مرفوضة.';

  @override
  String get portHiringStateClosed => 'هذا البورت مغلق، وانتهى التوظيف';

  @override
  String get portHiringStateOpen => 'التوظيف مفتوح، ويمكن للأشخاص طلب الانضمام';

  @override
  String get portHiringStatePaused => 'التوظيف متوقف مؤقتًا، لا طلبات جديدة';

  @override
  String get portPause => 'إيقاف مؤقت';

  @override
  String get portPauseTitle => 'إيقاف التوظيف مؤقتًا؟';

  @override
  String get portPauseMessage => 'لن يتمكن أحد من إرسال طلبات جديدة. تبقى الطلبات الحالية هنا.';

  @override
  String get portPauseConfirm => 'إيقاف التوظيف مؤقتًا';

  @override
  String get portHiringStartedToast => 'بدأ التوظيف';

  @override
  String get portHiringPausedToast => 'تم إيقاف التوظيف مؤقتًا';

  @override
  String get portApplicant => 'مقدّم الطلب';

  @override
  String portRequestedOn(String date) {
    return 'طُلب في $date';
  }

  @override
  String portAsked(String amount) {
    return 'المبلغ المطلوب $amount';
  }

  @override
  String portOfferBadge(String amount) {
    return 'عرض $amount، بالانتظار';
  }

  @override
  String get portReject => 'رفض';

  @override
  String portRejectTitle(String name) {
    return 'رفض $name؟';
  }

  @override
  String get portRejectMessage => 'سينتقل الطلب إلى «المرفوضون».';

  @override
  String portRejected(String name) {
    return 'تم رفض $name';
  }

  @override
  String get portReconsiderConfirm => 'إعادة النظر';

  @override
  String portReconsiderTitle(String name) {
    return 'إعادة النظر في $name؟';
  }

  @override
  String get portReconsiderMessage => 'سيعود الطلب إلى «الطلبات».';

  @override
  String portMovedToRequested(String name) {
    return 'تمت إعادة $name إلى «الطلبات»';
  }

  @override
  String portCandidateTitle(String name) {
    return 'إضافة $name إلى المرشحين؟';
  }

  @override
  String portCandidateMessage(String role) {
    return 'تقدّم بصفة $role.';
  }

  @override
  String portCandidateMessageOffer(String role) {
    return 'تقدّم بصفة $role. يمكنك بعدها إرسال عرض.';
  }

  @override
  String portAddedCandidate(String name) {
    return 'تمت إضافة $name إلى المرشحين';
  }

  @override
  String portAcceptTitle(String name) {
    return 'قبول $name؟';
  }

  @override
  String portAcceptMessage(String name, String port, String role) {
    return 'سينضم $name إلى $port بصفة $role.';
  }

  @override
  String portJoinedPort(String name, String port) {
    return 'انضم $name إلى $port';
  }

  @override
  String get portJoinedBadge => 'انضم إلى البورت';

  @override
  String get portOffer => 'عرض';

  @override
  String portOfferTitleOwner(String name) {
    return 'عرض لـ $name';
  }

  @override
  String portOfferTitleCandidate(String name) {
    return 'عرض من $name';
  }

  @override
  String portOfferForRole(String applicant, String port) {
    return '$applicant لـ $port';
  }

  @override
  String portOfferFrom(String name) {
    return 'من $name';
  }

  @override
  String get portOfferMake => 'تقديم عرض';

  @override
  String get portOfferChange => 'تعديل العرض';

  @override
  String get portOfferSend => 'إرسال العرض';

  @override
  String get portOfferSent => 'تم إرسال العرض';

  @override
  String get portOfferAsked => 'المطلوب';

  @override
  String get portOfferYourBid => 'عرضك';

  @override
  String get portOfferAgreed => 'المتفق عليه';

  @override
  String get portOfferPendingTitle => 'عرض معلّق';

  @override
  String get portOfferWaiting => 'بانتظار الرد';

  @override
  String portOfferWaitingFor(String name) {
    return 'بانتظار رد $name.';
  }

  @override
  String get portOfferClosedHint => 'هذا البورت مغلق، لذا لا يمكن إلا رفض العرض.';

  @override
  String portOfferAcceptHint(String port) {
    return 'اقبل للانضمام إلى $port. يُصرف المبلغ عند إغلاق البورت.';
  }

  @override
  String get portOfferAccept => 'قبول العرض';

  @override
  String portOfferJoined(String port) {
    return 'انضممت إلى $port';
  }

  @override
  String get portOfferDeclinedToast => 'تم رفض العرض';

  @override
  String get portOfferWithdraw => 'سحب';

  @override
  String get portOfferWithdrawnToast => 'تم سحب العرض';

  @override
  String get portOfferNone => 'لا يوجد عرض بعد. يراجع المالك المرشحين.';

  @override
  String get portOfferPayFirst => 'ادفع سعر البورت أولًا. يمكن إرسال العروض بعد التحقق من الدفع.';

  @override
  String portOfferAmount(String currency) {
    return 'المبلغ، $currency';
  }

  @override
  String portOfferAvailable(String amount) {
    return 'المتبقي من سعر البورت حتى $amount.';
  }

  @override
  String get portOfferNote => 'ملاحظة';

  @override
  String get portOfferNoteHint => 'النطاق والجدول الزمني والمراحل…';

  @override
  String get portOfferHistory => 'السجل';

  @override
  String get portOfferAccepted => 'مقبول';

  @override
  String get portOfferDeclined => 'مرفوض';

  @override
  String get portOfferWithdrawn => 'مسحوب';

  @override
  String get portOfferPending => 'معلّق';

  @override
  String portOfferAnswered(String created, String responded) {
    return '$created، تم الرد $responded';
  }

  @override
  String get portDocSearch => 'بحث بالاسم أو المفتاح';

  @override
  String portUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'جارٍ رفع $count…');
    return '$_temp0';
  }

  @override
  String portUploaded(String file, String key) {
    return 'تم رفع $file باسم $key';
  }

  @override
  String portDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف',
      many: '$count ملفًا',
      few: '$count ملفات',
      two: 'ملفان',
      one: 'ملف واحد',
      zero: '$count ملف',
    );
    return '$_temp0';
  }

  @override
  String get portDocEmptyTitle => 'لا توجد مستندات بعد';

  @override
  String get portDocEmptyHint => 'ارفع المواصفات أو الجداول أو ملفات PDF أو الصور مرة واحدة، ثم ناقشها في الدردشة باستخدام مفتاحها.';

  @override
  String get portDocEmptyClosed => 'هذا البورت مغلق ولا يحتوي على مستندات.';

  @override
  String portDocNoMatch(String query) {
    return 'لا توجد مستندات تطابق «$query».';
  }

  @override
  String get portDocKindSheet => 'جدول بيانات';

  @override
  String get portDocKindPdf => 'PDF';

  @override
  String portCopyKey(String key) {
    return 'نسخ $key';
  }

  @override
  String portKeyCopied(String key) {
    return 'تم نسخ $key، الصقه في الدردشة';
  }

  @override
  String portDownload(String name) {
    return 'تنزيل $name';
  }

  @override
  String get portDocOpenFailed => 'تعذّر فتح هذا الملف.';

  @override
  String get portDocDeleteMessage => 'ستعرض رسائل الدردشة التي تشير إلى هذا المستند أنه محذوف.';

  @override
  String portDocDeleted(String name) {
    return 'تم حذف $name';
  }

  @override
  String get portSettingsGeneral => 'عام';

  @override
  String get portSettingsJobPost => 'إعلان الوظيفة';

  @override
  String get portSettingsSaved => 'تم حفظ الإعدادات';

  @override
  String get portPriceVerifiedHint => 'سعر ثابت. يحصل الإعلان على «تم التحقق من الدفع» بعد دفعه.';

  @override
  String get portRolesHint => 'مفصولة بفواصل. يختار الأشخاص دورًا منها عند طلب الانضمام.';

  @override
  String get portRolesPlaceholder => 'مطوّر واجهات أمامية، مصمم';

  @override
  String get portPayment => 'الدفع';

  @override
  String portPay(String amount) {
    return 'دفع $amount';
  }

  @override
  String get portPayStarting => 'جارٍ البدء…';

  @override
  String portPayHintVerified(String amount) {
    return 'تم دفع $amount. يعرض الإعلان «تم التحقق من الدفع».';
  }

  @override
  String get portPayHintNothing => 'لم يُدفع أي مبلغ لهذا البورت.';

  @override
  String get portPayHintNoPrice => 'حدّد سعرًا أولًا ثم ادفعه للحصول على «تم التحقق من الدفع».';

  @override
  String get portPayHintSave => 'احفظ السعر الجديد قبل الدفع.';

  @override
  String portPayHintPay(String amount) {
    return 'ادفع $amount للحصول على «تم التحقق من الدفع» على الإعلان.';
  }

  @override
  String portPaymentWaiting(String amount, String time) {
    return 'بدأت دفعة بقيمة $amount $time، بانتظار تأكيد نظام الدفع.';
  }

  @override
  String portPaymentPaidOn(String created, String paid) {
    return '$created، دُفعت $paid';
  }

  @override
  String get portPaymentPending => 'معلّقة';

  @override
  String get portPaymentPaid => 'مدفوعة';

  @override
  String get portPaymentCancelled => 'ملغاة';

  @override
  String get portPaymentRefunded => 'مستردة';

  @override
  String get portCloseHint => 'يضع علامة «مكتمل» على البورت، ويدفع لكل عضو المبلغ المتفق عليه، ويعيد إليك الجزء غير المستخدم من السعر. لا يمكن التراجع عن هذا.';

  @override
  String get portCloseReview => 'مراجعة وإغلاق';

  @override
  String get portClosedPaid => 'تم دفع أجر الفريق. المال في رصيد الأرباح لديهم.';

  @override
  String get portTransferRefund => 'السعر غير المستخدم';

  @override
  String portFeeLine(String amount, String fee) {
    return '$amount، الرسوم $fee';
  }

  @override
  String portFee(String amount) {
    return 'الرسوم $amount';
  }

  @override
  String portCloseModalTitle(String name) {
    return 'إغلاق $name؟';
  }

  @override
  String get portCloseModalHint => 'سيُدفع للجميع أدناه من سعر البورت. لا يمكن التراجع عن هذا.';

  @override
  String get portCloseRefund => 'الجزء غير المستخدم من السعر';

  @override
  String get portCloseNothing => 'لم يُدفع أي مبلغ لهذا البورت، وسيوضع عليه علامة «مكتمل» فقط.';

  @override
  String portClosePaid(String amount) {
    return 'تم دفع $amount';
  }

  @override
  String portClosePaidFee(String paid, String percent, String total) {
    return 'تم دفع $paid، رسوم Portfly $percent% = $total';
  }

  @override
  String get portClosedToast => 'تم إغلاق البورت ودفع أجر الفريق';

  @override
  String get portDangerZone => 'منطقة الخطر';

  @override
  String get portDeleteHint => 'يحذف كل المهام والمستندات والدردشة والأعضاء وبيانات التوظيف. يجب إغلاق البورت الذي يحتوي على أموال مدفوعة أولًا.';

  @override
  String get portDeleteMessage => 'ستُحذف كل المهام والمستندات والدردشة والأعضاء وبيانات التوظيف. لا يمكن التراجع عن هذا.';

  @override
  String get portDeleteConfirm => 'حذف البورت';

  @override
  String get portUnsaved => 'لديك تغييرات غير محفوظة';

  @override
  String get portDiscard => 'تجاهل';

  @override
  String get portAnalyticsCompleted => 'المكتملة';

  @override
  String portAnalyticsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة في المجموع',
      many: '$count مهمة في المجموع',
      few: '$count مهام في المجموع',
      two: 'مهمتان في المجموع',
      one: 'مهمة واحدة في المجموع',
      zero: '$count مهمة في المجموع',
    );
    return '$_temp0';
  }

  @override
  String get portAnalyticsBugs => 'أعطال مفتوحة';

  @override
  String get portAnalyticsNoBugs => 'لا توجد أعطال مفتوحة';

  @override
  String get portAnalyticsFixBugs => 'أصلحها قبل الإصدار القادم';

  @override
  String get portNoPriceSet => 'لم يُحدَّد سعر';

  @override
  String get portAnalyticsByStatus => 'المهام حسب الحالة';

  @override
  String get portAnalyticsByStatusHint => 'اللوحة والمهام المؤجلة معًا';

  @override
  String get portAnalyticsWorkload => 'عبء العمل';

  @override
  String get portAnalyticsWorkloadHint => 'المهام المفتوحة لكل عضو، موزونة حسب المستوى';

  @override
  String portAnalyticsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count مفتوحة');
    return '$_temp0';
  }

  @override
  String get portAnalyticsByType => 'المهام حسب النوع';

  @override
  String get portAnalyticsByTypeHint => 'القصص والمهام والأعطال';

  @override
  String get portAnalyticsFunnel => 'مسار التوظيف';

  @override
  String get portAnalyticsFunnelHint => 'المتقدمون حسب المرحلة';

  @override
  String get portStatusReviewTask => 'مراجعة';

  @override
  String get portTypeStories => 'القصص';

  @override
  String get portTypeBugs => 'الأعطال';

  @override
  String get portCreateDiscardTitle => 'هل تريد تجاهل هذا المنفذ؟';

  @override
  String get portCreateDiscardHint => 'لن يتم حفظ ما أدخلته.';

  @override
  String get portCreateDiscard => 'تجاهل';

  @override
  String get portStepBasicsTitle => 'عمّ يدور هذا المنفذ؟';

  @override
  String get portStepBasicsHint => 'اختر اسمًا واضحًا وصِف الهدف.';

  @override
  String get portStepTermsTitle => 'السعر والموعد النهائي';

  @override
  String get portStepTermsHint => 'يمكنك تغييرهما لاحقًا.';

  @override
  String get portStepTeamTitle => 'من يمكنه رؤيته؟';

  @override
  String get portStepTeamHint => 'اختر مستوى الظهور والأدوار المطلوبة.';

  @override
  String portStepOf(String step, String total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get portNext => 'التالي';

  @override
  String get portPreview => 'معاينة';

  @override
  String portInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'خلال $count يومًا',
      few: 'خلال $count أيام',
      two: 'خلال يومين',
      one: 'خلال يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get portRolesLabel => 'الأدوار المطلوبة';

  @override
  String get portRoleAdd => 'إضافة دور';

  @override
  String get portRoleRemove => 'إزالة الدور';

  @override
  String portInvitedTo(String port) {
    return 'تمت دعوتك إلى $port';
  }

  @override
  String get portsAssignedToMe => 'المعيّنة لي';

  @override
  String get portsDueSoon => 'تستحق قريبًا';

  @override
  String get portsNoMyTasks => 'لا توجد مهام مفتوحة معيّنة لك.';

  @override
  String get portsSelectHint => 'اختر بورتًا لعرض ملخصه وفتحه.';

  @override
  String get portYourRole => 'دورك';

  @override
  String get portProfessions => 'المهن';

  @override
  String get portSkills => 'المهارات';

  @override
  String get portProfessionsSearch => 'بحث في المهن…';

  @override
  String get portSkillsSearch => 'بحث في المهارات…';

  @override
  String get portTagsAddMore => 'أضف المزيد…';

  @override
  String portProfessionsLimit(String max) {
    return '$max مهن كحد أقصى';
  }

  @override
  String portSkillsLimit(String max) {
    return '$max مهارات كحد أقصى';
  }

  @override
  String portProfessionsEmpty(String query) {
    return 'لا توجد مهن تطابق “$query”';
  }

  @override
  String portSkillsEmpty(String query) {
    return 'لا توجد مهارات تطابق «$query»';
  }

  @override
  String portTagRemove(String name) {
    return 'إزالة $name';
  }

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get theme => 'السمة';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsProfileHint => 'الصورة والاسم والنبذة وتفضيلات العمل.';

  @override
  String get settingsSecurity => 'الأمان';

  @override
  String get settingsSecurityHint => 'كلمة المرور وتسجيل الدخول بخطوتين والهاتف والأجهزة.';

  @override
  String get settingsBilling => 'الخطة والحدود';

  @override
  String get settingsBillingHint => 'خطتك وما استخدمته وما تضيفه Premium.';

  @override
  String get settingsPlanFree => 'مجانية';

  @override
  String get settingsPlanTitle => 'خطتك';

  @override
  String get settingsCurrentPlan => 'الخطة الحالية';

  @override
  String get settingsPlanFreeHint => 'تمنحك Premium طلبات وبورتات أكثر يوميًا، وفريقًا أكبر، ومكانًا متقدمًا في البحث.';

  @override
  String get settingsPaymentSoon => 'الدفع عبر الإنترنت قريبًا.';

  @override
  String get settingsCompare => 'المجانية مقابل Premium';

  @override
  String get settingsCompareHint => 'تُحتسب الحدود اليومية على آخر 24 ساعة. لا يُحذف شيء عند انتهاء Premium — فقط لا يمكنك الإضافة فوق حدود الخطة المجانية.';

  @override
  String get settingsUnlimited => 'غير محدود';

  @override
  String get settingsLimitActivePorts => 'البورتات النشطة';

  @override
  String get settingsStorageByPort => 'التخزين حسب البورت';

  @override
  String get settingsStorageHint => 'المساحة التي تشغلها بورتاتك، لكل بورت على حدة.';

  @override
  String settingsStorageOf(String size) {
    return 'من $size';
  }

  @override
  String get settingsStorageChatImagesTitle => 'صور الدردشة';

  @override
  String settingsStorageUpsell(String size) {
    return 'يمنحك Premium مساحة $size.';
  }

  @override
  String get settingsStorageEmpty => 'لا توجد ملفات بعد';

  @override
  String get settingsStorageEmptyHint => 'تظهر هنا المستندات وصور الدردشة في بورتاتك، أيًا كان من رفعها.';

  @override
  String get settingsSeePremium => 'اطّلع على Premium';

  @override
  String get settingsStorageByPortHint =>
      'تُحتسب الملفات في جميع بورتاتك ضمن مساحة تخزينك، أيًا كان من رفعها. البورتات المكتملة تُحتسب أيضًا — احذف الملفات التي لم تعد بحاجة إليها.';

  @override
  String settingsStorageChatImages(String size) {
    return 'صور الدردشة $size';
  }

  @override
  String get settingsLimitDailyPorts => 'بورتات جديدة يوميًا';

  @override
  String get settingsLimitMembers => 'الأعضاء لكل بورت';

  @override
  String get settingsLimitStorage => 'التخزين';

  @override
  String get settingsLimitInvites => 'دعوات يوميًا';

  @override
  String get settingsLimitRequests => 'طلبات يوميًا';

  @override
  String get settingsLimitOpenRequests => 'طلبات معلّقة في آن واحد';

  @override
  String get settingsLimitProjects => 'الأعمال';

  @override
  String get settingsLimitPhotos => 'الصور لكل عمل';

  @override
  String get settingsLimitFeatured => 'الأعمال المميّزة';

  @override
  String get settingsLimitSkills => 'المهارات';

  @override
  String get settingsLimitAnalyticsDays => 'سجل إحصائيات الملف';

  @override
  String get settingsPerkTop => 'في أعلى قوائم المتقدمين';

  @override
  String get settingsPerkSearch => 'ترتيب أعلى في بحث المتخصصين';

  @override
  String get settingsUsagePorts => 'بورتات جديدة، 24 ساعة';

  @override
  String get settingsUsageRequests => 'الطلبات، 24 ساعة';

  @override
  String get settingsUsageOpenRequests => 'طلبات معلّقة';

  @override
  String get settingsUsageInvites => 'الدعوات، 24 ساعة';

  @override
  String get settingsUploadPhoto => 'رفع صورة';

  @override
  String get settingsRemovePhoto => 'إزالة';

  @override
  String get settingsRemovePhotoTitle => 'إزالة صورة الملف الشخصي؟';

  @override
  String get settingsRemovePhotoMessage => 'ستظهر الأحرف الأولى من اسمك بدلًا منها.';

  @override
  String get settingsPhotoHint => 'قص مربع، 400×400 بكسل على الأقل. JPEG أو PNG أو WebP.';

  @override
  String get settingsPhotoUpdated => 'تم تحديث الصورة';

  @override
  String get settingsPhotoRemoved => 'تمت إزالة الصورة';

  @override
  String get settingsVerifiedName => 'موثّق بمستنداتك — تواصل مع الدعم لتغيير اسمك.';

  @override
  String get settingsBio => 'النبذة';

  @override
  String get settingsBioHint => 'المهارات والخبرة والتعليم موجودة في ملفك المهني.';

  @override
  String get settingsBirthday => 'تاريخ الميلاد';

  @override
  String get settingsTimezone => 'المنطقة الزمنية';

  @override
  String get settingsNothingFound => 'لا توجد نتائج';

  @override
  String get settingsOpenToWorkHint => 'يظهر في ملفك العام — يرى العملاء ومالكو البورتات أنك تقبل أعمالًا جديدة.';

  @override
  String get settingsPasswordHintNever => 'استخدم كلمة مرور قوية لا تستخدمها في أي مكان آخر.';

  @override
  String settingsPasswordChangedAgo(String ago) {
    return 'آخر تغيير $ago.';
  }

  @override
  String get settingsCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get settingsOtherDevicesSignedOut => 'سيتم تسجيل خروج الأجهزة الأخرى.';

  @override
  String get settingsPasswordChanged => 'تم تغيير كلمة المرور. تم تسجيل خروج الأجهزة الأخرى.';

  @override
  String get settingsEnabled => 'مفعّل';

  @override
  String get settingsConnected => 'متصل';

  @override
  String get settingsSetUp => 'إعداد';

  @override
  String get settingsDisable => 'تعطيل';

  @override
  String get settingsChange => 'تغيير';

  @override
  String get settingsConnect => 'ربط';

  @override
  String get settingsDisconnect => 'فصل';

  @override
  String get settingsConfirm => 'تأكيد';

  @override
  String get settingsTotpOnHint => 'مفعّل — يطلب تسجيل الدخول رمزًا من تطبيقك.';

  @override
  String get settingsTotpOffHint => 'رموز من Google Authenticator أو 1Password أو Aegis…';

  @override
  String get settingsTotpSetupTitle => 'إعداد تطبيق المصادقة';

  @override
  String get settingsTotpDisableTitle => 'تعطيل تطبيق المصادقة؟';

  @override
  String get settingsTotpScan => 'امسح رمز QR بتطبيق المصادقة، ثم أدخل الرمز المكوّن من 6 أرقام الذي يظهر.';

  @override
  String get settingsOpenAuthenticator => 'فتح تطبيق المصادقة';

  @override
  String get settingsManualKey => 'لا يمكنك المسح؟ أدخل هذا المفتاح يدويًا';

  @override
  String get settingsKeyCopied => 'تم نسخ المفتاح';

  @override
  String get settingsAppCode => 'الرمز من التطبيق';

  @override
  String get settingsConfirmPassword => 'أكّد كلمة المرور';

  @override
  String get settingsTurnOn => 'تفعيل';

  @override
  String get settingsTotpOff => 'تطبيق المصادقة معطّل.';

  @override
  String get settingsRecoveryTitle => 'احفظ رموز الاسترداد';

  @override
  String get settingsRecoveryHint => 'يعمل كل رمز مرة واحدة. احتفظ بها في مكان آمن: إذا نسيت كلمة المرور، يعيد رمز واحد تعيينها ويوقف المصادقة.';

  @override
  String get settingsCodesCopied => 'تم نسخ الرموز';

  @override
  String get settingsSavedThem => 'لقد حفظتها';

  @override
  String get settingsPhoneTelegram => 'الهاتف وTelegram';

  @override
  String settingsPhoneOnHint(String phone) {
    return '$phone — سجّل الدخول به؛ وتصل الرموز وإعادة تعيين كلمة المرور عبر Telegram.';
  }

  @override
  String get settingsPhoneOffHint => 'اربط هاتفك عبر بوت Telegram الخاص بنا لتسجيل الدخول به وإعادة تعيين كلمة المرور.';

  @override
  String get settingsLinkPhoneTitle => 'ربط رقم الهاتف';

  @override
  String get settingsPhoneNumber => 'رقم الهاتف';

  @override
  String settingsPhoneCodeWaiting(String phone) {
    return 'إذا كان $phone مؤكَّدًا في بوت Telegram الخاص بنا، فالرمز بانتظارك في ذلك Telegram.';
  }

  @override
  String get settingsBotStep => 'لم يصلك رمز؟ أكّد رقمك في البوت: افتحه واضغط «إرسال رقمي»، ثم أعد إرسال الرمز.';

  @override
  String get settingsOpenBot => 'فتح بوت Telegram';

  @override
  String get settingsChangeNumber => 'تغيير الرقم';

  @override
  String settingsResendIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'إعادة الإرسال بعد $seconds ثانية',
      many: 'إعادة الإرسال بعد $seconds ثانية',
      few: 'إعادة الإرسال بعد $seconds ثوانٍ',
      two: 'إعادة الإرسال بعد ثانيتين',
      one: 'إعادة الإرسال بعد ثانية',
      zero: 'إعادة الإرسال بعد $seconds ثانية',
    );
    return '$_temp0';
  }

  @override
  String get settingsPhoneLinked => 'تم ربط الهاتف وTelegram.';

  @override
  String get settingsPhoneUnlinked => 'تم فصل الهاتف وTelegram.';

  @override
  String get settingsUnlinkPhoneTitle => 'فصل الهاتف وTelegram؟';

  @override
  String get settingsUnlinkPhoneHint => 'لن تتمكن من تسجيل الدخول بهذا الرقم، ولن تصل رموز الدخول وإعادة تعيين كلمة المرور إلى Telegram بعد الآن.';

  @override
  String get settingsProofConfirmWith => 'أكّد هويتك عبر';

  @override
  String get settingsProofTelegramOption => 'Telegram الحالي';

  @override
  String get settingsProofTelegramLabel => 'الرمز من Telegram الحالي';

  @override
  String get settingsProofTelegramHint => 'أرسلناه إلى Telegram المرتبط بهذا الحساب.';

  @override
  String get settingsProofTotpHint => 'افتح تطبيق المصادقة وأدخل الرمز المكوّن من 6 أرقام.';

  @override
  String get settingsProofSessionOption => 'فقدت حساب Telegram الخاص بي';

  @override
  String get settingsProofSessionHint => 'لا حاجة إلى رمز. يعمل هذا فقط على جهاز مسجّل الدخول منذ فترة.';

  @override
  String get settingsSessions => 'الجلسات النشطة';

  @override
  String settingsSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مسجّل الدخول على $count جهاز',
      many: 'مسجّل الدخول على $count جهازًا',
      few: 'مسجّل الدخول على $count أجهزة',
      two: 'مسجّل الدخول على جهازين',
      one: 'مسجّل الدخول على جهاز واحد',
      zero: 'مسجّل الدخول على $count جهاز',
    );
    return '$_temp0';
  }

  @override
  String settingsSessionTooNew(String date) {
    return 'حرصًا على أمانك، سيتمكن هذا الجهاز من تسجيل خروج الأجهزة الأخرى اعتبارًا من $date. يمكنك دائمًا تسجيل الخروج من هذا الجهاز.';
  }

  @override
  String get settingsThisDevice => 'هذا الجهاز';

  @override
  String get settingsThisDeviceName => 'هذا الجهاز';

  @override
  String get settingsUnknownDevice => 'جهاز غير معروف';

  @override
  String get settingsUnknownLocation => 'موقع غير معروف';

  @override
  String get settingsActiveNow => 'نشط الآن';

  @override
  String get settingsSignOut => 'تسجيل الخروج';

  @override
  String settingsSignOutDeviceTitle(String device) {
    return 'تسجيل خروج $device؟';
  }

  @override
  String get settingsSignOutDeviceMessage => 'سيحتاج ذلك الجهاز إلى تسجيل الدخول مرة أخرى.';

  @override
  String get settingsDeviceSignedOut => 'تم تسجيل خروج الجهاز.';

  @override
  String get settingsSignOutOthers => 'تسجيل خروج الأجهزة الأخرى';

  @override
  String get settingsSignOutOthersTitle => 'تسجيل خروج الأجهزة الأخرى؟';

  @override
  String settingsSignOutOthersMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيحتاج $count جهاز آخر إلى تسجيل الدخول مرة أخرى. ستبقى مسجّل الدخول هنا.',
      many: 'سيحتاج $count جهازًا آخر إلى تسجيل الدخول مرة أخرى. ستبقى مسجّل الدخول هنا.',
      few: 'سيحتاج $count أجهزة أخرى إلى تسجيل الدخول مرة أخرى. ستبقى مسجّل الدخول هنا.',
      two: 'سيحتاج جهازان آخران إلى تسجيل الدخول مرة أخرى. ستبقى مسجّل الدخول هنا.',
      one: 'سيحتاج جهاز واحد آخر إلى تسجيل الدخول مرة أخرى. ستبقى مسجّل الدخول هنا.',
      zero: 'سيحتاج $count جهاز آخر إلى تسجيل الدخول مرة أخرى. ستبقى مسجّل الدخول هنا.',
    );
    return '$_temp0';
  }

  @override
  String get settingsOthersSignedOut => 'تم تسجيل خروج الأجهزة الأخرى.';

  @override
  String get settingsSignOutEverywhere => 'تسجيل الخروج من كل مكان';

  @override
  String get settingsSignOutEverywhereTitle => 'تسجيل الخروج من كل مكان؟';

  @override
  String get settingsSignOutEverywhereMessage => 'سيتم تسجيل خروج جميع الأجهزة، بما فيها هذا الجهاز. ستحتاج إلى تسجيل الدخول مرة أخرى.';

  @override
  String get settingsActivity => 'نشاط تسجيل الدخول الأخير';

  @override
  String get settingsNoActivity => 'لا يوجد نشاط بعد';

  @override
  String get settingsEventReset => 'إعادة تعيين كلمة المرور';

  @override
  String get settingsResultSuccess => 'ناجح';

  @override
  String get settingsResultFailed => 'فاشل';

  @override
  String get settingsResultIncomplete => 'غير مكتمل';

  @override
  String get settingsUsernameChange => 'تغيير اسم المستخدم';

  @override
  String get settingsUsernameNew => 'اسم المستخدم الجديد';

  @override
  String get settingsUsernameRule => 'يمكنك تغييره مرة واحدة في الشهر.';

  @override
  String get settingsUsernameWarning => 'يمكنك تغييره مرة واحدة في الشهر. ستتوقف الروابط التي تحتوي على الاسم القديم عن العمل.';

  @override
  String settingsUsernameNext(String date) {
    return 'يمكنك تغييره مرة أخرى في $date.';
  }

  @override
  String get settingsUsernameVerified => 'لا يمكن للحسابات الموثقة تغيير اسم المستخدم.';

  @override
  String get settingsUsernameChanged => 'تم تغيير اسم المستخدم.';

  @override
  String settingsUsernameConfirmTitle(String username) {
    return 'هل تريد تغيير اسم المستخدم إلى @$username؟';
  }

  @override
  String get settingsUsernameConfirmHint => 'لن تتمكن من تغييره مرة أخرى لمدة 30 يومًا.';

  @override
  String get settingsDesktop => 'على هذا الكمبيوتر';

  @override
  String get settingsDesktopAlerts => 'إظهار الإشعارات على الشاشة';

  @override
  String get settingsDesktopAlertsHint => 'الرسائل والمهام والطلبات الجديدة. المحادثة المفتوحة تبقى صامتة.';

  @override
  String get settingsDesktopTray => 'مواصلة العمل بعد الإغلاق';

  @override
  String get settingsDesktopTrayHint => 'تُغلق النافذة وتبقى الأيقونة بجانب الساعة.';

  @override
  String get settingsDesktopAutostart => 'الفتح عند تشغيل الكمبيوتر';

  @override
  String settingsDesktopVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get settingsDesktopTimer => 'المؤقت فوق النوافذ الأخرى';

  @override
  String get settingsDesktopTimerHint => 'أثناء تشغيل المؤقت تبقى ساعة صغيرة على الشاشة. حرّكها إلى أي مكان وبدّل المهام منها.';

  @override
  String get taskScreenTitle => 'مهامي';

  @override
  String get taskScopeMine => 'مهامي';

  @override
  String get taskEditTitle => 'تعديل المهمة';

  @override
  String get taskCreate => 'إنشاء المهمة';

  @override
  String get taskDone => 'مكتمل';

  @override
  String taskProgressHint(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total مهمة',
      many: '$total مهمة',
      few: '$total مهام',
      two: 'مهمتين',
      one: 'مهمة واحدة',
      zero: '$total مهمة',
    );
    return 'اكتمل $done من أصل $_temp0';
  }

  @override
  String taskPriorityOf(String name) {
    return 'الأولوية: $name';
  }

  @override
  String taskLevelOf(String name) {
    return 'المستوى: $name';
  }

  @override
  String get taskTabActive => 'النشطة';

  @override
  String get taskTabDoing => 'قيد التنفيذ';

  @override
  String get taskTabDone => 'المكتملة';

  @override
  String get taskAllPorts => 'كل البورتات';

  @override
  String taskFilterOverdue(String count) {
    return 'متأخرة · $count';
  }

  @override
  String get taskFilterHigh => 'أولوية عالية';

  @override
  String get taskClearFilters => 'مسح الفلاتر';

  @override
  String get taskQuickAddHint => 'أضف مهمة… واضغط Enter';

  @override
  String taskAdded(String key) {
    return 'تمت إضافة $key';
  }

  @override
  String taskDragToReorder(String key) {
    return 'نقل $key: اسحب';
  }

  @override
  String get taskEmptyTitle => 'لا شيء هنا';

  @override
  String get taskEmptyFiltered => 'لا توجد مهام تطابق هذه الفلاتر.';

  @override
  String get taskEmptyCalm => 'لا توجد مهام في هذا العرض. استمتع بالهدوء.';

  @override
  String get taskEmptyTeam => 'ستظهر هنا مهام البورتات التي تملكها أو تديرها.';

  @override
  String get taskEmptyMine => 'ستظهر هنا المهام المعيّنة لك في بورتاتك.';

  @override
  String get taskUpdated => 'آخر تحديث';

  @override
  String get taskUnassigned => 'غير معيّنة';

  @override
  String get taskFieldLevel => 'المستوى';

  @override
  String get taskFieldAssignees => 'المكلّفون';

  @override
  String get taskFieldPlace => 'إضافة إلى';

  @override
  String get taskTitleHint => 'مثال: إضافة زر إعادة المحاولة للمدفوعات الفاشلة';

  @override
  String get taskDescriptionHint => 'التفاصيل والروابط ومعايير القبول…';

  @override
  String get taskPlaceBoardHint => 'على اللوحة مباشرةً';

  @override
  String get taskPlaceBacklogHint => 'خطّط لها لوقت لاحق';

  @override
  String get taskNoPorts => 'لا توجد بورتات بعد';

  @override
  String get taskNoPortsHint => 'تنتمي المهام إلى بورتات تملكها أو تديرها. أنشئ بورتًا أولًا.';

  @override
  String taskDeleteTitle(String key) {
    return 'حذف $key؟';
  }

  @override
  String get taskDeleteMessage => 'ستُحذف المهمة من البورت لدى الفريق كله. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get taskDeleted => 'تم حذف المهمة';

  @override
  String get taskPortClosedNote => 'هذا البورت مغلق، لذا فمهامه للقراءة فقط.';

  @override
  String get taskReadOnlyNote => 'يمكن لمالك البورت أو أحد المسؤولين أو المكلّف بالمهمة فقط تغييرها.';

  @override
  String get taskResume => 'استئناف';

  @override
  String get taskPause => 'إيقاف مؤقت';

  @override
  String get taskReopen => 'إعادة فتح';

  @override
  String get taskYourTimer => 'مؤقتك';

  @override
  String get taskTimeSpent => 'الوقت المستغرق';

  @override
  String taskTotalSpent(String time) {
    return 'الإجمالي $time';
  }

  @override
  String get taskNoTimeTracked => 'لم يُتتبَّع أي وقت بعد.';

  @override
  String get taskTimerDoneHint => 'هذه المهمة مكتملة. أعد فتحها لتتبّع الوقت.';

  @override
  String get taskTimerReviewHint => 'هذه المهمة قيد المراجعة. يُستأنف تتبّع الوقت عند إعادتها إلى «قيد التنفيذ».';

  @override
  String taskSpentMinutes(String minutes) {
    return '$minutes د';
  }

  @override
  String taskSpentHours(String hours) {
    return '$hours س';
  }

  @override
  String taskBoardSummary(String done, String open) {
    return '$open مفتوحة · $done مكتملة';
  }

  @override
  String taskBacklogSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة مفتوحة ليست في المهام بعد',
      many: '$count مهمة مفتوحة ليست في المهام بعد',
      few: '$count مهام مفتوحة ليست في المهام بعد',
      two: 'مهمتان مفتوحتان ليستا في المهام بعد',
      one: 'مهمة مفتوحة واحدة ليست في المهام بعد',
      zero: '$count مهام مفتوحة ليست في المهام بعد',
    );
    return '$_temp0';
  }

  @override
  String get taskBacklogPlanHint => 'يخطّط مالك البورت والمسؤولون لما ينتقل إلى المهام';

  @override
  String get taskBacklogEmpty => 'قائمة المهام المؤجلة فارغة. كل المهام في المهام.';

  @override
  String get taskMoveTo => 'نقل إلى…';

  @override
  String get taskMoveToBoard => 'نقل إلى المهام';

  @override
  String taskMovedToBoard(String key) {
    return 'تم نقل $key إلى المهام';
  }

  @override
  String get taskEmptyTodo => 'لا شيء للتنفيذ. انقل مهامًا من المهام المؤجلة أو أضف مهمة جديدة.';

  @override
  String get taskEmptyProgress => 'لا شيء قيد التنفيذ.';

  @override
  String get taskEmptyReview => 'لا شيء بانتظار المراجعة.';

  @override
  String get taskEmptyDone => 'لم يكتمل شيء بعد.';

  @override
  String get taskPeriodWeek => 'هذا الأسبوع';

  @override
  String get taskPeriodMonth => 'هذا الشهر';

  @override
  String get taskPeriodAll => 'كل الوقت';

  @override
  String get taskPeriodTodayHint => 'منذ منتصف الليل';

  @override
  String get taskPeriodWeekHint => 'منذ يوم الاثنين';

  @override
  String get taskPeriodMonthHint => 'منذ اليوم الأول من الشهر';

  @override
  String get taskPeriodAllHint => 'منذ بداية البورت';

  @override
  String get taskTimersMember => 'العضو';

  @override
  String get taskTimersEveryone => 'الجميع';

  @override
  String get taskTimersOnlyYours => 'يظهر هنا وقتك أنت فقط';

  @override
  String get taskTimersTracked => 'الوقت المتتبَّع';

  @override
  String get taskTimersRunning => 'قيد التشغيل الآن';

  @override
  String taskTimersRunningHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مؤقت يعمل',
      many: 'مؤقتًا يعمل',
      few: 'مؤقتات تعمل',
      two: 'مؤقتان يعملان',
      one: 'مؤقت يعمل',
      zero: 'مؤقت يعمل',
    );
    return '$_temp0';
  }

  @override
  String get taskTimersNobody => 'لا أحد يتتبّع الوقت';

  @override
  String taskTimersTasksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مهمة بها وقت متتبَّع',
      many: 'مهمة بها وقت متتبَّع',
      few: 'مهام بها وقت متتبَّع',
      two: 'مهمتان بهما وقت متتبَّع',
      one: 'مهمة بها وقت متتبَّع',
      zero: 'مهمة بها وقت متتبَّع',
    );
    return '$_temp0';
  }

  @override
  String get taskTimersPeople => 'الأشخاص';

  @override
  String get taskTimersPeopleHint => 'وقت متتبَّع';

  @override
  String get taskTimersEntries => 'السجلات';

  @override
  String get taskTimersEntriesHint => 'فترات العمل';

  @override
  String get taskTimersLive => 'مباشر، يتحدّث كل ثانية';

  @override
  String get taskTimersNoneRunning => 'لا توجد مؤقتات قيد التشغيل. افتح مهمة واضغط «بدء» لتتبّع الوقت.';

  @override
  String get taskTimersByMember => 'حسب العضو';

  @override
  String get taskTimersByTask => 'حسب المهمة';

  @override
  String get taskTimersNothing => 'لم يُتتبَّع أي وقت في هذه الفترة.';

  @override
  String get taskTimersLog => 'سجل الوقت';

  @override
  String get taskTimersLogHint => 'كل بدء وإيقاف مؤقت، من الأحدث إلى الأقدم';

  @override
  String get taskTimersLogEmpty => 'لم يُتتبَّع أي وقت بعد';

  @override
  String get taskTimersLogEmptyHint => 'افتح مهمة على اللوحة واضغط «بدء». ستظهر هنا كل فترة عمل.';

  @override
  String get taskTimersNow => 'الآن';

  @override
  String get commonHigh => 'عالية';

  @override
  String get commonMedium => 'متوسطة';

  @override
  String get commonLow => 'منخفضة';

  @override
  String get taskLevelEasy => 'سهل';

  @override
  String get taskLevelNormal => 'عادي';

  @override
  String get taskLevelHard => 'صعب';

  @override
  String get taskTypeStory => 'قصة';

  @override
  String get commonTask => 'مهمة';

  @override
  String get taskTypeBug => 'عطل';

  @override
  String get taskFilters => 'عوامل التصفية';

  @override
  String get taskViewTable => 'جدول';

  @override
  String get taskViewBoard => 'لوحة';

  @override
  String get taskTimerRunning => 'مؤقتك يعمل';

  @override
  String get taskTimerLong => 'مؤقتك لا يزال يعمل — أوقفه مؤقتًا إذا توقفت عن العمل';

  @override
  String get taskTeamWorking => 'الفريق يعمل الآن';

  @override
  String get taskSortByPriority => 'الترتيب حسب الأولوية';

  @override
  String get taskSortConfirmTitle => 'هل تريد الترتيب حسب الأولوية؟';

  @override
  String get taskSortConfirmText => 'ستُرتَّب المهام في هذه القائمة: عالية ← متوسطة ← منخفضة. سيُستبدل ترتيبك اليدوي — ويمكنك سحبها مجددًا بعد ذلك.';

  @override
  String get taskSort => 'ترتيب';

  @override
  String get taskSorted => 'تم الترتيب حسب الأولوية';

  @override
  String taskSpentYears(String years) {
    return '$years سنة';
  }

  @override
  String taskSpentMonths(String months) {
    return '$months شهر';
  }

  @override
  String taskSpentDays(String days) {
    return '$days ي';
  }

  @override
  String taskSpentSeconds(String seconds) {
    return '$seconds ث';
  }

  @override
  String get taskByStatus => 'حسب الحالة';

  @override
  String get taskByPriority => 'حسب الأولوية';

  @override
  String get taskByPort => 'حسب البورت';

  @override
  String get taskSelectHint => 'اختر مهمة لعرض تفاصيلها.';

  @override
  String get taskByPerson => 'حسب الشخص';

  @override
  String taskPersonStat(String open, String percent) {
    return '$open مفتوحة · اكتمل $percent%';
  }

  @override
  String get taskBoardNoPorts => 'تعرض اللوحة البورتات المفتوحة التي أنت مالكها أو مشرف فيها.';

  @override
  String get taskAddImages => 'إضافة صور';

  @override
  String taskImageNumber(String number) {
    return 'الصورة $number';
  }

  @override
  String taskImagesHint(String count) {
    return 'الحد الأقصى للصور هو $count.';
  }

  @override
  String taskImagesLimit(String count) {
    return 'الحد الأقصى لصور المهمة هو $count.';
  }

  @override
  String taskCreatedImagesFailed(String key, String reason) {
    return 'تم إنشاء $key، لكن بعض الصور لم تُرفع: $reason';
  }

  @override
  String taskSavedImagesFailed(String reason) {
    return 'تم الحفظ، لكن بعض الصور لم تُحدَّث: $reason';
  }

  @override
  String get taskImagesOnly => 'يمكن إرفاق الصور فقط — ارفع الملفات الأخرى في «المستندات».';

  @override
  String get timerPanelPaused => 'متوقف مؤقتًا';

  @override
  String get timerPanelMyTasks => 'مهامي';

  @override
  String get timerPanelNoTasks => 'لا توجد مهام مفتوحة أخرى';

  @override
  String get timerPanelOpen => 'فتح المهمة';
}
