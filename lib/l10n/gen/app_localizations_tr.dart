// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get signIn => 'Giriş yap';

  @override
  String get signUp => 'Hesap oluştur';

  @override
  String get logOut => 'Çıkış yap';

  @override
  String get logOutConfirm => 'Bu cihazda Portfly\'dan çıkış yapılsın mı?';

  @override
  String get loginWelcome => 'Tekrar hoş geldiniz';

  @override
  String get loginHint => 'Kullanıcı adınız veya telefon numaranızla giriş yapın';

  @override
  String get loginField => 'Kullanıcı adı veya telefon';

  @override
  String get password => 'Şifre';

  @override
  String get passwordRepeat => 'Şifreyi tekrarlayın';

  @override
  String get passwordsDiffer => 'Şifreler eşleşmiyor';

  @override
  String get forgotPassword => 'Şifremi unuttum';

  @override
  String get noAccount => 'Portfly\'da yeni misiniz?';

  @override
  String get haveAccount => 'Zaten hesabınız var mı?';

  @override
  String get verifyTitle => 'Siz olduğunuzu onaylayın';

  @override
  String get methodTelegram => 'Telegram';

  @override
  String get methodTotp => 'Kimlik doğrulama uygulaması';

  @override
  String get verifyTelegramHint => 'Telegram\'a gönderdiğimiz kodu girin';

  @override
  String get verifyTotpHint => 'Kimlik doğrulama uygulamanızdaki kodu girin';

  @override
  String get code => 'Kod';

  @override
  String get resendCode => 'Kodu tekrar gönder';

  @override
  String get codeSent => 'Kod gönderildi';

  @override
  String get useAnotherLogin => 'Başka bir hesap kullan';

  @override
  String get signupTitle => 'Portfly\'a katılın';

  @override
  String get signupHint => 'İş bulun, ekip kurun ve portfolyonuzu gösterin';

  @override
  String get firstName => 'Ad';

  @override
  String get lastName => 'Soyadı';

  @override
  String get resetTitle => 'Şifrenizi sıfırlayın';

  @override
  String get resetHint => 'Hesabınıza bağlı Telegram\'a bir kod göndereceğiz';

  @override
  String get resetCodeHint =>
      'Telegram\'dan gelen kodu girin. Kimlik doğrulama uygulaması kullanıyorsanız bunun yerine kurtarma kodunu girin: uygulama kapatılır.';

  @override
  String get sendCode => 'Kodu gönder';

  @override
  String get newPassword => 'Yeni şifre';

  @override
  String get authenticatorCode => 'Kimlik doğrulama kodu';

  @override
  String get changePassword => 'Şifreyi değiştir';

  @override
  String get passwordChanged => 'Şifre değiştirildi. Artık giriş yapabilirsiniz.';

  @override
  String get errGeneric => 'Bir şeyler ters gitti. Lütfen tekrar deneyin.';

  @override
  String get errNetwork => 'Sunucuya bağlanılamıyor. İnternetinizi kontrol edin.';

  @override
  String get errUnauthorized => 'Oturumunuzun süresi doldu. Lütfen yeniden giriş yapın.';

  @override
  String get errForbidden => 'Buna erişiminiz yok.';

  @override
  String get errNotFound => 'Bulunamadı.';

  @override
  String get errTooManyRequests => 'Çok fazla istek. Lütfen biraz bekleyin.';

  @override
  String get errServer => 'Sunucuda sorun var. Lütfen birazdan tekrar deneyin.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get cancel => 'İptal';

  @override
  String get close => 'Kapat';

  @override
  String get save => 'Kaydet';

  @override
  String get saved => 'Kaydedildi';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Düzenle';

  @override
  String get back => 'Geri';

  @override
  String get next => 'İleri';

  @override
  String get search => 'Ara';

  @override
  String get loading => 'Yükleniyor…';

  @override
  String get showMore => 'Daha fazla göster';

  @override
  String get language => 'Dil';

  @override
  String get minimize => 'Küçült';

  @override
  String get maximize => 'Büyüt';

  @override
  String get restoreDown => 'Önceki boyut';

  @override
  String get navPorts => 'Portlar';

  @override
  String get navTasks => 'Görevler';

  @override
  String get navMessages => 'Mesajlar';

  @override
  String get navNotifications => 'Bildirimler';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get navProfile => 'Profil';

  @override
  String get justNow => 'az önce';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count dakika önce');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count saat önce');
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count gün önce');
    return '$_temp0';
  }

  @override
  String get phoneRequiredTitle => 'Telefonunuzu doğrulayın';

  @override
  String get phoneRequiredAction => 'Güvenlik ayarlarını aç';

  @override
  String get dateClear => 'Temizle';

  @override
  String get dateToday => 'Bugün';

  @override
  String get datePreviousMonth => 'Önceki ay';

  @override
  String get dateNextMonth => 'Sonraki ay';

  @override
  String get commonUsername => 'Kullanıcı adı';

  @override
  String get commonAgreedAmount => 'Anlaşılan tutar';

  @override
  String get commonPaymentVerified => 'Ödeme doğrulandı';

  @override
  String commonMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count üye');
    return '$_temp0';
  }

  @override
  String commonDueDate(String date) {
    return 'Son tarih: $date';
  }

  @override
  String get commonOpenPort => 'Portu aç';

  @override
  String get commonRequestToJoin => 'İstek gönder';

  @override
  String get commonRole => 'Rol';

  @override
  String get commonEGFrontendEngineer => 'örneğin Frontend geliştirici';

  @override
  String get commonMessage => 'Mesaj';

  @override
  String get commonWhyYouAreA => 'Neden uygunsunuz: deneyim, müsaitlik, bağlantılar';

  @override
  String get commonNoPhoneEMail => 'Telefon, e-posta veya Telegram yazmayın. Kabul edildikten sonra port sohbetinde konuşursunuz.';

  @override
  String commonPortPricePrice(String price) {
    return 'Port fiyatı: $price';
  }

  @override
  String get commonDeliveryTime => 'Teslim süresi';

  @override
  String get commonDaysEG14 => 'Gün olarak, örneğin 14';

  @override
  String get commonSendRequest => 'İstek gönder';

  @override
  String get commonAll => 'Tümü';

  @override
  String get commonOpenToWork => 'İşe açık';

  @override
  String get commonPort => 'Port';

  @override
  String get commonPriority => 'Öncelik';

  @override
  String get commonStatus => 'Durum';

  @override
  String get commonToDo => 'Yapılacak';

  @override
  String get commonInProgress => 'Devam ediyor';

  @override
  String get commonDone => 'Tamamlandı';

  @override
  String get commonAddToCandidates => 'Adaylara ekle';

  @override
  String get commonAccept => 'Kabul et';

  @override
  String get commonDecline => 'Reddet';

  @override
  String get commonCopy => 'Kopyala';

  @override
  String get commonManage => 'Yönet';

  @override
  String get commonYesterday => 'Dün';

  @override
  String get commonMembers => 'Üyeler';

  @override
  String get commonOwner => 'Sahip';

  @override
  String get commonMember => 'Üye';

  @override
  String get commonNoDescriptionYet => 'Henüz açıklama yok.';

  @override
  String get commonCompleted => 'Tamamlandı';

  @override
  String get commonAll2 => 'Tümü';

  @override
  String get commonNotSet => 'Belirtilmedi';

  @override
  String get commonUpload => 'Yükle';

  @override
  String get commonOverview => 'Genel bakış';

  @override
  String get commonAnalytics => 'Analiz';

  @override
  String get commonType => 'Tür';

  @override
  String get commonImage => 'Görsel';

  @override
  String get commonTitle => 'Başlık';

  @override
  String get commonDescription => 'Açıklama';

  @override
  String get commonDocument => 'Belge';

  @override
  String commonPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count kişi');
    return '$_temp0';
  }

  @override
  String get commonTrafficSources => 'Trafik kaynakları';

  @override
  String get commonNewPort => 'Yeni port';

  @override
  String get commonInReview => 'İncelemede';

  @override
  String commonDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count gün');
    return '$_temp0';
  }

  @override
  String get commonDueDate2 => 'Son tarih';

  @override
  String get commonNoDueDate => 'Son tarih yok';

  @override
  String get commonTeam => 'Ekip';

  @override
  String get commonProgress => 'İlerleme';

  @override
  String get commonYou => 'Siz';

  @override
  String get commonInviteMember => 'Üye davet et';

  @override
  String get commonStart => 'Başlat';

  @override
  String commonDeleteName(String name) {
    return '$name silinsin mi?';
  }

  @override
  String get commonCloseAndPayOut => 'Kapat ve öde';

  @override
  String get commonSignIn => 'Giriş';

  @override
  String get commonNewTask => 'Yeni görev';

  @override
  String get commonBacklog => 'Birikmiş işler';

  @override
  String get lightTheme => 'Açık tema';

  @override
  String get darkTheme => 'Koyu tema';

  @override
  String get fullScreen => 'Tam ekran';

  @override
  String get exitFullScreen => 'Tam ekrandan çık';

  @override
  String get portfolioBadgeVerified => 'Belgelerle doğrulandı';

  @override
  String get portfolioBadgePremium => 'Premium üye';

  @override
  String get homePlanPremium => 'Premium';

  @override
  String homePremiumUntil(String date) {
    return '$date tarihine kadar etkin';
  }

  @override
  String confirmSolve(String problem) {
    return 'Onaylamak için çözün: $problem';
  }

  @override
  String get confirmAnswer => 'Yanıt';

  @override
  String get trayOpen => 'Portfly’ı aç';

  @override
  String get trayQuit => 'Çıkış';

  @override
  String get desktopStillRunning => 'Portfly çalışmaya devam ediyor';

  @override
  String get desktopStillRunningHint => 'Yeni mesajlar burada görünecek. Tamamen kapatmak için saatin yanındaki simgeyi kullanın.';

  @override
  String updateAvailable(String version) {
    return 'Portfly $version yayınlandı';
  }

  @override
  String updateInstall(String version) {
    return '$version sürümünü yükle';
  }

  @override
  String updateDownloading(String percent) {
    return 'İndiriliyor $percent%';
  }

  @override
  String get updateInstalling => 'Yükleniyor…';

  @override
  String get updateDownloadingPlain => 'İndiriliyor…';

  @override
  String get updateFailed => 'Güncelleme yüklenemedi. Tekrar deneyin veya portfly.me/download adresinden indirin.';

  @override
  String get chatSearchHint => 'Port ve üye ara';

  @override
  String get chatNoConversations => 'Henüz sohbet yok.';

  @override
  String chatNoMatches(String query) {
    return '“$query” ile eşleşen sohbet yok.';
  }

  @override
  String get chatNoConversationsTitle => 'Henüz sohbet yok';

  @override
  String get chatNoConversationsHint => 'Her portun bir ekip sohbeti vardır. Ekiple konuşmaya başlamak için bir port oluşturun veya bir porta katılın.';

  @override
  String get chatPickTitle => 'Bir sohbet seçin';

  @override
  String get chatPickHint => 'Sohbetini açmak için soldan bir port seçin.';

  @override
  String get chatCompleted => 'Tamamlananlar';

  @override
  String get chatNoMessagesYet => 'Henüz mesaj yok';

  @override
  String get chatDeletedUser => 'Silinmiş kullanıcı';

  @override
  String get chatPhoto => 'Fotoğraf';

  @override
  String chatPhotoFrom(String name) {
    return '$name tarafından fotoğraf';
  }

  @override
  String get chatPhotoFromYou => 'Gönderdiğiniz fotoğraf';

  @override
  String get chatImageFailed => 'Görsel yüklenemedi.';

  @override
  String get chatEdited => 'düzenlendi';

  @override
  String get chatEditing => 'Mesaj düzenleniyor';

  @override
  String get chatReply => 'Yanıtla';

  @override
  String chatReplyingTo(String name) {
    return '$name adlı kişiye yanıt';
  }

  @override
  String get chatCancelReply => 'Yanıtı iptal et';

  @override
  String get chatWriteHint => 'Bir mesaj yazın…';

  @override
  String get chatSend => 'Gönder';

  @override
  String get chatAttachImage => 'Görsel ekle';

  @override
  String get chatRemoveImage => 'Görseli kaldır';

  @override
  String get chatImages => 'Görseller';

  @override
  String get chatLoadOlder => 'Eski mesajları yükle';

  @override
  String get chatNoMessages => 'Mesaj yok.';

  @override
  String get chatSayHello => 'Henüz mesaj yok. Merhaba deyin!';

  @override
  String get chatClosedNote => 'Bu port kapalı. Sohbet geçmişi salt okunurdur.';

  @override
  String get chatDeleteTitle => 'Bu mesaj silinsin mi?';

  @override
  String get chatDeleteMessage => 'Mesaj porttaki herkes için silinecek.';

  @override
  String get chatMessageDeleted => 'Mesaj silindi';

  @override
  String get chatTaskNoAccess => 'Bu görev size atanmadı. Yalnızca port sahibi, yöneticiler ve görev atanan kişiler açabilir.';

  @override
  String chatMemberYou(String name) {
    return '$name (siz)';
  }

  @override
  String chatPortDue(String date) {
    return 'Son tarih: $date';
  }

  @override
  String get chatOpenInPort => 'Portta aç';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count okunmamış mesaj');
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
  String get chatAttach => 'Ekle';

  @override
  String get chatAttachFile => 'Dosya ekle';

  @override
  String get chatPaste => 'Panodan yapıştır';

  @override
  String get chatCopied => 'Kopyalandı';

  @override
  String get chatCopyFailed => 'Kopyalanamadı';

  @override
  String get chatCopyText => 'Metni kopyala';

  @override
  String get chatCopyImage => 'Görseli kopyala';

  @override
  String chatCopyFile(String name) {
    return '$name kopyala';
  }

  @override
  String get notifUnread => 'Okunmamış';

  @override
  String get notifMarkAllRead => 'Tümünü okundu işaretle';

  @override
  String get notifShowOlder => 'Eskileri göster';

  @override
  String get notifCaughtUp => 'Hepsi okundu';

  @override
  String get notifCaughtUpHint => 'Okunmamış bildirim yok.';

  @override
  String get notifEmpty => 'Henüz bildirim yok';

  @override
  String get notifEmptyHint => 'Davetler, istekler, teklifler ve görev güncellemeleri burada görünecek.';

  @override
  String get portsSearchHint => 'Port ara';

  @override
  String get portsRoleOwner => 'Benim';

  @override
  String get portsRoleMember => 'Katıldığım';

  @override
  String get portsEmptyTitle => 'Burada port yok';

  @override
  String get portsEmptyHint => 'Başka bir filtre deneyin veya yeni bir port oluşturun.';

  @override
  String get portStatusTrack => 'Yolunda';

  @override
  String get portStatusRisk => 'Riskli';

  @override
  String get portVisibilityPublic => 'Herkese açık';

  @override
  String get portVisibilityLink => 'Bağlantıyla';

  @override
  String get portVisibilityPrivate => 'Özel';

  @override
  String get portVisibilityPublicHint => 'Keşfet\'te listelenir, herkes katılma isteği gönderebilir';

  @override
  String get portVisibilityLinkHint => 'Listelenmez, bağlantıya sahip herkes görüntüleyip istek gönderebilir';

  @override
  String get portVisibilityPrivateHint => 'Yalnızca ekibiniz';

  @override
  String get portRoleAdmin => 'Yönetici';

  @override
  String portOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count açık görev');
    return '$_temp0';
  }

  @override
  String get portNoOpenTasks => 'Açık görev yok';

  @override
  String get portCreateAction => 'Port oluştur';

  @override
  String get portName => 'Ad';

  @override
  String get portNameHint => 'örneğin Mobil uygulama yeniden tasarımı';

  @override
  String portPriceLabel(String currency) {
    return 'Fiyat, $currency';
  }

  @override
  String get portPriceHint => 'örneğin 1500';

  @override
  String get portOptional => 'İsteğe bağlı';

  @override
  String get portDescriptionHint => 'Amaç, kapsam, bağlantılar…';

  @override
  String get portVisibility => 'Görünürlük';

  @override
  String get portChat => 'Port sohbeti';

  @override
  String get portTabTimers => 'Zamanlayıcılar';

  @override
  String get portTabHiring => 'İşe alım';

  @override
  String get portTabDocuments => 'Belgeler';

  @override
  String portOwnerLine(String name) {
    return 'Sahip: $name';
  }

  @override
  String get portClosedNote => 'Bu port kapalı. Geçmişi salt okunur olarak kalır.';

  @override
  String get portAbout => 'Bu port hakkında';

  @override
  String get portPrice => 'Fiyat';

  @override
  String get portNoFixedPrice => 'Sabit fiyat yok';

  @override
  String get portHiringOpen => 'Açık';

  @override
  String get portHiringPaused => 'Duraklatıldı';

  @override
  String get portHiringPausedButton => 'İşe alım duraklatıldı';

  @override
  String get portOpenRoles => 'Açık roller';

  @override
  String get portAnyRole => 'Herhangi bir rol. Port sahibine nasıl yardımcı olabileceğinizi anlatın.';

  @override
  String get portMyStatusRequest => 'İstek gönderildi, port sahibi bekleniyor';

  @override
  String get portMyStatusCandidate => 'Adaysınız';

  @override
  String get portMyStatusRejected => 'İsteğiniz reddedildi';

  @override
  String get portMyStatusInvited => 'Bu porta davet edildiniz';

  @override
  String get portInvitationAccepted => 'Porta katıldınız';

  @override
  String get portViewOffer => 'Teklifi görüntüle';

  @override
  String get portRequestSent => 'İstek gönderildi';

  @override
  String get portJoinTitle => 'Katılma isteği';

  @override
  String portJoinHint(String name) {
    return '$name portunun sahibi isteğinizi inceler.';
  }

  @override
  String portJoinPrice(String currency) {
    return 'Fiyatınız, $currency';
  }

  @override
  String get portStatProgressHint => 'Görev seviyesine göre ağırlıklı';

  @override
  String get portStatOpen => 'Açık görevler';

  @override
  String portStatOpenHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Birikmiş işlerde $count', zero: 'Birikmiş işlerde yok');
    return '$_temp0';
  }

  @override
  String get portStatReview => 'İnceleme bekliyor';

  @override
  String get portStatNothingWaiting => 'Bekleyen bir şey yok';

  @override
  String get portPaid => 'Ödenen';

  @override
  String portPaidOf(String paid, String total) {
    return '$total içinden $paid';
  }

  @override
  String get portUpdated => 'Güncellendi';

  @override
  String get portView => 'Görüntüle';

  @override
  String get portOpenTasksAction => 'Görevleri aç';

  @override
  String get portOnlyOwnerManages => 'yalnızca port sahibi üye ekleyip çıkarabilir';

  @override
  String get portInviteHint => 'Bildirim alır ve kabul ettikten sonra katılır.';

  @override
  String get portInviteSend => 'Davet gönder';

  @override
  String portInviteSent(String name) {
    return 'Davet gönderildi: $name';
  }

  @override
  String get portUsernameHint => 'örneğin omar_haddad';

  @override
  String get portMemberTitle => 'Unvan';

  @override
  String portAgreed(String amount) {
    return 'anlaşılan $amount';
  }

  @override
  String get portLockedUntilClose => 'port kapanana kadar kilitli';

  @override
  String portAdminOn(String name) {
    return '$name artık yönetici';
  }

  @override
  String portAdminOff(String name) {
    return '$name artık yönetici değil';
  }

  @override
  String get portRemove => 'Çıkar';

  @override
  String portRemoveTitle(String name) {
    return '$name çıkarılsın mı?';
  }

  @override
  String get portRemoveMessage => 'Bu porta erişimini kaybedecek.';

  @override
  String portRemoved(String name) {
    return '$name çıkarıldı';
  }

  @override
  String get portPendingInvites => 'Bekleyen davetler';

  @override
  String portInvitedAgo(String time) {
    return '$time davet edildi';
  }

  @override
  String get portWaiting => 'Bekliyor';

  @override
  String get portKeep => 'Kalsın';

  @override
  String get portInviteCancel => 'Daveti iptal et';

  @override
  String portInviteCancelTitle(String name) {
    return '$name için davet iptal edilsin mi?';
  }

  @override
  String get portInviteCancelMessage => 'Davet geçersiz olacak. Daha sonra yeniden davet edebilirsiniz.';

  @override
  String get portInviteCancelled => 'Davet iptal edildi';

  @override
  String get portStageRequested => 'İstekler';

  @override
  String get portStageCandidates => 'Adaylar';

  @override
  String get portStageAccepted => 'Kabul edilenler';

  @override
  String get portStageRejected => 'Reddedilenler';

  @override
  String get portStageRequestedEmpty => 'Yeni istek yok.';

  @override
  String get portStageCandidatesEmpty => 'Henüz aday yok. İstekler bölümünden kişi ekleyin.';

  @override
  String get portStageAcceptedEmpty => 'Henüz kimse kabul edilmedi.';

  @override
  String get portStageRejectedEmpty => 'Reddedilen istek yok.';

  @override
  String get portHiringStateClosed => 'Bu port kapalı, işe alım sona erdi';

  @override
  String get portHiringStateOpen => 'İşe alım açık, kişiler katılma isteği gönderebilir';

  @override
  String get portHiringStatePaused => 'İşe alım duraklatıldı, yeni istek alınmıyor';

  @override
  String get portPause => 'Duraklat';

  @override
  String get portPauseTitle => 'İşe alım duraklatılsın mı?';

  @override
  String get portPauseMessage => 'Kişiler yeni istek gönderemeyecek. Mevcut istekler burada kalır.';

  @override
  String get portPauseConfirm => 'İşe alımı duraklat';

  @override
  String get portHiringStartedToast => 'İşe alım başladı';

  @override
  String get portHiringPausedToast => 'İşe alım duraklatıldı';

  @override
  String get portApplicant => 'Başvuran';

  @override
  String portRequestedOn(String date) {
    return 'İstek tarihi: $date';
  }

  @override
  String portAsked(String amount) {
    return 'İstenen: $amount';
  }

  @override
  String portOfferBadge(String amount) {
    return 'Teklif $amount, bekliyor';
  }

  @override
  String get portReject => 'Reddet';

  @override
  String portRejectTitle(String name) {
    return '$name reddedilsin mi?';
  }

  @override
  String get portRejectMessage => 'İstek Reddedilenler bölümüne taşınacak.';

  @override
  String portRejected(String name) {
    return '$name reddedildi';
  }

  @override
  String get portReconsiderConfirm => 'Yeniden değerlendir';

  @override
  String portReconsiderTitle(String name) {
    return '$name yeniden değerlendirilsin mi?';
  }

  @override
  String get portReconsiderMessage => 'İstek, İstekler bölümüne dönecek.';

  @override
  String portMovedToRequested(String name) {
    return '$name, İstekler bölümüne taşındı';
  }

  @override
  String portCandidateTitle(String name) {
    return '$name adaylara eklensin mi?';
  }

  @override
  String portCandidateMessage(String role) {
    return '$role rolü için başvurdu.';
  }

  @override
  String portCandidateMessageOffer(String role) {
    return '$role rolü için başvurdu. Ardından teklif gönderebilirsiniz.';
  }

  @override
  String portAddedCandidate(String name) {
    return '$name adaylara eklendi';
  }

  @override
  String portAcceptTitle(String name) {
    return '$name kabul edilsin mi?';
  }

  @override
  String portAcceptMessage(String name, String port, String role) {
    return '$name, $port portuna $role olarak katılacak.';
  }

  @override
  String portJoinedPort(String name, String port) {
    return '$name, $port portuna katıldı';
  }

  @override
  String get portJoinedBadge => 'Porta katıldı';

  @override
  String get portOffer => 'Teklif';

  @override
  String portOfferTitleOwner(String name) {
    return '$name için teklif';
  }

  @override
  String portOfferTitleCandidate(String name) {
    return '$name tarafından teklif';
  }

  @override
  String portOfferForRole(String applicant, String port) {
    return '$port portu için $applicant';
  }

  @override
  String portOfferFrom(String name) {
    return 'Gönderen: $name';
  }

  @override
  String get portOfferMake => 'Teklif yap';

  @override
  String get portOfferChange => 'Teklifi değiştir';

  @override
  String get portOfferSend => 'Teklif gönder';

  @override
  String get portOfferSent => 'Teklif gönderildi';

  @override
  String get portOfferAsked => 'İstenen';

  @override
  String get portOfferYourBid => 'Fiyatınız';

  @override
  String get portOfferAgreed => 'Anlaşılan';

  @override
  String get portOfferPendingTitle => 'Bekleyen teklif';

  @override
  String get portOfferWaiting => 'Yanıt bekleniyor';

  @override
  String portOfferWaitingFor(String name) {
    return '$name yanıtı bekleniyor.';
  }

  @override
  String get portOfferClosedHint => 'Bu port kapalı, bu yüzden teklif yalnızca reddedilebilir.';

  @override
  String portOfferAcceptHint(String port) {
    return '$port portuna katılmak için kabul edin. Tutar port kapatıldığında ödenir.';
  }

  @override
  String get portOfferAccept => 'Teklifi kabul et';

  @override
  String portOfferJoined(String port) {
    return '$port portuna katıldınız';
  }

  @override
  String get portOfferDeclinedToast => 'Teklif reddedildi';

  @override
  String get portOfferWithdraw => 'Geri çek';

  @override
  String get portOfferWithdrawnToast => 'Teklif geri çekildi';

  @override
  String get portOfferNone => 'Henüz teklif yok. Port sahibi adayları inceliyor.';

  @override
  String get portOfferPayFirst => 'Önce port fiyatını ödeyin. Teklifler ödeme doğrulandıktan sonra gönderilebilir.';

  @override
  String portOfferAmount(String currency) {
    return 'Tutar, $currency';
  }

  @override
  String portOfferAvailable(String amount) {
    return 'Port fiyatından en fazla $amount kaldı.';
  }

  @override
  String get portOfferNote => 'Not';

  @override
  String get portOfferNoteHint => 'Kapsam, süre, aşamalar…';

  @override
  String get portOfferHistory => 'Geçmiş';

  @override
  String get portOfferAccepted => 'Kabul edildi';

  @override
  String get portOfferDeclined => 'Reddedildi';

  @override
  String get portOfferWithdrawn => 'Geri çekildi';

  @override
  String get portOfferPending => 'Bekliyor';

  @override
  String portOfferAnswered(String created, String responded) {
    return '$created, yanıt: $responded';
  }

  @override
  String get portDocSearch => 'Ad veya anahtara göre ara';

  @override
  String portUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count yükleniyor…');
    return '$_temp0';
  }

  @override
  String portUploaded(String file, String key) {
    return '$file, $key olarak yüklendi';
  }

  @override
  String portDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count dosya');
    return '$_temp0';
  }

  @override
  String get portDocEmptyTitle => 'Henüz belge yok';

  @override
  String get portDocEmptyHint => 'Şartname, tablo, PDF veya görselleri bir kez yükleyin, ardından anahtarlarıyla sohbette tartışın.';

  @override
  String get portDocEmptyClosed => 'Bu port kapalı ve belgesi yok.';

  @override
  String portDocNoMatch(String query) {
    return '“$query” ile eşleşen belge yok.';
  }

  @override
  String get portDocKindSheet => 'Tablo';

  @override
  String get portDocKindPdf => 'PDF';

  @override
  String portCopyKey(String key) {
    return 'Kopyala: $key';
  }

  @override
  String portKeyCopied(String key) {
    return '$key kopyalandı, sohbete yapıştırın';
  }

  @override
  String portDownload(String name) {
    return 'İndir: $name';
  }

  @override
  String get portDocOpenFailed => 'Bu dosya açılamadı.';

  @override
  String get portDocDeleteMessage => 'Bu belgeden bahseden sohbet mesajlarında belge kaldırılmış olarak görünecek.';

  @override
  String portDocDeleted(String name) {
    return '$name silindi';
  }

  @override
  String get portSettingsGeneral => 'Genel';

  @override
  String get portSettingsJobPost => 'İş ilanı';

  @override
  String get portSettingsSaved => 'Ayarlar kaydedildi';

  @override
  String get portPriceVerifiedHint => 'Sabit fiyat. Ödendiğinde ilanda “Ödeme doğrulandı” ibaresi görünür.';

  @override
  String get portRolesHint => 'Virgülle ayırın. Kişiler katılma isteği gönderirken birini seçer.';

  @override
  String get portRolesPlaceholder => 'Frontend geliştirici, Tasarımcı';

  @override
  String get portPayment => 'Ödeme';

  @override
  String portPay(String amount) {
    return '$amount öde';
  }

  @override
  String get portPayStarting => 'Başlatılıyor…';

  @override
  String portPayHintVerified(String amount) {
    return '$amount ödendi. İlanda “Ödeme doğrulandı” ibaresi görünüyor.';
  }

  @override
  String get portPayHintNothing => 'Bu port için ödeme yapılmadı.';

  @override
  String get portPayHintNoPrice => 'Önce bir fiyat belirleyin, ardından “Ödeme doğrulandı” ibaresi için ödeyin.';

  @override
  String get portPayHintSave => 'Ödemeden önce yeni fiyatı kaydedin.';

  @override
  String portPayHintPay(String amount) {
    return 'İlanda “Ödeme doğrulandı” ibaresi için $amount ödeyin.';
  }

  @override
  String portPaymentWaiting(String amount, String time) {
    return '$amount ödemesi $time başlatıldı, ödeme sisteminden onay bekleniyor.';
  }

  @override
  String portPaymentPaidOn(String created, String paid) {
    return '$created, ödendi: $paid';
  }

  @override
  String get portPaymentPending => 'Bekliyor';

  @override
  String get portPaymentPaid => 'Ödendi';

  @override
  String get portPaymentCancelled => 'İptal edildi';

  @override
  String get portPaymentRefunded => 'İade edildi';

  @override
  String get portCloseHint =>
      'Portu Tamamlandı olarak işaretler, her üyeye anlaşılan tutarı öder ve fiyatın harcanmayan kısmını size iade eder. Bu işlem geri alınamaz.';

  @override
  String get portCloseReview => 'İncele ve kapat';

  @override
  String get portClosedPaid => 'Ekibe ödeme yapıldı. Para Kazançlar bakiyelerinde.';

  @override
  String get portTransferRefund => 'Harcanmayan kısım';

  @override
  String portFeeLine(String amount, String fee) {
    return '$amount, hizmet bedeli $fee';
  }

  @override
  String portFee(String amount) {
    return 'hizmet bedeli $amount';
  }

  @override
  String portCloseModalTitle(String name) {
    return '$name kapatılsın mı?';
  }

  @override
  String get portCloseModalHint => 'Aşağıdaki herkese port fiyatından ödeme yapılır. Bu işlem geri alınamaz.';

  @override
  String get portCloseRefund => 'Fiyatın harcanmayan kısmı';

  @override
  String get portCloseNothing => 'Bu port için ödeme yapılmadı, yalnızca Tamamlandı olarak işaretlenir.';

  @override
  String portClosePaid(String amount) {
    return 'Ödenen: $amount';
  }

  @override
  String portClosePaidFee(String paid, String percent, String total) {
    return 'Ödenen: $paid, Portfly hizmet bedeli %$percent = $total';
  }

  @override
  String get portClosedToast => 'Port kapatıldı, ekibe ödeme yapıldı';

  @override
  String get portDangerZone => 'Tehlikeli bölge';

  @override
  String get portDeleteHint => 'Tüm görevleri, belgeleri, sohbeti, üyeleri ve işe alım verilerini siler. Ödenmiş parası olan bir port önce kapatılmalıdır.';

  @override
  String get portDeleteMessage => 'Tüm görevler, belgeler, sohbet, üyeler ve işe alım verileri silinecek. Bu işlem geri alınamaz.';

  @override
  String get portDeleteConfirm => 'Portu sil';

  @override
  String get portUnsaved => 'Kaydedilmemiş değişiklikler var';

  @override
  String get portDiscard => 'Vazgeç';

  @override
  String get portAnalyticsCompleted => 'Tamamlanan';

  @override
  String portAnalyticsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Toplam $count görev');
    return '$_temp0';
  }

  @override
  String get portAnalyticsBugs => 'Açık hatalar';

  @override
  String get portAnalyticsNoBugs => 'Açık hata yok';

  @override
  String get portAnalyticsFixBugs => 'Sonraki sürümden önce düzeltin';

  @override
  String get portNoPriceSet => 'Fiyat belirlenmedi';

  @override
  String get portAnalyticsByStatus => 'Duruma göre görevler';

  @override
  String get portAnalyticsByStatusHint => 'Pano ve birikmiş işler birlikte';

  @override
  String get portAnalyticsWorkload => 'İş yükü';

  @override
  String get portAnalyticsWorkloadHint => 'Üye başına açık görevler, seviyeye göre ağırlıklı';

  @override
  String portAnalyticsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count açık');
    return '$_temp0';
  }

  @override
  String get portAnalyticsByType => 'Türe göre görevler';

  @override
  String get portAnalyticsByTypeHint => 'Hikâyeler, görevler ve hatalar';

  @override
  String get portAnalyticsFunnel => 'İşe alım hunisi';

  @override
  String get portAnalyticsFunnelHint => 'Aşamaya göre başvuranlar';

  @override
  String get portStatusReviewTask => 'İncelemede';

  @override
  String get portTypeStories => 'Hikâyeler';

  @override
  String get portTypeBugs => 'Hatalar';

  @override
  String get portCreateDiscardTitle => 'Bu port silinsin mi?';

  @override
  String get portCreateDiscardHint => 'Girdikleriniz kaydedilmeyecek.';

  @override
  String get portCreateDiscard => 'Sil';

  @override
  String get portStepBasicsTitle => 'Port ne hakkında?';

  @override
  String get portStepBasicsHint => 'Açık bir ad verin ve hedefi anlatın.';

  @override
  String get portStepTermsTitle => 'Fiyat ve teslim tarihi';

  @override
  String get portStepTermsHint => 'İkisini de sonra değiştirebilirsiniz.';

  @override
  String get portStepTeamTitle => 'Kimler görebilir?';

  @override
  String get portStepTeamHint => 'Görünürlüğü ve gereken rolleri seçin.';

  @override
  String portStepOf(String step, String total) {
    return 'Adım $step/$total';
  }

  @override
  String get portNext => 'İleri';

  @override
  String get portPreview => 'Önizleme';

  @override
  String portInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count gün içinde');
    return '$_temp0';
  }

  @override
  String get portRolesLabel => 'Gereken roller';

  @override
  String get portRoleAdd => 'Rol ekle';

  @override
  String get portRoleRemove => 'Rolü kaldır';

  @override
  String portInvitedTo(String port) {
    return '$port portuna davet edildiniz';
  }

  @override
  String get portsAssignedToMe => 'Bana atanan';

  @override
  String get portsDueSoon => 'Son tarihi yaklaşıyor';

  @override
  String get portsNoMyTasks => 'Size atanmış açık görev yok.';

  @override
  String get portsSelectHint => 'Özetini görmek ve açmak için bir port seçin.';

  @override
  String get portYourRole => 'Rolünüz';

  @override
  String get portProfessions => 'Meslekler';

  @override
  String get portSkills => 'Beceriler';

  @override
  String get portProfessionsSearch => 'Meslek ara…';

  @override
  String get portSkillsSearch => 'Beceri ara…';

  @override
  String get portTagsAddMore => 'Daha fazla ekle…';

  @override
  String portProfessionsLimit(String max) {
    return 'En fazla $max meslek';
  }

  @override
  String portSkillsLimit(String max) {
    return 'En fazla $max beceri';
  }

  @override
  String portProfessionsEmpty(String query) {
    return '“$query” ile eşleşen meslek yok';
  }

  @override
  String portSkillsEmpty(String query) {
    return '“$query” ile eşleşen beceri yok';
  }

  @override
  String portTagRemove(String name) {
    return 'Kaldır: $name';
  }

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get settingsProfileHint => 'Fotoğraf, ad, biyografi ve çalışma tercihleri.';

  @override
  String get settingsSecurity => 'Güvenlik';

  @override
  String get settingsSecurityHint => 'Şifre, iki adımlı giriş, telefon ve cihazlar.';

  @override
  String get settingsBilling => 'Plan ve sınırlar';

  @override
  String get settingsBillingHint => 'Planınız, kullanımınız ve Premium\'un sundukları.';

  @override
  String get settingsPlanFree => 'Ücretsiz';

  @override
  String get settingsPlanTitle => 'Planınız';

  @override
  String get settingsCurrentPlan => 'Mevcut plan';

  @override
  String get settingsPlanFreeHint => 'Premium size günde daha fazla istek ve port, daha büyük ekip ve aramada üst sıra sağlar.';

  @override
  String get settingsPaymentSoon => 'Online ödeme yakında.';

  @override
  String get settingsCompare => 'Ücretsiz ve Premium';

  @override
  String get settingsCompareHint =>
      'Günlük sınırlar son 24 saati sayar. Premium bittiğinde hiçbir şey silinmez — yalnızca ücretsiz sınırların üzerine ekleyemezsiniz.';

  @override
  String get settingsUnlimited => 'Sınırsız';

  @override
  String get settingsLimitActivePorts => 'Aktif portlar';

  @override
  String get settingsStorageByPort => 'Porta göre depolama';

  @override
  String get settingsStorageHint => 'Portlarınızın ne kadar yer kapladığı, port port.';

  @override
  String settingsStorageOf(String size) {
    return '/ $size';
  }

  @override
  String get settingsStorageChatImagesTitle => 'Sohbet görselleri';

  @override
  String settingsStorageUpsell(String size) {
    return 'Premium ile $size.';
  }

  @override
  String get settingsStorageEmpty => 'Henüz dosya yok';

  @override
  String get settingsStorageEmptyHint => 'Portlarınızdaki belgeler ve sohbet görselleri, kim yüklemiş olursa olsun burada görünür.';

  @override
  String get settingsSeePremium => 'Premium\'u görüntüle';

  @override
  String get settingsStorageByPortHint =>
      'Tüm portlarınızdaki dosyalar, kim yüklemiş olursa olsun, depolama alanınıza sayılır. Tamamlanan portlar da sayılır — artık gerekmeyen dosyaları silin.';

  @override
  String settingsStorageChatImages(String size) {
    return 'sohbet görselleri $size';
  }

  @override
  String get settingsLimitDailyPorts => 'Günlük yeni port';

  @override
  String get settingsLimitMembers => 'Port başına üye';

  @override
  String get settingsLimitStorage => 'Depolama';

  @override
  String get settingsLimitInvites => 'Günlük davet';

  @override
  String get settingsLimitRequests => 'Günlük istek';

  @override
  String get settingsLimitOpenRequests => 'Aynı anda bekleyen istek';

  @override
  String get settingsLimitProjects => 'Portfolyo çalışması';

  @override
  String get settingsLimitPhotos => 'Çalışma başına fotoğraf';

  @override
  String get settingsLimitFeatured => 'Öne çıkan çalışma';

  @override
  String get settingsLimitSkills => 'Beceri';

  @override
  String get settingsLimitAnalyticsDays => 'Profil analizi geçmişi';

  @override
  String get settingsPerkTop => 'Başvuran listelerinde üstte';

  @override
  String get settingsPerkSearch => 'Uzman aramasında daha üstte';

  @override
  String get settingsUsagePorts => 'Yeni portlar, 24 sa';

  @override
  String get settingsUsageRequests => 'İstekler, 24 sa';

  @override
  String get settingsUsageOpenRequests => 'Bekleyen istekler';

  @override
  String get settingsUsageInvites => 'Davetler, 24 sa';

  @override
  String get settingsUploadPhoto => 'Fotoğraf yükle';

  @override
  String get settingsRemovePhoto => 'Kaldır';

  @override
  String get settingsRemovePhotoTitle => 'Profil fotoğrafı kaldırılsın mı?';

  @override
  String get settingsRemovePhotoMessage => 'Yerine baş harfleriniz görünecek.';

  @override
  String get settingsPhotoHint => 'Kare kırpma, en az 400×400 px. JPEG, PNG veya WebP.';

  @override
  String get settingsPhotoUpdated => 'Fotoğraf güncellendi';

  @override
  String get settingsPhotoRemoved => 'Fotoğraf kaldırıldı';

  @override
  String get settingsVerifiedName => 'Belgelerinizle doğrulandı — adınızı değiştirmek için destek ekibiyle iletişime geçin.';

  @override
  String get settingsBio => 'Biyografi';

  @override
  String get settingsBioHint => 'Beceriler, deneyim ve eğitim portfolyonuzda yer alır.';

  @override
  String get settingsBirthday => 'Doğum günü';

  @override
  String get settingsTimezone => 'Saat dilimi';

  @override
  String get settingsNothingFound => 'Bir şey bulunamadı';

  @override
  String get settingsOpenToWorkHint => 'Herkese açık profilinizde görünür — müşteriler ve port sahipleri yeni iş aldığınızı görür.';

  @override
  String get settingsPasswordHintNever => 'Başka yerde kullanmadığınız güçlü bir şifre kullanın.';

  @override
  String settingsPasswordChangedAgo(String ago) {
    return 'Son değişiklik: $ago.';
  }

  @override
  String get settingsCurrentPassword => 'Mevcut şifre';

  @override
  String get settingsOtherDevicesSignedOut => 'Diğer cihazlarda çıkış yapılacak.';

  @override
  String get settingsPasswordChanged => 'Şifre değiştirildi. Diğer cihazlarda çıkış yapıldı.';

  @override
  String get settingsEnabled => 'Etkin';

  @override
  String get settingsConnected => 'Bağlı';

  @override
  String get settingsSetUp => 'Kur';

  @override
  String get settingsDisable => 'Devre dışı bırak';

  @override
  String get settingsChange => 'Değiştir';

  @override
  String get settingsConnect => 'Bağla';

  @override
  String get settingsDisconnect => 'Bağlantıyı kes';

  @override
  String get settingsConfirm => 'Onayla';

  @override
  String get settingsTotpOnHint => 'Açık — girişte uygulamanızdan kod istenir.';

  @override
  String get settingsTotpOffHint => 'Google Authenticator, 1Password, Aegis… kodları';

  @override
  String get settingsTotpSetupTitle => 'Kimlik doğrulama uygulamasını kur';

  @override
  String get settingsTotpDisableTitle => 'Kimlik doğrulama uygulaması devre dışı bırakılsın mı?';

  @override
  String get settingsTotpScan => 'QR kodu kimlik doğrulama uygulamanızla tarayın, ardından gösterdiği 6 haneli kodu girin.';

  @override
  String get settingsOpenAuthenticator => 'Kimlik doğrulama uygulamasını aç';

  @override
  String get settingsManualKey => 'Tarayamıyor musunuz? Bu anahtarı elle girin';

  @override
  String get settingsKeyCopied => 'Anahtar kopyalandı';

  @override
  String get settingsAppCode => 'Uygulamadaki kod';

  @override
  String get settingsConfirmPassword => 'Şifrenizi onaylayın';

  @override
  String get settingsTurnOn => 'Aç';

  @override
  String get settingsTotpOff => 'Kimlik doğrulama uygulaması kapalı.';

  @override
  String get settingsRecoveryTitle => 'Kurtarma kodlarınızı kaydedin';

  @override
  String get settingsRecoveryHint =>
      'Her kod bir kez çalışır. Güvenli bir yerde saklayın: parolanızı unutursanız bir kod onu sıfırlar ve kimlik doğrulayıcıyı kapatır.';

  @override
  String get settingsCodesCopied => 'Kodlar kopyalandı';

  @override
  String get settingsSavedThem => 'Kaydettim';

  @override
  String get settingsPhoneTelegram => 'Telefon ve Telegram';

  @override
  String settingsPhoneOnHint(String phone) {
    return '$phone — bununla giriş yapın; kodlar ve şifre sıfırlama Telegram\'a gelir.';
  }

  @override
  String get settingsPhoneOffHint => 'Telefonunuzla giriş yapmak ve şifrenizi sıfırlamak için Telegram botumuz üzerinden bağlayın.';

  @override
  String get settingsLinkPhoneTitle => 'Telefon numarasını bağla';

  @override
  String get settingsPhoneNumber => 'Telefon numarası';

  @override
  String settingsPhoneCodeWaiting(String phone) {
    return '$phone Telegram botumuzda onaylandıysa kod o Telegram hesabında bekliyor.';
  }

  @override
  String get settingsBotStep => 'Kod gelmedi mi? Numaranızı botta onaylayın: botu açın ve “Numaramı gönder” düğmesine dokunun, ardından kodu tekrar gönderin.';

  @override
  String get settingsOpenBot => 'Telegram botunu aç';

  @override
  String get settingsChangeNumber => 'Numarayı değiştir';

  @override
  String settingsResendIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(seconds, locale: localeName, other: '$seconds saniye sonra tekrar gönder');
    return '$_temp0';
  }

  @override
  String get settingsPhoneLinked => 'Telefon ve Telegram bağlandı.';

  @override
  String get settingsPhoneUnlinked => 'Telefon ve Telegram bağlantısı kesildi.';

  @override
  String get settingsUnlinkPhoneTitle => 'Telefon ve Telegram bağlantısı kesilsin mi?';

  @override
  String get settingsUnlinkPhoneHint => 'Bu numarayla giriş yapamazsınız; giriş kodları ve şifre sıfırlama artık Telegram\'a gelmez.';

  @override
  String get settingsProofConfirmWith => 'Siz olduğunuzu şununla onaylayın';

  @override
  String get settingsProofTelegramOption => 'Mevcut Telegram';

  @override
  String get settingsProofTelegramLabel => 'Mevcut Telegram hesabınızdaki kod';

  @override
  String get settingsProofTelegramHint => 'Bu hesaba bağlı Telegram\'a gönderdik.';

  @override
  String get settingsProofTotpHint => 'Kimlik doğrulama uygulamanızı açın ve 6 haneli kodu girin.';

  @override
  String get settingsProofSessionOption => 'Telegram\'ımı kaybettim';

  @override
  String get settingsProofSessionHint => 'Kod gerekmez. Yalnızca bir süredir giriş yapılmış cihazda çalışır.';

  @override
  String get settingsSessions => 'Etkin oturumlar';

  @override
  String settingsSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cihazda giriş yapıldı');
    return '$_temp0';
  }

  @override
  String settingsSessionTooNew(String date) {
    return 'Güvenliğiniz için bu cihaz $date tarihinden itibaren diğer cihazlarda çıkış yapabilir. Bu cihazdan her zaman çıkış yapabilirsiniz.';
  }

  @override
  String get settingsThisDevice => 'Bu cihaz';

  @override
  String get settingsThisDeviceName => 'bu cihaz';

  @override
  String get settingsUnknownDevice => 'Bilinmeyen cihaz';

  @override
  String get settingsUnknownLocation => 'Bilinmeyen konum';

  @override
  String get settingsActiveNow => 'Şu anda etkin';

  @override
  String get settingsSignOut => 'Çıkış yap';

  @override
  String settingsSignOutDeviceTitle(String device) {
    return 'Çıkış yapılsın mı: $device?';
  }

  @override
  String get settingsSignOutDeviceMessage => 'O cihazda yeniden giriş yapılması gerekecek.';

  @override
  String get settingsDeviceSignedOut => 'Cihazda çıkış yapıldı.';

  @override
  String get settingsSignOutOthers => 'Diğerlerinde çıkış yap';

  @override
  String get settingsSignOutOthersTitle => 'Diğer cihazlarda çıkış yapılsın mı?';

  @override
  String settingsSignOutOthersMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diğer cihazda yeniden giriş yapılması gerekecek. Burada giriş yapmış olarak kalırsınız.',
    );
    return '$_temp0';
  }

  @override
  String get settingsOthersSignedOut => 'Diğer cihazlarda çıkış yapıldı.';

  @override
  String get settingsSignOutEverywhere => 'Her yerde çıkış yap';

  @override
  String get settingsSignOutEverywhereTitle => 'Her yerde çıkış yapılsın mı?';

  @override
  String get settingsSignOutEverywhereMessage => 'Bu cihaz dahil tüm cihazlarda çıkış yapılacak. Yeniden giriş yapmanız gerekecek.';

  @override
  String get settingsActivity => 'Son giriş etkinliği';

  @override
  String get settingsNoActivity => 'Henüz etkinlik yok';

  @override
  String get settingsEventReset => 'Şifre sıfırlama';

  @override
  String get settingsResultSuccess => 'Başarılı';

  @override
  String get settingsResultFailed => 'Başarısız';

  @override
  String get settingsResultIncomplete => 'Tamamlanmadı';

  @override
  String get settingsUsernameChange => 'Kullanıcı adını değiştir';

  @override
  String get settingsUsernameNew => 'Yeni kullanıcı adı';

  @override
  String get settingsUsernameRule => 'Ayda bir kez değiştirebilirsiniz.';

  @override
  String get settingsUsernameWarning => 'Ayda bir kez değiştirebilirsiniz. Eski kullanıcı adınızı içeren bağlantılar çalışmaz.';

  @override
  String settingsUsernameNext(String date) {
    return '$date tarihinde tekrar değiştirebilirsiniz.';
  }

  @override
  String get settingsUsernameVerified => 'Doğrulanmış hesaplar kullanıcı adını değiştiremez.';

  @override
  String get settingsUsernameChanged => 'Kullanıcı adı değiştirildi.';

  @override
  String settingsUsernameConfirmTitle(String username) {
    return 'Kullanıcı adı @$username olarak değiştirilsin mi?';
  }

  @override
  String get settingsUsernameConfirmHint => '30 gün boyunca tekrar değiştiremezsiniz.';

  @override
  String get settingsDesktop => 'Bu bilgisayarda';

  @override
  String get settingsDesktopAlerts => 'Bildirimleri ekranda göster';

  @override
  String get settingsDesktopAlertsHint => 'Yeni mesajlar, görevler ve istekler. Açık olan sohbet sessiz kalır.';

  @override
  String get settingsDesktopTray => 'Kapatınca çalışmaya devam et';

  @override
  String get settingsDesktopTrayHint => 'Pencere kapanır, saatin yanındaki simge kalır.';

  @override
  String get settingsDesktopAutostart => 'Bilgisayar açılınca başlat';

  @override
  String settingsDesktopVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get settingsDesktopTimer => 'Diğer pencerelerin üstünde zamanlayıcı';

  @override
  String get settingsDesktopTimerHint => 'Zamanlayıcınız çalışırken ekranda küçük bir saat kalır. İstediğiniz yere taşıyın, görevleri oradan değiştirin.';

  @override
  String get taskScreenTitle => 'Görevlerim';

  @override
  String get taskScopeMine => 'Benim';

  @override
  String get taskEditTitle => 'Görevi düzenle';

  @override
  String get taskCreate => 'Görev oluştur';

  @override
  String get taskDone => 'Tamam';

  @override
  String taskProgressHint(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(total, locale: localeName, other: '$total görevden');
    return '$_temp0 $done tanesi tamamlandı';
  }

  @override
  String taskPriorityOf(String name) {
    return 'Öncelik: $name';
  }

  @override
  String taskLevelOf(String name) {
    return 'Seviye: $name';
  }

  @override
  String get taskTabActive => 'Etkin';

  @override
  String get taskTabDoing => 'Devam eden';

  @override
  String get taskTabDone => 'Tamamlanan';

  @override
  String get taskAllPorts => 'Tüm portlar';

  @override
  String taskFilterOverdue(String count) {
    return 'Gecikmiş · $count';
  }

  @override
  String get taskFilterHigh => 'Yüksek öncelik';

  @override
  String get taskClearFilters => 'Filtreleri sıfırla';

  @override
  String get taskQuickAddHint => 'Görev ekleyin… Enter\'a basın';

  @override
  String taskAdded(String key) {
    return '$key eklendi';
  }

  @override
  String taskDragToReorder(String key) {
    return '$key taşı: sürükleyin';
  }

  @override
  String get taskEmptyTitle => 'Burada bir şey yok';

  @override
  String get taskEmptyFiltered => 'Bu filtrelerle eşleşen görev yok.';

  @override
  String get taskEmptyCalm => 'Bu görünümde görev yok. Sakinliğin tadını çıkarın.';

  @override
  String get taskEmptyTeam => 'Sahibi olduğunuz veya yönettiğiniz portların görevleri burada görünecek.';

  @override
  String get taskEmptyMine => 'Portlarınızda size atanan görevler burada görünecek.';

  @override
  String get taskUpdated => 'Güncellendi';

  @override
  String get taskUnassigned => 'Atanmadı';

  @override
  String get taskFieldLevel => 'Seviye';

  @override
  String get taskFieldAssignees => 'Atananlar';

  @override
  String get taskFieldPlace => 'Eklenecek yer';

  @override
  String get taskTitleHint => 'örneğin Başarısız ödemelere yeniden deneme düğmesi ekle';

  @override
  String get taskDescriptionHint => 'Ayrıntılar, bağlantılar, kabul kriterleri…';

  @override
  String get taskPlaceBoardHint => 'Hemen panoda';

  @override
  String get taskPlaceBacklogHint => 'Sonraya planlayın';

  @override
  String get taskNoPorts => 'Henüz port yok';

  @override
  String get taskNoPortsHint => 'Görevler sahibi olduğunuz veya yönettiğiniz portlarda yer alır. Önce bir port oluşturun.';

  @override
  String taskDeleteTitle(String key) {
    return '$key silinsin mi?';
  }

  @override
  String get taskDeleteMessage => 'Görev tüm ekip için porttan silinecek. Bu işlem geri alınamaz.';

  @override
  String get taskDeleted => 'Görev silindi';

  @override
  String get taskPortClosedNote => 'Bu port kapalı, bu yüzden görevleri salt okunurdur.';

  @override
  String get taskReadOnlyNote => 'Bu görevi yalnızca port sahibi, bir yönetici veya görev atanan kişi değiştirebilir.';

  @override
  String get taskResume => 'Devam et';

  @override
  String get taskPause => 'Duraklat';

  @override
  String get taskReopen => 'Yeniden aç';

  @override
  String get taskYourTimer => 'Zamanlayıcınız';

  @override
  String get taskTimeSpent => 'Harcanan süre';

  @override
  String taskTotalSpent(String time) {
    return 'Toplam $time';
  }

  @override
  String get taskNoTimeTracked => 'Henüz süre kaydedilmedi.';

  @override
  String get taskTimerDoneHint => 'Bu görev tamamlandı. Süre takibi için yeniden açın.';

  @override
  String get taskTimerReviewHint => 'Bu görev incelemede. «Devam ediyor» durumuna dönünce süre yeniden takip edilir.';

  @override
  String taskSpentMinutes(String minutes) {
    return '$minutes dk';
  }

  @override
  String taskSpentHours(String hours) {
    return '$hours sa';
  }

  @override
  String taskBoardSummary(String done, String open) {
    return 'Açık: $open · Tamamlanan: $done';
  }

  @override
  String taskBacklogSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Henüz Görevler\'de olmayan $count açık görev');
    return '$_temp0';
  }

  @override
  String get taskBacklogPlanHint => 'Görevler\'e neyin taşınacağını port sahibi ve yöneticiler planlar';

  @override
  String get taskBacklogEmpty => 'Birikmiş işler boş. Tüm görevler Görevler bölümünde.';

  @override
  String get taskMoveTo => 'Taşı…';

  @override
  String get taskMoveToBoard => 'Görevler\'e taşı';

  @override
  String taskMovedToBoard(String key) {
    return '$key, Görevler\'e taşındı';
  }

  @override
  String get taskEmptyTodo => 'Yapılacak görev yok. Birikmiş işlerden taşıyın veya yeni görev ekleyin.';

  @override
  String get taskEmptyProgress => 'Devam eden bir şey yok.';

  @override
  String get taskEmptyReview => 'İnceleme bekleyen bir şey yok.';

  @override
  String get taskEmptyDone => 'Henüz tamamlanan bir şey yok.';

  @override
  String get taskPeriodWeek => 'Bu hafta';

  @override
  String get taskPeriodMonth => 'Bu ay';

  @override
  String get taskPeriodAll => 'Tüm zamanlar';

  @override
  String get taskPeriodTodayHint => 'Gece yarısından beri';

  @override
  String get taskPeriodWeekHint => 'Pazartesiden beri';

  @override
  String get taskPeriodMonthHint => 'Ayın 1\'inden beri';

  @override
  String get taskPeriodAllHint => 'Port başladığından beri';

  @override
  String get taskTimersMember => 'Üye';

  @override
  String get taskTimersEveryone => 'Herkes';

  @override
  String get taskTimersOnlyYours => 'Burada yalnızca kendi süreniz gösterilir';

  @override
  String get taskTimersTracked => 'Kaydedilen süre';

  @override
  String get taskTimersRunning => 'Şu anda çalışıyor';

  @override
  String taskTimersRunningHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'zamanlayıcı çalışıyor');
    return '$_temp0';
  }

  @override
  String get taskTimersNobody => 'Kimse süre tutmuyor';

  @override
  String taskTimersTasksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'süre kaydedilen görev');
    return '$_temp0';
  }

  @override
  String get taskTimersPeople => 'Kişiler';

  @override
  String get taskTimersPeopleHint => 'süre kaydetti';

  @override
  String get taskTimersEntries => 'Kayıtlar';

  @override
  String get taskTimersEntriesHint => 'çalışma kayıtları';

  @override
  String get taskTimersLive => 'Canlı, her saniye güncellenir';

  @override
  String get taskTimersNoneRunning => 'Çalışan zamanlayıcı yok. Süre tutmak için bir görev açın ve Başlat\'a basın.';

  @override
  String get taskTimersByMember => 'Üyeye göre';

  @override
  String get taskTimersByTask => 'Göreve göre';

  @override
  String get taskTimersNothing => 'Bu dönemde süre kaydedilmedi.';

  @override
  String get taskTimersLog => 'Zaman günlüğü';

  @override
  String get taskTimersLogHint => 'Her başlatma ve duraklatma, en yeniler önce';

  @override
  String get taskTimersLogEmpty => 'Henüz süre kaydedilmedi';

  @override
  String get taskTimersLogEmptyHint => 'Panoda bir görev açın ve Başlat\'a basın. Her çalışma kaydı burada görünecek.';

  @override
  String get taskTimersNow => 'şimdi';

  @override
  String get commonHigh => 'Yüksek';

  @override
  String get commonMedium => 'Orta';

  @override
  String get commonLow => 'Düşük';

  @override
  String get taskLevelEasy => 'Kolay';

  @override
  String get taskLevelNormal => 'Normal';

  @override
  String get taskLevelHard => 'Zor';

  @override
  String get taskTypeStory => 'Hikâye';

  @override
  String get commonTask => 'Görev';

  @override
  String get taskTypeBug => 'Hata';

  @override
  String get taskFilters => 'Filtreler';

  @override
  String get taskViewTable => 'Tablo';

  @override
  String get taskViewBoard => 'Pano';

  @override
  String get taskTimerRunning => 'Zamanlayıcınız çalışıyor';

  @override
  String get taskTimerLong => 'Zamanlayıcınız hâlâ çalışıyor — çalışmayı bıraktıysanız duraklatın';

  @override
  String get taskTeamWorking => 'Ekip şu an çalışıyor';

  @override
  String get taskSortByPriority => 'Önceliğe göre sırala';

  @override
  String get taskSortConfirmTitle => 'Önceliğe göre sıralansın mı?';

  @override
  String get taskSortConfirmText =>
      'Bu listedeki görevler Yüksek → Orta → Düşük sırasına girer. Elle verdiğiniz sıra değişir — sonra yeniden sürükleyebilirsiniz.';

  @override
  String get taskSort => 'Sırala';

  @override
  String get taskSorted => 'Önceliğe göre sıralandı';

  @override
  String taskSpentYears(String years) {
    return '$years yıl';
  }

  @override
  String taskSpentMonths(String months) {
    return '$months ay';
  }

  @override
  String taskSpentDays(String days) {
    return '$days g';
  }

  @override
  String taskSpentSeconds(String seconds) {
    return '$seconds sn';
  }

  @override
  String get taskByStatus => 'Duruma göre';

  @override
  String get taskByPriority => 'Önceliğe göre';

  @override
  String get taskByPort => 'Porta göre';

  @override
  String get taskSelectHint => 'Ayrıntılarını görmek için bir görev seçin.';

  @override
  String get taskByPerson => 'Kişiye göre';

  @override
  String taskPersonStat(String open, String percent) {
    return 'Açık: $open · %$percent tamamlandı';
  }

  @override
  String get taskBoardNoPorts => 'Pano, sahibi ya da yöneticisi olduğunuz açık portları gösterir.';

  @override
  String get taskAddImages => 'Görsel ekle';

  @override
  String taskImageNumber(String number) {
    return 'Görsel $number';
  }

  @override
  String taskImagesHint(String count) {
    return 'En fazla $count görsel.';
  }

  @override
  String taskImagesLimit(String count) {
    return 'Bir göreve en fazla $count görsel eklenebilir.';
  }

  @override
  String taskCreatedImagesFailed(String key, String reason) {
    return '$key oluşturuldu, ancak bazı görseller yüklenemedi: $reason';
  }

  @override
  String taskSavedImagesFailed(String reason) {
    return 'Kaydedildi, ancak bazı görseller güncellenemedi: $reason';
  }

  @override
  String get taskImagesOnly => 'Yalnızca görsel eklenebilir — diğer dosyaları Belgeler\'e yükleyin.';

  @override
  String get timerPanelPaused => 'Duraklatıldı';

  @override
  String get timerPanelMyTasks => 'Görevlerim';

  @override
  String get timerPanelNoTasks => 'Başka açık görev yok';

  @override
  String get timerPanelOpen => 'Görevi aç';
}
