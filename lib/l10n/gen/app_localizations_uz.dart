// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get signIn => 'Kirish';

  @override
  String get signUp => 'Akkaunt yaratish';

  @override
  String get logOut => 'Chiqish';

  @override
  String get logOutConfirm => 'Bu qurilmada Portfly\'dan chiqilsinmi?';

  @override
  String get loginWelcome => 'Qaytganingizdan xursandmiz';

  @override
  String get loginHint => 'Foydalanuvchi nomi yoki telefon raqamingiz bilan kiring';

  @override
  String get loginField => 'Foydalanuvchi nomi yoki telefon';

  @override
  String get password => 'Parol';

  @override
  String get passwordRepeat => 'Parolni takrorlang';

  @override
  String get passwordsDiffer => 'Parollar mos kelmadi';

  @override
  String get forgotPassword => 'Parolni unutdingizmi?';

  @override
  String get noAccount => 'Portfly\'da yangimisiz?';

  @override
  String get haveAccount => 'Akkauntingiz bormi?';

  @override
  String get verifyTitle => 'Bu siz ekanligingizni tasdiqlang';

  @override
  String get methodTelegram => 'Telegram';

  @override
  String get methodTotp => 'Autentifikator ilovasi';

  @override
  String get verifyTelegramHint => 'Telegramga yuborgan kodimizni kiriting';

  @override
  String get verifyTotpHint => 'Autentifikator ilovasidagi kodni kiriting';

  @override
  String get code => 'Kod';

  @override
  String get resendCode => 'Kodni qayta yuborish';

  @override
  String get codeSent => 'Kod yuborildi';

  @override
  String get useAnotherLogin => 'Boshqa akkauntdan kirish';

  @override
  String get signupTitle => 'Portfly\'ga qo\'shiling';

  @override
  String get signupHint => 'Ish toping, jamoa tuzing va portfoliongizni ko\'rsating';

  @override
  String get firstName => 'Ism';

  @override
  String get lastName => 'Familiya';

  @override
  String get resetTitle => 'Parolni tiklash';

  @override
  String get resetHint => 'Akkauntingizga ulangan Telegramga kod yuboramiz';

  @override
  String get resetCodeHint => 'Telegram\'dan kelgan kodni kiriting. Autentifikator ilovasi yoqilgan bo‘lsa, o‘rniga zaxira kodni kiriting: ilova o‘chiriladi.';

  @override
  String get sendCode => 'Kodni yuborish';

  @override
  String get newPassword => 'Yangi parol';

  @override
  String get authenticatorCode => 'Autentifikator kodi';

  @override
  String get changePassword => 'Parolni o\'zgartirish';

  @override
  String get passwordChanged => 'Parol o\'zgartirildi. Endi kirishingiz mumkin.';

  @override
  String get errGeneric => 'Nimadir noto\'g\'ri ketdi. Qayta urinib ko\'ring.';

  @override
  String get errNetwork => 'Server bilan aloqa yo\'q. Internetni tekshiring.';

  @override
  String get errUnauthorized => 'Seansingiz muddati tugadi. Qayta kiring.';

  @override
  String get errForbidden => 'Bunga kirish huquqingiz yo\'q.';

  @override
  String get errNotFound => 'Topilmadi.';

  @override
  String get errTooManyRequests => 'So\'rovlar juda ko\'p. Biroz kuting.';

  @override
  String get errServer => 'Serverda nosozlik. Birozdan so\'ng qayta urinib ko\'ring.';

  @override
  String get retry => 'Qayta urinish';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get close => 'Yopish';

  @override
  String get save => 'Saqlash';

  @override
  String get saved => 'Saqlandi';

  @override
  String get delete => 'O\'chirish';

  @override
  String get edit => 'Tahrirlash';

  @override
  String get back => 'Orqaga';

  @override
  String get next => 'Keyingi';

  @override
  String get search => 'Qidirish';

  @override
  String get loading => 'Yuklanmoqda…';

  @override
  String get showMore => 'Yana ko\'rsatish';

  @override
  String get language => 'Til';

  @override
  String get minimize => 'Yig\'ish';

  @override
  String get maximize => 'Kattalashtirish';

  @override
  String get restoreDown => 'Oldingi o\'lchamga qaytarish';

  @override
  String get navPorts => 'Portlar';

  @override
  String get navTasks => 'Vazifalar';

  @override
  String get navMessages => 'Xabarlar';

  @override
  String get navNotifications => 'Bildirishnomalar';

  @override
  String get navSettings => 'Sozlamalar';

  @override
  String get navProfile => 'Profil';

  @override
  String get justNow => 'hozirgina';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count daqiqa oldin');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count soat oldin');
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count kun oldin');
    return '$_temp0';
  }

  @override
  String get phoneRequiredTitle => 'Telefoningizni tasdiqlang';

  @override
  String get phoneRequiredAction => 'Xavfsizlik sozlamalarini ochish';

  @override
  String get dateClear => 'Tozalash';

  @override
  String get dateToday => 'Bugun';

  @override
  String get datePreviousMonth => 'Oldingi oy';

  @override
  String get dateNextMonth => 'Keyingi oy';

  @override
  String get commonUsername => 'Foydalanuvchi nomi';

  @override
  String get commonAgreedAmount => 'Kelishilgan summa';

  @override
  String get commonPaymentVerified => 'To\'lov tasdiqlangan';

  @override
  String commonMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ta a\'zo');
    return '$_temp0';
  }

  @override
  String commonDueDate(String date) {
    return 'Muddat: $date';
  }

  @override
  String get commonOpenPort => 'Portni ochish';

  @override
  String get commonRequestToJoin => 'So\'rov yuborish';

  @override
  String get commonRole => 'Rol';

  @override
  String get commonEGFrontendEngineer => 'masalan, Frontend dasturchi';

  @override
  String get commonMessage => 'Xabar';

  @override
  String get commonWhyYouAreA => 'Nega aynan siz mos kelasiz: tajriba, bandlik, havolalar';

  @override
  String get commonNoPhoneEMail => 'Telefon, e-mail yoki Telegram yozmang. Qabul qilingach, port chatida muloqot qilasiz.';

  @override
  String commonPortPricePrice(String price) {
    return 'Port narxi: $price';
  }

  @override
  String get commonDeliveryTime => 'Bajarish muddati';

  @override
  String get commonDaysEG14 => 'Kunlarda, masalan, 14';

  @override
  String get commonSendRequest => 'So\'rov yuborish';

  @override
  String get commonAll => 'Hammasi';

  @override
  String get commonOpenToWork => 'Ishga ochiq';

  @override
  String get commonPort => 'Port';

  @override
  String get commonPriority => 'Muhimlik';

  @override
  String get commonStatus => 'Holat';

  @override
  String get commonToDo => 'Bajarish kerak';

  @override
  String get commonInProgress => 'Jarayonda';

  @override
  String get commonDone => 'Bajarilgan';

  @override
  String get commonAddToCandidates => 'Nomzodlarga qo\'shish';

  @override
  String get commonAccept => 'Qabul qilish';

  @override
  String get commonDecline => 'Rad etish';

  @override
  String get commonCopy => 'Nusxalash';

  @override
  String get commonManage => 'Boshqarish';

  @override
  String get commonYesterday => 'Kecha';

  @override
  String get commonMembers => 'A\'zolar';

  @override
  String get commonOwner => 'Egasi';

  @override
  String get commonMember => 'A\'zo';

  @override
  String get commonNoDescriptionYet => 'Hozircha tavsif yo\'q.';

  @override
  String get commonCompleted => 'Yakunlangan';

  @override
  String get commonAll2 => 'Hammasi';

  @override
  String get commonNotSet => 'Ko\'rsatilmagan';

  @override
  String get commonUpload => 'Yuklash';

  @override
  String get commonOverview => 'Umumiy';

  @override
  String get commonAnalytics => 'Analitika';

  @override
  String get commonType => 'Turi';

  @override
  String get commonImage => 'Rasm';

  @override
  String get commonTitle => 'Nomi';

  @override
  String get commonDescription => 'Tavsif';

  @override
  String get commonDocument => 'Hujjat';

  @override
  String commonPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count kishi');
    return '$_temp0';
  }

  @override
  String get commonTrafficSources => 'Trafik manbalari';

  @override
  String get commonNewPort => 'Yangi port';

  @override
  String get commonInReview => 'Tekshiruvda';

  @override
  String commonDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count kun');
    return '$_temp0';
  }

  @override
  String get commonDueDate2 => 'Muddat';

  @override
  String get commonNoDueDate => 'Muddatsiz';

  @override
  String get commonTeam => 'Jamoa';

  @override
  String get commonProgress => 'Bajarilishi';

  @override
  String get commonYou => 'Siz';

  @override
  String get commonInviteMember => 'A\'zo taklif qilish';

  @override
  String get commonStart => 'Boshlash';

  @override
  String commonDeleteName(String name) {
    return '$name o\'chirilsinmi?';
  }

  @override
  String get commonCloseAndPayOut => 'Yopish va to\'lash';

  @override
  String get commonSignIn => 'Kirish';

  @override
  String get commonNewTask => 'Yangi vazifa';

  @override
  String get commonBacklog => 'Reja';

  @override
  String get lightTheme => 'Yorug\' mavzu';

  @override
  String get darkTheme => 'Tungi mavzu';

  @override
  String get fullScreen => 'To\'liq ekran';

  @override
  String get exitFullScreen => 'To\'liq ekrandan chiqish';

  @override
  String get portfolioBadgeVerified => 'Hujjatlar bilan tasdiqlangan';

  @override
  String get portfolioBadgePremium => 'Premium a\'zo';

  @override
  String get homePlanPremium => 'Premium';

  @override
  String homePremiumUntil(String date) {
    return '$date gacha faol';
  }

  @override
  String confirmSolve(String problem) {
    return 'Tasdiqlash uchun yeching: $problem';
  }

  @override
  String get confirmAnswer => 'Javob';

  @override
  String get trayOpen => 'Portflyni ochish';

  @override
  String get trayQuit => 'Chiqish';

  @override
  String get desktopStillRunning => 'Portfly ishlab turibdi';

  @override
  String get desktopStillRunningHint => 'Yangi xabarlar shu yerda chiqadi. Butunlay yopish uchun soat yonidagi belgidan foydalaning.';

  @override
  String updateAvailable(String version) {
    return 'Portfly $version chiqdi';
  }

  @override
  String updateInstall(String version) {
    return '$version ni o\'rnatish';
  }

  @override
  String updateDownloading(String percent) {
    return 'Yuklanmoqda $percent%';
  }

  @override
  String get updateInstalling => 'O\'rnatilmoqda…';

  @override
  String get updateDownloadingPlain => 'Yuklanmoqda…';

  @override
  String get updateFailed => 'Yangilanishni o\'rnatib bo\'lmadi. Qayta urinib ko\'ring yoki portfly.me/download sahifasidan yuklab oling.';

  @override
  String get chatSearchHint => 'Portlar va a\'zolarni qidirish';

  @override
  String get chatNoConversations => 'Hozircha chatlar yo\'q.';

  @override
  String chatNoMatches(String query) {
    return '“$query” bo\'yicha chat topilmadi.';
  }

  @override
  String get chatNoConversationsTitle => 'Hozircha chatlar yo\'q';

  @override
  String get chatNoConversationsHint => 'Har bir portda jamoa chati bor. Jamoa bilan muloqotni boshlash uchun port yarating yoki biriga qo\'shiling.';

  @override
  String get chatPickTitle => 'Chatni tanlang';

  @override
  String get chatPickHint => 'Chatini ochish uchun chapdan portni tanlang.';

  @override
  String get chatCompleted => 'Yakunlangan';

  @override
  String get chatNoMessagesYet => 'Hozircha xabarlar yo\'q';

  @override
  String get chatDeletedUser => 'O\'chirilgan foydalanuvchi';

  @override
  String get chatPhoto => 'Surat';

  @override
  String chatPhotoFrom(String name) {
    return '$name yuborgan surat';
  }

  @override
  String get chatPhotoFromYou => 'Siz yuborgan surat';

  @override
  String get chatImageFailed => 'Rasmni yuklab bo\'lmadi.';

  @override
  String get chatEdited => 'tahrirlangan';

  @override
  String get chatEditing => 'Xabar tahrirlanmoqda';

  @override
  String get chatReply => 'Javob berish';

  @override
  String chatReplyingTo(String name) {
    return '$name ga javob';
  }

  @override
  String get chatCancelReply => 'Javobni bekor qilish';

  @override
  String get chatWriteHint => 'Xabar yozing…';

  @override
  String get chatSend => 'Yuborish';

  @override
  String get chatAttachImage => 'Rasm biriktirish';

  @override
  String get chatRemoveImage => 'Rasmni olib tashlash';

  @override
  String get chatImages => 'Rasmlar';

  @override
  String get chatLoadOlder => 'Eski xabarlarni yuklash';

  @override
  String get chatNoMessages => 'Xabarlar yo\'q.';

  @override
  String get chatSayHello => 'Hozircha xabarlar yo\'q. Salom bering!';

  @override
  String get chatClosedNote => 'Bu port yopilgan. Chat tarixi faqat o\'qish uchun.';

  @override
  String get chatDeleteTitle => 'Bu xabar o\'chirilsinmi?';

  @override
  String get chatDeleteMessage => 'Xabar portdagi hamma uchun o\'chiriladi.';

  @override
  String get chatMessageDeleted => 'Xabar o\'chirildi';

  @override
  String get chatTaskNoAccess => 'Bu vazifa sizga biriktirilmagan. Uni faqat port egasi, adminlar va ijrochilar ocha oladi.';

  @override
  String chatMemberYou(String name) {
    return '$name (siz)';
  }

  @override
  String chatPortDue(String date) {
    return 'Muddat: $date';
  }

  @override
  String get chatOpenInPort => 'Portda ochish';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ta o\'qilmagan xabar');
    return '$_temp0';
  }

  @override
  String chatSizeBytes(String value) {
    return '$value B';
  }

  @override
  String chatSizeKb(String value) {
    return '$value KB';
  }

  @override
  String chatSizeMb(String value) {
    return '$value MB';
  }

  @override
  String chatSizeGb(String value) {
    return '$value GB';
  }

  @override
  String get chatAttach => 'Biriktirish';

  @override
  String get chatAttachFile => 'Fayl biriktirish';

  @override
  String get chatPaste => 'Buferdan joylashtirish';

  @override
  String get chatCopied => 'Nusxalandi';

  @override
  String get chatCopyFailed => 'Nusxalab bo‘lmadi';

  @override
  String get chatCopyText => 'Matnni nusxalash';

  @override
  String get chatCopyImage => 'Rasmni nusxalash';

  @override
  String chatCopyFile(String name) {
    return '$name nusxalash';
  }

  @override
  String get notifUnread => 'O\'qilmagan';

  @override
  String get notifMarkAllRead => 'Hammasini o\'qilgan deb belgilash';

  @override
  String get notifShowOlder => 'Eskilarini ko\'rsatish';

  @override
  String get notifCaughtUp => 'Hammasi o\'qilgan';

  @override
  String get notifCaughtUpHint => 'O\'qilmagan bildirishnomalar yo\'q.';

  @override
  String get notifEmpty => 'Hozircha bildirishnomalar yo\'q';

  @override
  String get notifEmptyHint => 'Taklifnomalar, so\'rovlar, takliflar va vazifa yangiliklari shu yerda ko\'rinadi.';

  @override
  String get portsSearchHint => 'Portlarni qidirish';

  @override
  String get portsRoleOwner => 'Meniki';

  @override
  String get portsRoleMember => 'Qo\'shilgan';

  @override
  String get portsEmptyTitle => 'Bu yerda portlar yo\'q';

  @override
  String get portsEmptyHint => 'Boshqa filtrni tanlang yoki yangi port yarating.';

  @override
  String get portStatusTrack => 'Reja bo\'yicha';

  @override
  String get portStatusRisk => 'Xavf ostida';

  @override
  String get portVisibilityPublic => 'Ommaviy';

  @override
  String get portVisibilityLink => 'Havola orqali';

  @override
  String get portVisibilityPrivate => 'Shaxsiy';

  @override
  String get portVisibilityPublicHint => '“Kashf etish”da ko\'rinadi, har kim qo\'shilishni so\'rashi mumkin';

  @override
  String get portVisibilityLinkHint => 'Ro\'yxatda yo\'q, havolasi bor har kim ko\'rishi va so\'rov yuborishi mumkin';

  @override
  String get portVisibilityPrivateHint => 'Faqat jamoangiz';

  @override
  String get portRoleAdmin => 'Admin';

  @override
  String portOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ta ochiq vazifa');
    return '$_temp0';
  }

  @override
  String get portNoOpenTasks => 'Ochiq vazifalar yo\'q';

  @override
  String get portCreateAction => 'Port yaratish';

  @override
  String get portName => 'Nomi';

  @override
  String get portNameHint => 'masalan, Mobil ilova dizaynini yangilash';

  @override
  String portPriceLabel(String currency) {
    return 'Narx, $currency';
  }

  @override
  String get portPriceHint => 'masalan, 1500';

  @override
  String get portOptional => 'Ixtiyoriy';

  @override
  String get portDescriptionHint => 'Maqsad, ish hajmi, havolalar…';

  @override
  String get portVisibility => 'Ko\'rinish';

  @override
  String get portChat => 'Port chati';

  @override
  String get portTabTimers => 'Taymerlar';

  @override
  String get portTabHiring => 'Ishga olish';

  @override
  String get portTabDocuments => 'Hujjatlar';

  @override
  String portOwnerLine(String name) {
    return 'Egasi: $name';
  }

  @override
  String get portClosedNote => 'Bu port yopilgan. Uning tarixi faqat o\'qish uchun qoladi.';

  @override
  String get portAbout => 'Port haqida';

  @override
  String get portPrice => 'Narx';

  @override
  String get portNoFixedPrice => 'Qat\'iy narx yo\'q';

  @override
  String get portHiringOpen => 'Ochiq';

  @override
  String get portHiringPaused => 'To\'xtatilgan';

  @override
  String get portHiringPausedButton => 'Ishga olish to\'xtatilgan';

  @override
  String get portOpenRoles => 'Ochiq rollar';

  @override
  String get portAnyRole => 'Istalgan rol. Port egasiga qanday yordam bera olishingizni yozing.';

  @override
  String get portMyStatusRequest => 'So\'rov yuborildi, port egasining javobi kutilmoqda';

  @override
  String get portMyStatusCandidate => 'Siz nomzodsiz';

  @override
  String get portMyStatusRejected => 'So\'rovingiz rad etildi';

  @override
  String get portMyStatusInvited => 'Siz bu portga taklif qilingansiz';

  @override
  String get portInvitationAccepted => 'Siz portga qo\'shildingiz';

  @override
  String get portViewOffer => 'Taklifni ko\'rish';

  @override
  String get portRequestSent => 'So\'rov yuborildi';

  @override
  String get portJoinTitle => 'Qo\'shilish so\'rovi';

  @override
  String portJoinHint(String name) {
    return '$name porti egasi so\'rovingizni ko\'rib chiqadi.';
  }

  @override
  String portJoinPrice(String currency) {
    return 'Sizning narxingiz, $currency';
  }

  @override
  String get portStatProgressHint => 'Vazifa darajasi bo\'yicha hisoblangan';

  @override
  String get portStatOpen => 'Ochiq vazifalar';

  @override
  String portStatOpenHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Rejada $count ta', zero: 'Rejada hech narsa yo\'q');
    return '$_temp0';
  }

  @override
  String get portStatReview => 'Tekshiruv kutmoqda';

  @override
  String get portStatNothingWaiting => 'Kutayotgan narsa yo\'q';

  @override
  String get portPaid => 'To\'langan';

  @override
  String portPaidOf(String paid, String total) {
    return '$total dan $paid';
  }

  @override
  String get portUpdated => 'Yangilangan';

  @override
  String get portView => 'Ko\'rish';

  @override
  String get portOpenTasksAction => 'Vazifalarni ochish';

  @override
  String get portOnlyOwnerManages => 'a\'zolarni faqat port egasi qo\'sha yoki chiqara oladi';

  @override
  String get portInviteHint => 'Unga bildirishnoma boradi va qabul qilgach qo\'shiladi.';

  @override
  String get portInviteSend => 'Taklifnoma yuborish';

  @override
  String portInviteSent(String name) {
    return 'Taklifnoma yuborildi: $name';
  }

  @override
  String get portUsernameHint => 'masalan, omar_haddad';

  @override
  String get portMemberTitle => 'Lavozim';

  @override
  String portAgreed(String amount) {
    return 'kelishilgan $amount';
  }

  @override
  String get portLockedUntilClose => 'port yopilguncha qulflangan';

  @override
  String portAdminOn(String name) {
    return '$name endi admin';
  }

  @override
  String portAdminOff(String name) {
    return '$name endi admin emas';
  }

  @override
  String get portRemove => 'Chiqarish';

  @override
  String portRemoveTitle(String name) {
    return '$name chiqarilsinmi?';
  }

  @override
  String get portRemoveMessage => 'U bu portga kirish huquqini yo\'qotadi.';

  @override
  String portRemoved(String name) {
    return '$name chiqarildi';
  }

  @override
  String get portPendingInvites => 'Kutilayotgan taklifnomalar';

  @override
  String portInvitedAgo(String time) {
    return '$time taklif qilingan';
  }

  @override
  String get portWaiting => 'Kutilmoqda';

  @override
  String get portKeep => 'Qoldirish';

  @override
  String get portInviteCancel => 'Taklifnomani bekor qilish';

  @override
  String portInviteCancelTitle(String name) {
    return '$name uchun taklifnoma bekor qilinsinmi?';
  }

  @override
  String get portInviteCancelMessage => 'Taklifnoma amal qilmay qoladi. Keyinroq qayta taklif qilishingiz mumkin.';

  @override
  String get portInviteCancelled => 'Taklifnoma bekor qilindi';

  @override
  String get portStageRequested => 'So\'rovlar';

  @override
  String get portStageCandidates => 'Nomzodlar';

  @override
  String get portStageAccepted => 'Qabul qilinganlar';

  @override
  String get portStageRejected => 'Rad etilganlar';

  @override
  String get portStageRequestedEmpty => 'Yangi so\'rovlar yo\'q.';

  @override
  String get portStageCandidatesEmpty => 'Hozircha nomzodlar yo\'q. “So\'rovlar” bo\'limidan odam qo\'shing.';

  @override
  String get portStageAcceptedEmpty => 'Hali hech kim qabul qilinmagan.';

  @override
  String get portStageRejectedEmpty => 'Rad etilgan so\'rovlar yo\'q.';

  @override
  String get portHiringStateClosed => 'Bu port yopilgan, ishga olish tugagan';

  @override
  String get portHiringStateOpen => 'Ishga olish ochiq, odamlar qo\'shilishni so\'rashi mumkin';

  @override
  String get portHiringStatePaused => 'Ishga olish to\'xtatilgan, yangi so\'rovlar qabul qilinmaydi';

  @override
  String get portPause => 'To\'xtatish';

  @override
  String get portPauseTitle => 'Ishga olish to\'xtatilsinmi?';

  @override
  String get portPauseMessage => 'Odamlar yangi so\'rov yubora olmaydi. Mavjud so\'rovlar shu yerda qoladi.';

  @override
  String get portPauseConfirm => 'Ishga olishni to\'xtatish';

  @override
  String get portHiringStartedToast => 'Ishga olish boshlandi';

  @override
  String get portHiringPausedToast => 'Ishga olish to\'xtatildi';

  @override
  String get portApplicant => 'Talabgor';

  @override
  String portRequestedOn(String date) {
    return 'So\'rov sanasi: $date';
  }

  @override
  String portAsked(String amount) {
    return 'So\'ragan narx: $amount';
  }

  @override
  String portOfferBadge(String amount) {
    return 'Taklif $amount, kutilmoqda';
  }

  @override
  String get portReject => 'Rad etish';

  @override
  String portRejectTitle(String name) {
    return '$name rad etilsinmi?';
  }

  @override
  String get portRejectMessage => 'So\'rov “Rad etilganlar” bo\'limiga o\'tadi.';

  @override
  String portRejected(String name) {
    return '$name rad etildi';
  }

  @override
  String get portReconsiderConfirm => 'Qayta ko\'rib chiqish';

  @override
  String portReconsiderTitle(String name) {
    return '$name qayta ko\'rib chiqilsinmi?';
  }

  @override
  String get portReconsiderMessage => 'So\'rov “So\'rovlar” bo\'limiga qaytadi.';

  @override
  String portMovedToRequested(String name) {
    return '$name “So\'rovlar” bo\'limiga o\'tkazildi';
  }

  @override
  String portCandidateTitle(String name) {
    return '$name nomzodlarga qo\'shilsinmi?';
  }

  @override
  String portCandidateMessage(String role) {
    return '$role roliga so\'rov yuborgan.';
  }

  @override
  String portCandidateMessageOffer(String role) {
    return '$role roliga so\'rov yuborgan. Keyin taklif yuborishingiz mumkin.';
  }

  @override
  String portAddedCandidate(String name) {
    return '$name nomzodlarga qo\'shildi';
  }

  @override
  String portAcceptTitle(String name) {
    return '$name qabul qilinsinmi?';
  }

  @override
  String portAcceptMessage(String name, String port, String role) {
    return '$name $port portiga $role sifatida qo\'shiladi.';
  }

  @override
  String portJoinedPort(String name, String port) {
    return '$name $port portiga qo\'shildi';
  }

  @override
  String get portJoinedBadge => 'Portga qo\'shildi';

  @override
  String get portOffer => 'Taklif';

  @override
  String portOfferTitleOwner(String name) {
    return '$name uchun taklif';
  }

  @override
  String portOfferTitleCandidate(String name) {
    return '$name yuborgan taklif';
  }

  @override
  String portOfferForRole(String applicant, String port) {
    return '$port porti uchun $applicant';
  }

  @override
  String portOfferFrom(String name) {
    return 'Kimdan: $name';
  }

  @override
  String get portOfferMake => 'Taklif qilish';

  @override
  String get portOfferChange => 'Taklifni o\'zgartirish';

  @override
  String get portOfferSend => 'Taklif yuborish';

  @override
  String get portOfferSent => 'Taklif yuborildi';

  @override
  String get portOfferAsked => 'So\'ragan narx';

  @override
  String get portOfferYourBid => 'Sizning narxingiz';

  @override
  String get portOfferAgreed => 'Kelishilgan';

  @override
  String get portOfferPendingTitle => 'Kutilayotgan taklif';

  @override
  String get portOfferWaiting => 'Javob kutilmoqda';

  @override
  String portOfferWaitingFor(String name) {
    return '$name javobi kutilmoqda.';
  }

  @override
  String get portOfferClosedHint => 'Bu port yopilgan, shuning uchun taklifni faqat rad etish mumkin.';

  @override
  String portOfferAcceptHint(String port) {
    return '$port portiga qo\'shilish uchun qabul qiling. Summa port yopilganda to\'lanadi.';
  }

  @override
  String get portOfferAccept => 'Taklifni qabul qilish';

  @override
  String portOfferJoined(String port) {
    return 'Siz $port portiga qo\'shildingiz';
  }

  @override
  String get portOfferDeclinedToast => 'Taklif rad etildi';

  @override
  String get portOfferWithdraw => 'Qaytarib olish';

  @override
  String get portOfferWithdrawnToast => 'Taklif qaytarib olindi';

  @override
  String get portOfferNone => 'Hozircha taklif yo\'q. Port egasi nomzodlarni ko\'rib chiqmoqda.';

  @override
  String get portOfferPayFirst => 'Avval port narxini to\'lang. Takliflarni to\'lov tasdiqlangach yuborish mumkin.';

  @override
  String portOfferAmount(String currency) {
    return 'Summa, $currency';
  }

  @override
  String portOfferAvailable(String amount) {
    return 'Port narxidan $amount gacha qoldi.';
  }

  @override
  String get portOfferNote => 'Izoh';

  @override
  String get portOfferNoteHint => 'Ish hajmi, muddatlar, bosqichlar…';

  @override
  String get portOfferHistory => 'Tarix';

  @override
  String get portOfferAccepted => 'Qabul qilingan';

  @override
  String get portOfferDeclined => 'Rad etilgan';

  @override
  String get portOfferWithdrawn => 'Qaytarib olingan';

  @override
  String get portOfferPending => 'Kutilmoqda';

  @override
  String portOfferAnswered(String created, String responded) {
    return '$created, javob: $responded';
  }

  @override
  String get portDocSearch => 'Nom yoki kalit bo\'yicha qidirish';

  @override
  String portUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ta yuklanmoqda…');
    return '$_temp0';
  }

  @override
  String portUploaded(String file, String key) {
    return '$file $key sifatida yuklandi';
  }

  @override
  String portDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ta fayl');
    return '$_temp0';
  }

  @override
  String get portDocEmptyTitle => 'Hozircha hujjatlar yo\'q';

  @override
  String get portDocEmptyHint => 'Texnik topshiriqlar, jadvallar, PDF yoki rasmlarni bir marta yuklang, keyin chatda kaliti orqali muhokama qiling.';

  @override
  String get portDocEmptyClosed => 'Bu port yopilgan va unda hujjatlar yo\'q.';

  @override
  String portDocNoMatch(String query) {
    return '“$query” ga mos hujjat yo\'q.';
  }

  @override
  String get portDocKindSheet => 'Jadval';

  @override
  String get portDocKindPdf => 'PDF';

  @override
  String portCopyKey(String key) {
    return 'Nusxalash: $key';
  }

  @override
  String portKeyCopied(String key) {
    return '$key nusxalandi, chatga joylang';
  }

  @override
  String portDownload(String name) {
    return 'Yuklab olish: $name';
  }

  @override
  String get portDocOpenFailed => 'Bu faylni ochib bo\'lmadi.';

  @override
  String get portDocDeleteMessage => 'Bu hujjat eslatilgan chat xabarlarida u o\'chirilgan deb ko\'rsatiladi.';

  @override
  String portDocDeleted(String name) {
    return '$name o\'chirildi';
  }

  @override
  String get portSettingsGeneral => 'Umumiy';

  @override
  String get portSettingsJobPost => 'Ish e\'loni';

  @override
  String get portSettingsSaved => 'Sozlamalar saqlandi';

  @override
  String get portPriceVerifiedHint => 'Qat\'iy narx. To\'langach, e\'longa “To\'lov tasdiqlangan” belgisi qo\'yiladi.';

  @override
  String get portRolesHint => 'Vergul bilan ajrating. Odamlar qo\'shilishni so\'raganda bittasini tanlaydi.';

  @override
  String get portRolesPlaceholder => 'Frontend dasturchi, Dizayner';

  @override
  String get portPayment => 'To\'lov';

  @override
  String portPay(String amount) {
    return '$amount to\'lash';
  }

  @override
  String get portPayStarting => 'Boshlanmoqda…';

  @override
  String portPayHintVerified(String amount) {
    return '$amount to\'langan. E\'londa “To\'lov tasdiqlangan” ko\'rinadi.';
  }

  @override
  String get portPayHintNothing => 'Bu port uchun hech narsa to\'lanmagan.';

  @override
  String get portPayHintNoPrice => 'Avval narx belgilang, so\'ng “To\'lov tasdiqlangan” belgisini olish uchun uni to\'lang.';

  @override
  String get portPayHintSave => 'To\'lashdan oldin yangi narxni saqlang.';

  @override
  String portPayHintPay(String amount) {
    return 'E\'longa “To\'lov tasdiqlangan” belgisini olish uchun $amount to\'lang.';
  }

  @override
  String portPaymentWaiting(String amount, String time) {
    return '$amount to\'lovi $time boshlangan, to\'lov tizimidan tasdiq kutilmoqda.';
  }

  @override
  String portPaymentPaidOn(String created, String paid) {
    return '$created, to\'langan: $paid';
  }

  @override
  String get portPaymentPending => 'Kutilmoqda';

  @override
  String get portPaymentPaid => 'To\'langan';

  @override
  String get portPaymentCancelled => 'Bekor qilingan';

  @override
  String get portPaymentRefunded => 'Qaytarilgan';

  @override
  String get portCloseHint =>
      'Portni “Yakunlangan” deb belgilaydi, har bir a\'zoga kelishilgan summani to\'laydi va narxning sarflanmagan qismini sizga qaytaradi. Buni ortga qaytarib bo\'lmaydi.';

  @override
  String get portCloseReview => 'Ko\'rib chiqish va yopish';

  @override
  String get portClosedPaid => 'Jamoaga to\'landi. Pul ularning “Daromad” balansida.';

  @override
  String get portTransferRefund => 'Sarflanmagan qism';

  @override
  String portFeeLine(String amount, String fee) {
    return '$amount, xizmat haqi $fee';
  }

  @override
  String portFee(String amount) {
    return 'xizmat haqi $amount';
  }

  @override
  String portCloseModalTitle(String name) {
    return '$name yopilsinmi?';
  }

  @override
  String get portCloseModalHint => 'Quyidagi har bir kishiga port narxidan to\'lanadi. Buni ortga qaytarib bo\'lmaydi.';

  @override
  String get portCloseRefund => 'Narxning sarflanmagan qismi';

  @override
  String get portCloseNothing => 'Bu port uchun hech narsa to\'lanmagan, u faqat “Yakunlangan” deb belgilanadi.';

  @override
  String portClosePaid(String amount) {
    return 'To\'langan: $amount';
  }

  @override
  String portClosePaidFee(String paid, String percent, String total) {
    return 'To\'langan: $paid, Portfly xizmat haqi $percent% = $total';
  }

  @override
  String get portClosedToast => 'Port yopildi, jamoaga to\'landi';

  @override
  String get portDangerZone => 'Xavfli hudud';

  @override
  String get portDeleteHint =>
      'Barcha vazifalar, hujjatlar, chat, a\'zolar va ishga olish ma\'lumotlarini o\'chiradi. To\'langan puli bor portni avval yopish kerak.';

  @override
  String get portDeleteMessage => 'Barcha vazifalar, hujjatlar, chat, a\'zolar va ishga olish ma\'lumotlari o\'chiriladi. Buni ortga qaytarib bo\'lmaydi.';

  @override
  String get portDeleteConfirm => 'Portni o\'chirish';

  @override
  String get portUnsaved => 'Saqlanmagan o\'zgarishlar bor';

  @override
  String get portDiscard => 'Bekor qilish';

  @override
  String get portAnalyticsCompleted => 'Bajarilgan';

  @override
  String portAnalyticsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Jami $count ta vazifa');
    return '$_temp0';
  }

  @override
  String get portAnalyticsBugs => 'Ochiq xatolar';

  @override
  String get portAnalyticsNoBugs => 'Ochiq xatolar yo\'q';

  @override
  String get portAnalyticsFixBugs => 'Keyingi relizgacha tuzating';

  @override
  String get portNoPriceSet => 'Narx belgilanmagan';

  @override
  String get portAnalyticsByStatus => 'Vazifalar holati bo\'yicha';

  @override
  String get portAnalyticsByStatusHint => 'Doska va reja birga';

  @override
  String get portAnalyticsWorkload => 'Ish yuki';

  @override
  String get portAnalyticsWorkloadHint => 'Har bir a\'zodagi ochiq vazifalar, daraja bo\'yicha';

  @override
  String portAnalyticsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ta ochiq');
    return '$_temp0';
  }

  @override
  String get portAnalyticsByType => 'Vazifalar turi bo\'yicha';

  @override
  String get portAnalyticsByTypeHint => 'Hikoyalar, vazifalar va xatolar';

  @override
  String get portAnalyticsFunnel => 'Ishga olish voronkasi';

  @override
  String get portAnalyticsFunnelHint => 'Bosqichlar bo\'yicha talabgorlar';

  @override
  String get portStatusReviewTask => 'Tekshiruvda';

  @override
  String get portTypeStories => 'Hikoyalar';

  @override
  String get portTypeBugs => 'Xatolar';

  @override
  String get portCreateDiscardTitle => 'Portdan voz kechasizmi?';

  @override
  String get portCreateDiscardHint => 'Kiritganlaringiz saqlanmaydi.';

  @override
  String get portCreateDiscard => 'Voz kechish';

  @override
  String get portStepBasicsTitle => 'Port nima haqida?';

  @override
  String get portStepBasicsHint => 'Aniq nom bering va maqsadni yozing.';

  @override
  String get portStepTermsTitle => 'Narx va muddat';

  @override
  String get portStepTermsHint => 'Ikkalasini keyin ham o\'zgartirish mumkin.';

  @override
  String get portStepTeamTitle => 'Kim ko\'ra oladi?';

  @override
  String get portStepTeamHint => 'Ko\'rinishni va kerakli rollarni tanlang.';

  @override
  String portStepOf(String step, String total) {
    return '$step-bosqich, jami $total';
  }

  @override
  String get portNext => 'Keyingi';

  @override
  String get portPreview => 'Ko\'rinishi';

  @override
  String portInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count kundan keyin');
    return '$_temp0';
  }

  @override
  String get portRolesLabel => 'Kerakli rollar';

  @override
  String get portRoleAdd => 'Rol qo\'shish';

  @override
  String get portRoleRemove => 'Rolni olib tashlash';

  @override
  String portInvitedTo(String port) {
    return 'Sizni $port portiga taklif qilishdi';
  }

  @override
  String get portsAssignedToMe => 'Menga biriktirilgan';

  @override
  String get portsDueSoon => 'Muddati yaqin';

  @override
  String get portsNoMyTasks => 'Sizga biriktirilgan ochiq vazifalar yo\'q.';

  @override
  String get portsSelectHint => 'Xulosasini ko\'rish va ochish uchun portni tanlang.';

  @override
  String get portYourRole => 'Rolingiz';

  @override
  String get portProfessions => 'Kasblar';

  @override
  String get portSkills => 'Ko\'nikmalar';

  @override
  String get portProfessionsSearch => 'Kasblarni qidirish…';

  @override
  String get portSkillsSearch => 'Ko\'nikmalarni qidirish…';

  @override
  String get portTagsAddMore => 'Yana qo\'shish…';

  @override
  String portProfessionsLimit(String max) {
    return 'Ko\'pi bilan $max ta kasb';
  }

  @override
  String portSkillsLimit(String max) {
    return 'Ko\'pi bilan $max ta ko\'nikma';
  }

  @override
  String portProfessionsEmpty(String query) {
    return '“$query” bo\'yicha kasb topilmadi';
  }

  @override
  String portSkillsEmpty(String query) {
    return '“$query” ga mos ko\'nikma yo\'q';
  }

  @override
  String portTagRemove(String name) {
    return 'Olib tashlash: $name';
  }

  @override
  String get settingsAppearance => 'Ko\'rinish';

  @override
  String get theme => 'Mavzu';

  @override
  String get themeSystem => 'Tizim';

  @override
  String get themeLight => 'Yorug\'';

  @override
  String get themeDark => 'Qorong\'i';

  @override
  String get settingsProfileHint => 'Surat, ism, o\'zingiz haqingizda va ish afzalliklari.';

  @override
  String get settingsSecurity => 'Xavfsizlik';

  @override
  String get settingsSecurityHint => 'Parol, ikki bosqichli kirish, telefon va qurilmalar.';

  @override
  String get settingsBilling => 'Tarif va limitlar';

  @override
  String get settingsBillingHint => 'Tarifingiz, nimalardan foydalanganingiz va Premium nima berishi.';

  @override
  String get settingsPlanFree => 'Bepul';

  @override
  String get settingsPlanTitle => 'Tarifingiz';

  @override
  String get settingsCurrentPlan => 'Joriy tarif';

  @override
  String get settingsPlanFreeHint => 'Premium sizga kuniga ko\'proq so\'rov va port, kattaroq jamoa va qidiruvda yuqori o\'rin beradi.';

  @override
  String get settingsPaymentSoon => 'Onlayn to\'lov tez orada.';

  @override
  String get settingsCompare => 'Bepul va Premium';

  @override
  String get settingsCompareHint =>
      'Kunlik limitlar oxirgi 24 soat bo\'yicha hisoblanadi. Premium tugaganda hech narsa o\'chirilmaydi — faqat bepul limitlardan ortiq qo\'sha olmaysiz.';

  @override
  String get settingsUnlimited => 'Cheksiz';

  @override
  String get settingsLimitActivePorts => 'Faol portlar';

  @override
  String get settingsStorageByPort => 'Portlar bo\'yicha xotira';

  @override
  String get settingsStorageHint => 'Portlaringiz qancha joy egallaydi, har bir port bo\'yicha.';

  @override
  String settingsStorageOf(String size) {
    return '$size dan';
  }

  @override
  String get settingsStorageChatImagesTitle => 'Chat rasmlari';

  @override
  String settingsStorageUpsell(String size) {
    return 'Premium\'da $size.';
  }

  @override
  String get settingsStorageEmpty => 'Hali fayllar yo\'q';

  @override
  String get settingsStorageEmptyHint => 'Portlaringizdagi hujjatlar va chat rasmlari, kim yuklagan bo\'lishidan qat\'i nazar, shu yerda ko\'rinadi.';

  @override
  String get settingsSeePremium => 'Premiumni ko\'rish';

  @override
  String get settingsStorageByPortHint =>
      'Barcha portlaringizdagi fayllar, kim yuklagan bo\'lishidan qat\'i nazar, xotirangizga hisoblanadi. Yakunlangan portlar ham hisoblanadi — keraksiz fayllarni o\'chiring.';

  @override
  String settingsStorageChatImages(String size) {
    return 'chat rasmlari $size';
  }

  @override
  String get settingsLimitDailyPorts => 'Kuniga yangi portlar';

  @override
  String get settingsLimitMembers => 'Har bir portda a\'zolar';

  @override
  String get settingsLimitStorage => 'Xotira';

  @override
  String get settingsLimitInvites => 'Kuniga taklifnomalar';

  @override
  String get settingsLimitRequests => 'Kuniga so\'rovlar';

  @override
  String get settingsLimitOpenRequests => 'Bir vaqtda kutilayotgan so\'rovlar';

  @override
  String get settingsLimitProjects => 'Portfolio ishlari';

  @override
  String get settingsLimitPhotos => 'Har bir ishdagi suratlar';

  @override
  String get settingsLimitFeatured => 'Ajratilgan ishlar';

  @override
  String get settingsLimitSkills => 'Ko\'nikmalar';

  @override
  String get settingsLimitAnalyticsDays => 'Profil analitikasi tarixi';

  @override
  String get settingsPerkTop => 'Talabgorlar ro\'yxati tepasida';

  @override
  String get settingsPerkSearch => '“Mutaxassislar” qidiruvida yuqorida';

  @override
  String get settingsUsagePorts => 'Yangi portlar, 24 soat';

  @override
  String get settingsUsageRequests => 'So\'rovlar, 24 soat';

  @override
  String get settingsUsageOpenRequests => 'Kutilayotgan so\'rovlar';

  @override
  String get settingsUsageInvites => 'Taklifnomalar, 24 soat';

  @override
  String get settingsUploadPhoto => 'Surat yuklash';

  @override
  String get settingsRemovePhoto => 'Olib tashlash';

  @override
  String get settingsRemovePhotoTitle => 'Profil surati olib tashlansinmi?';

  @override
  String get settingsRemovePhotoMessage => 'Uning o\'rniga bosh harflaringiz ko\'rinadi.';

  @override
  String get settingsPhotoHint => 'Kvadrat, kamida 400×400 px. JPEG, PNG yoki WebP.';

  @override
  String get settingsPhotoUpdated => 'Surat yangilandi';

  @override
  String get settingsPhotoRemoved => 'Surat olib tashlandi';

  @override
  String get settingsVerifiedName => 'Hujjatlaringiz bilan tasdiqlangan — ismni o\'zgartirish uchun qo\'llab-quvvatlash xizmatiga murojaat qiling.';

  @override
  String get settingsBio => 'O\'zingiz haqingizda';

  @override
  String get settingsBioHint => 'Ko\'nikmalar, tajriba va ta\'lim portfoliongizda joylashgan.';

  @override
  String get settingsBirthday => 'Tug\'ilgan kun';

  @override
  String get settingsTimezone => 'Vaqt zonasi';

  @override
  String get settingsNothingFound => 'Hech narsa topilmadi';

  @override
  String get settingsOpenToWorkHint => 'Ommaviy profilingizda ko\'rinadi — mijozlar va port egalari yangi ish olishingizni ko\'radi.';

  @override
  String get settingsPasswordHintNever => 'Boshqa joyda ishlatmagan kuchli parolingizdan foydalaning.';

  @override
  String settingsPasswordChangedAgo(String ago) {
    return 'Oxirgi marta $ago o\'zgartirilgan.';
  }

  @override
  String get settingsCurrentPassword => 'Joriy parol';

  @override
  String get settingsOtherDevicesSignedOut => 'Boshqa qurilmalardan chiqiladi.';

  @override
  String get settingsPasswordChanged => 'Parol o\'zgartirildi. Boshqa qurilmalardan chiqildi.';

  @override
  String get settingsEnabled => 'Yoqilgan';

  @override
  String get settingsConnected => 'Ulangan';

  @override
  String get settingsSetUp => 'Sozlash';

  @override
  String get settingsDisable => 'O\'chirish';

  @override
  String get settingsChange => 'O\'zgartirish';

  @override
  String get settingsConnect => 'Ulash';

  @override
  String get settingsDisconnect => 'Uzish';

  @override
  String get settingsConfirm => 'Tasdiqlash';

  @override
  String get settingsTotpOnHint => 'Yoqilgan — kirishda ilovangizdagi kod so\'raladi.';

  @override
  String get settingsTotpOffHint => 'Google Authenticator, 1Password, Aegis… kodlari';

  @override
  String get settingsTotpSetupTitle => 'Autentifikator ilovasini sozlash';

  @override
  String get settingsTotpDisableTitle => 'Autentifikator ilovasi o\'chirilsinmi?';

  @override
  String get settingsTotpScan => 'QR kodni autentifikator ilovangiz bilan skanerlang, so\'ng u ko\'rsatgan 6 xonali kodni kiriting.';

  @override
  String get settingsOpenAuthenticator => 'Autentifikator ilovasini ochish';

  @override
  String get settingsManualKey => 'Skanerlay olmayapsizmi? Bu kalitni qo\'lda kiriting';

  @override
  String get settingsKeyCopied => 'Kalit nusxalandi';

  @override
  String get settingsAppCode => 'Ilovadagi kod';

  @override
  String get settingsConfirmPassword => 'Parolingizni tasdiqlang';

  @override
  String get settingsTurnOn => 'Yoqish';

  @override
  String get settingsTotpOff => 'Autentifikator ilovasi o\'chirilgan.';

  @override
  String get settingsRecoveryTitle => 'Zaxira kodlaringizni saqlang';

  @override
  String get settingsRecoveryHint =>
      'Har bir kod bir marta ishlaydi. Xavfsiz joyda saqlang: parolni unutsangiz, bitta kod uni tiklaydi va autentifikatorni o‘chiradi.';

  @override
  String get settingsCodesCopied => 'Kodlar nusxalandi';

  @override
  String get settingsSavedThem => 'Saqlab oldim';

  @override
  String get settingsPhoneTelegram => 'Telefon va Telegram';

  @override
  String settingsPhoneOnHint(String phone) {
    return '$phone — shu raqam bilan kiring; kodlar va parolni tiklash Telegramga keladi.';
  }

  @override
  String get settingsPhoneOffHint => 'Raqam bilan kirish va parolni tiklash uchun telefoningizni Telegram botimiz orqali ulang.';

  @override
  String get settingsLinkPhoneTitle => 'Telefon raqamini ulash';

  @override
  String get settingsPhoneNumber => 'Telefon raqami';

  @override
  String settingsPhoneCodeWaiting(String phone) {
    return 'Agar $phone Telegram botimizda tasdiqlangan bo\'lsa, kod o\'sha Telegramda kutmoqda.';
  }

  @override
  String get settingsBotStep => 'Kod kelmadimi? Raqamingizni botda tasdiqlang: uni oching va “Raqamni yuborish” tugmasini bosing, so\'ng kodni qayta yuboring.';

  @override
  String get settingsOpenBot => 'Telegram botni ochish';

  @override
  String get settingsChangeNumber => 'Raqamni almashtirish';

  @override
  String settingsResendIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(seconds, locale: localeName, other: '$seconds soniyadan so\'ng qayta yuborish');
    return '$_temp0';
  }

  @override
  String get settingsPhoneLinked => 'Telefon va Telegram ulandi.';

  @override
  String get settingsPhoneUnlinked => 'Telefon va Telegram uzildi.';

  @override
  String get settingsUnlinkPhoneTitle => 'Telefon va Telegram uzilsinmi?';

  @override
  String get settingsUnlinkPhoneHint => 'Bu raqam bilan kira olmaysiz, kirish kodlari va parolni tiklash endi Telegramga kelmaydi.';

  @override
  String get settingsProofConfirmWith => 'Bu siz ekanligingizni tasdiqlash usuli';

  @override
  String get settingsProofTelegramOption => 'Hozirgi Telegram';

  @override
  String get settingsProofTelegramLabel => 'Hozirgi Telegramingizdagi kod';

  @override
  String get settingsProofTelegramHint => 'Uni shu akkauntga ulangan Telegramga yubordik.';

  @override
  String get settingsProofTotpHint => 'Autentifikator ilovangizni oching va 6 xonali kodni kiriting.';

  @override
  String get settingsProofSessionOption => 'Telegramimni yo\'qotdim';

  @override
  String get settingsProofSessionHint => 'Kod kerak emas. Bu faqat ancha vaqtdan beri kirilgan qurilmada ishlaydi.';

  @override
  String get settingsSessions => 'Faol seanslar';

  @override
  String settingsSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ta qurilmada kirilgan');
    return '$_temp0';
  }

  @override
  String settingsSessionTooNew(String date) {
    return 'Xavfsizligingiz uchun bu qurilma boshqa qurilmalardagi seanslarni $date dan yakunlay oladi. Bu qurilmadan har doim chiqishingiz mumkin.';
  }

  @override
  String get settingsThisDevice => 'Bu qurilma';

  @override
  String get settingsThisDeviceName => 'bu qurilma';

  @override
  String get settingsUnknownDevice => 'Noma\'lum qurilma';

  @override
  String get settingsUnknownLocation => 'Noma\'lum joylashuv';

  @override
  String get settingsActiveNow => 'Hozir faol';

  @override
  String get settingsSignOut => 'Chiqish';

  @override
  String settingsSignOutDeviceTitle(String device) {
    return '${device}dan chiqilsinmi?';
  }

  @override
  String get settingsSignOutDeviceMessage => 'U qurilmada qayta kirish kerak bo\'ladi.';

  @override
  String get settingsDeviceSignedOut => 'Qurilmadan chiqildi.';

  @override
  String get settingsSignOutOthers => 'Boshqalaridan chiqish';

  @override
  String get settingsSignOutOthersTitle => 'Boshqa qurilmalardan chiqilsinmi?';

  @override
  String settingsSignOutOthersMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Boshqa $count ta qurilmada qayta kirish kerak bo\'ladi. Bu yerda kirgan holda qolasiz.',
    );
    return '$_temp0';
  }

  @override
  String get settingsOthersSignedOut => 'Boshqa qurilmalardan chiqildi.';

  @override
  String get settingsSignOutEverywhere => 'Hamma joydan chiqish';

  @override
  String get settingsSignOutEverywhereTitle => 'Hamma joydan chiqilsinmi?';

  @override
  String get settingsSignOutEverywhereMessage => 'Barcha qurilmalardan, shu jumladan bundan ham chiqiladi. Qayta kirishingiz kerak bo\'ladi.';

  @override
  String get settingsActivity => 'Oxirgi kirishlar';

  @override
  String get settingsNoActivity => 'Hozircha faollik yo\'q';

  @override
  String get settingsEventReset => 'Parolni tiklash';

  @override
  String get settingsResultSuccess => 'Muvaffaqiyatli';

  @override
  String get settingsResultFailed => 'Muvaffaqiyatsiz';

  @override
  String get settingsResultIncomplete => 'Yakunlanmagan';

  @override
  String get settingsUsernameChange => 'Username\'ni o\'zgartirish';

  @override
  String get settingsUsernameNew => 'Yangi username';

  @override
  String get settingsUsernameRule => 'Oyiga bir marta o\'zgartirish mumkin.';

  @override
  String get settingsUsernameWarning => 'Oyiga bir marta o\'zgartirish mumkin. Eski username\'li havolalar ishlamay qoladi.';

  @override
  String settingsUsernameNext(String date) {
    return '$date dan keyin yana o\'zgartirish mumkin.';
  }

  @override
  String get settingsUsernameVerified => 'Tasdiqlangan akkaunt username\'ni o\'zgartira olmaydi.';

  @override
  String get settingsUsernameChanged => 'Username o\'zgartirildi.';

  @override
  String settingsUsernameConfirmTitle(String username) {
    return 'Username @$username ga o\'zgartirilsinmi?';
  }

  @override
  String get settingsUsernameConfirmHint => 'Keyingi 30 kun davomida uni qayta o\'zgartira olmaysiz.';

  @override
  String get settingsDesktop => 'Shu kompyuterda';

  @override
  String get settingsDesktopAlerts => 'Bildirishnomalarni ekranda ko\'rsatish';

  @override
  String get settingsDesktopAlertsHint => 'Yangi xabarlar, vazifalar va so\'rovlar. Ochiq turgan chat jim turadi.';

  @override
  String get settingsDesktopTray => 'Yopilganda ham ishlab tursin';

  @override
  String get settingsDesktopTrayHint => 'Oyna yopiladi, soat yonidagi belgi qoladi.';

  @override
  String get settingsDesktopAutostart => 'Kompyuter yonganda ochilsin';

  @override
  String settingsDesktopVersion(String version) {
    return 'Versiya: $version';
  }

  @override
  String get settingsDesktopTimer => 'Timer boshqa oynalar ustida';

  @override
  String get settingsDesktopTimerHint => 'Timeringiz yurganda ekranda kichik soat turadi. Uni istalgan joyga surish va undan vazifani almashtirish mumkin.';

  @override
  String get taskScreenTitle => 'Vazifalarim';

  @override
  String get taskScopeMine => 'Meniki';

  @override
  String get taskEditTitle => 'Vazifani tahrirlash';

  @override
  String get taskCreate => 'Vazifa yaratish';

  @override
  String get taskDone => 'Tayyor';

  @override
  String taskProgressHint(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(total, locale: localeName, other: '$total ta vazifadan');
    return '$_temp0 $done tasi bajarildi';
  }

  @override
  String taskPriorityOf(String name) {
    return 'Muhimlik: $name';
  }

  @override
  String taskLevelOf(String name) {
    return 'Daraja: $name';
  }

  @override
  String get taskTabActive => 'Faol';

  @override
  String get taskTabDoing => 'Jarayonda';

  @override
  String get taskTabDone => 'Bajarilgan';

  @override
  String get taskAllPorts => 'Barcha portlar';

  @override
  String taskFilterOverdue(String count) {
    return 'Muddati o\'tgan · $count';
  }

  @override
  String get taskFilterHigh => 'Yuqori muhimlik';

  @override
  String get taskClearFilters => 'Filtrlarni tozalash';

  @override
  String get taskQuickAddHint => 'Vazifa qo\'shing… Enter bosing';

  @override
  String taskAdded(String key) {
    return '$key qo\'shildi';
  }

  @override
  String taskDragToReorder(String key) {
    return '$key ni surish: torting';
  }

  @override
  String get taskEmptyTitle => 'Bu yerda hech narsa yo\'q';

  @override
  String get taskEmptyFiltered => 'Bu filtrlarga mos vazifa yo\'q.';

  @override
  String get taskEmptyCalm => 'Bu ko\'rinishda vazifalar yo\'q. Dam oling.';

  @override
  String get taskEmptyTeam => 'Siz egalik qiladigan yoki boshqaradigan portlar vazifalari shu yerda ko\'rinadi.';

  @override
  String get taskEmptyMine => 'Portlaringizda sizga biriktirilgan vazifalar shu yerda ko\'rinadi.';

  @override
  String get taskUpdated => 'Yangilangan';

  @override
  String get taskUnassigned => 'Biriktirilmagan';

  @override
  String get taskFieldLevel => 'Daraja';

  @override
  String get taskFieldAssignees => 'Ijrochilar';

  @override
  String get taskFieldPlace => 'Qayerga qo\'shish';

  @override
  String get taskTitleHint => 'masalan, To\'lov xatolariga qayta urinish tugmasini qo\'shish';

  @override
  String get taskDescriptionHint => 'Tafsilotlar, havolalar, qabul mezonlari…';

  @override
  String get taskPlaceBoardHint => 'Darhol doskada';

  @override
  String get taskPlaceBacklogHint => 'Keyinroqqa rejalashtiring';

  @override
  String get taskNoPorts => 'Hozircha portlar yo\'q';

  @override
  String get taskNoPortsHint => 'Vazifalar siz egalik qiladigan yoki boshqaradigan portlarda bo\'ladi. Avval port yarating.';

  @override
  String taskDeleteTitle(String key) {
    return '$key o\'chirilsinmi?';
  }

  @override
  String get taskDeleteMessage => 'Vazifa butun jamoa uchun portdan o\'chiriladi. Buni ortga qaytarib bo\'lmaydi.';

  @override
  String get taskDeleted => 'Vazifa o\'chirildi';

  @override
  String get taskPortClosedNote => 'Bu port yopilgan, shuning uchun vazifalari faqat o\'qish uchun.';

  @override
  String get taskReadOnlyNote => 'Bu vazifani faqat port egasi, admin yoki ijrochi o\'zgartira oladi.';

  @override
  String get taskResume => 'Davom ettirish';

  @override
  String get taskPause => 'Pauza';

  @override
  String get taskReopen => 'Qayta ochish';

  @override
  String get taskYourTimer => 'Taymeringiz';

  @override
  String get taskTimeSpent => 'Sarflangan vaqt';

  @override
  String taskTotalSpent(String time) {
    return 'Jami $time';
  }

  @override
  String get taskNoTimeTracked => 'Hozircha vaqt hisoblanmagan.';

  @override
  String get taskTimerDoneHint => 'Bu vazifa bajarilgan. Vaqtni hisoblash uchun uni qayta oching.';

  @override
  String get taskTimerReviewHint => 'Bu vazifa tekshiruvda. «Jarayonda»ga qaytgach, vaqt yana hisoblanadi.';

  @override
  String taskSpentMinutes(String minutes) {
    return '$minutes daq';
  }

  @override
  String taskSpentHours(String hours) {
    return '$hours soat';
  }

  @override
  String taskBoardSummary(String done, String open) {
    return 'Ochiq: $open · Bajarilgan: $done';
  }

  @override
  String taskBacklogSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '“Vazifalar”ga o\'tmagan $count ta ochiq vazifa');
    return '$_temp0';
  }

  @override
  String get taskBacklogPlanHint => '“Vazifalar”ga nima o\'tishini port egasi va adminlar rejalashtiradi';

  @override
  String get taskBacklogEmpty => 'Reja bo\'sh. Barcha vazifalar “Vazifalar” bo\'limida.';

  @override
  String get taskMoveTo => 'Ko\'chirish…';

  @override
  String get taskMoveToBoard => '“Vazifalar”ga o\'tkazish';

  @override
  String taskMovedToBoard(String key) {
    return '$key “Vazifalar”ga o\'tkazildi';
  }

  @override
  String get taskEmptyTodo => 'Bajariladigan vazifa yo\'q. Rejadan o\'tkazing yoki yangisini qo\'shing.';

  @override
  String get taskEmptyProgress => 'Jarayonda hech narsa yo\'q.';

  @override
  String get taskEmptyReview => 'Tekshiruv kutayotgan narsa yo\'q.';

  @override
  String get taskEmptyDone => 'Hozircha bajarilgan narsa yo\'q.';

  @override
  String get taskPeriodWeek => 'Shu hafta';

  @override
  String get taskPeriodMonth => 'Shu oy';

  @override
  String get taskPeriodAll => 'Butun vaqt';

  @override
  String get taskPeriodTodayHint => 'Yarim tundan beri';

  @override
  String get taskPeriodWeekHint => 'Dushanbadan beri';

  @override
  String get taskPeriodMonthHint => 'Oyning 1-sanasidan beri';

  @override
  String get taskPeriodAllHint => 'Port boshlanganidan beri';

  @override
  String get taskTimersMember => 'A\'zo';

  @override
  String get taskTimersEveryone => 'Hamma';

  @override
  String get taskTimersOnlyYours => 'Bu yerda faqat o\'z vaqtingiz ko\'rsatiladi';

  @override
  String get taskTimersTracked => 'Hisoblangan vaqt';

  @override
  String get taskTimersRunning => 'Hozir ishlamoqda';

  @override
  String taskTimersRunningHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'taymer ishlamoqda');
    return '$_temp0';
  }

  @override
  String get taskTimersNobody => 'Hech kim hisoblamayapti';

  @override
  String taskTimersTasksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vaqt yozilgan vazifa');
    return '$_temp0';
  }

  @override
  String get taskTimersPeople => 'Odamlar';

  @override
  String get taskTimersPeopleHint => 'vaqt hisoblagan';

  @override
  String get taskTimersEntries => 'Yozuvlar';

  @override
  String get taskTimersEntriesHint => 'ish davrlari';

  @override
  String get taskTimersLive => 'Jonli, har soniyada yangilanadi';

  @override
  String get taskTimersNoneRunning => 'Taymerlar ishlamayapti. Vaqtni hisoblash uchun vazifani oching va “Boshlash”ni bosing.';

  @override
  String get taskTimersByMember => 'A\'zolar bo\'yicha';

  @override
  String get taskTimersByTask => 'Vazifalar bo\'yicha';

  @override
  String get taskTimersNothing => 'Bu davrda vaqt hisoblanmagan.';

  @override
  String get taskTimersLog => 'Vaqt jurnali';

  @override
  String get taskTimersLogHint => 'Har bir boshlash va pauza, yangilari birinchi';

  @override
  String get taskTimersLogEmpty => 'Hozircha vaqt hisoblanmagan';

  @override
  String get taskTimersLogEmptyHint => 'Doskada vazifani oching va “Boshlash”ni bosing. Har bir ish davri shu yerda ko\'rinadi.';

  @override
  String get taskTimersNow => 'hozir';

  @override
  String get commonHigh => 'Yuqori';

  @override
  String get commonMedium => 'O\'rta';

  @override
  String get commonLow => 'Past';

  @override
  String get taskLevelEasy => 'Oson';

  @override
  String get taskLevelNormal => 'O\'rtacha';

  @override
  String get taskLevelHard => 'Qiyin';

  @override
  String get taskTypeStory => 'Hikoya';

  @override
  String get commonTask => 'Vazifa';

  @override
  String get taskTypeBug => 'Xato';

  @override
  String get taskFilters => 'Filtrlar';

  @override
  String get taskViewTable => 'Jadval';

  @override
  String get taskViewBoard => 'Taxta';

  @override
  String get taskTimerRunning => 'Timeringiz yuryapti';

  @override
  String get taskTimerLong => 'Timeringiz hali yuryapti — ishni to\'xtatgan bo\'lsangiz, pauza qiling';

  @override
  String get taskTeamWorking => 'Jamoa hozir ishlayapti';

  @override
  String get taskSortByPriority => 'Muhimlik bo\'yicha tartiblash';

  @override
  String get taskSortConfirmTitle => 'Muhimlik bo\'yicha tartiblansinmi?';

  @override
  String get taskSortConfirmText =>
      'Bu ro\'yxatdagi vazifalar Yuqori → O\'rta → Past tartibida joylashadi. Qo\'lda qo\'yilgan tartib almashadi — keyin yana surishingiz mumkin.';

  @override
  String get taskSort => 'Tartiblash';

  @override
  String get taskSorted => 'Muhimlik bo\'yicha tartiblandi';

  @override
  String taskSpentYears(String years) {
    return '$years yil';
  }

  @override
  String taskSpentMonths(String months) {
    return '$months oy';
  }

  @override
  String taskSpentDays(String days) {
    return '$days kun';
  }

  @override
  String taskSpentSeconds(String seconds) {
    return '$seconds son';
  }

  @override
  String get taskByStatus => 'Holat bo\'yicha';

  @override
  String get taskByPriority => 'Muhimlik bo\'yicha';

  @override
  String get taskByPort => 'Portlar bo\'yicha';

  @override
  String get taskSelectHint => 'Tafsilotlarni ko\'rish uchun vazifani tanlang.';

  @override
  String get taskByPerson => 'Odamlar bo\'yicha';

  @override
  String taskPersonStat(String open, String percent) {
    return 'Ochiq: $open · $percent% tayyor';
  }

  @override
  String get taskBoardNoPorts => 'Taxtada siz egasi yoki admini bo\'lgan ochiq portlar ko\'rinadi.';

  @override
  String get taskAddImages => 'Rasm qo\'shish';

  @override
  String taskImageNumber(String number) {
    return '$number-rasm';
  }

  @override
  String taskImagesHint(String count) {
    return '$count tagacha rasm.';
  }

  @override
  String taskImagesLimit(String count) {
    return 'Vazifaga $count tagacha rasm biriktirish mumkin.';
  }

  @override
  String taskCreatedImagesFailed(String key, String reason) {
    return '$key yaratildi, lekin ba\'zi rasmlar yuklanmadi: $reason';
  }

  @override
  String taskSavedImagesFailed(String reason) {
    return 'Saqlandi, lekin ba\'zi rasmlar yangilanmadi: $reason';
  }

  @override
  String get taskImagesOnly => 'Faqat rasm biriktirish mumkin — boshqa fayllarni “Hujjatlar”ga yuklang.';

  @override
  String get timerPanelPaused => 'Pauzada';

  @override
  String get timerPanelMyTasks => 'Mening vazifalarim';

  @override
  String get timerPanelNoTasks => 'Boshqa ochiq vazifa yo\'q';

  @override
  String get timerPanelOpen => 'Vazifani ochish';
}
