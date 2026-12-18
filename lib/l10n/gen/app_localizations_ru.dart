// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get signIn => 'Войти';

  @override
  String get signUp => 'Создать аккаунт';

  @override
  String get logOut => 'Выйти';

  @override
  String get logOutConfirm => 'Выйти из Portfly на этом устройстве?';

  @override
  String get loginWelcome => 'С возвращением';

  @override
  String get loginHint => 'Войдите по имени пользователя или номеру телефона';

  @override
  String get loginField => 'Имя пользователя или телефон';

  @override
  String get password => 'Пароль';

  @override
  String get passwordRepeat => 'Повторите пароль';

  @override
  String get passwordsDiffer => 'Пароли не совпадают';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get noAccount => 'Впервые на Portfly?';

  @override
  String get haveAccount => 'Уже есть аккаунт?';

  @override
  String get verifyTitle => 'Подтвердите, что это вы';

  @override
  String get methodTelegram => 'Telegram';

  @override
  String get methodTotp => 'Приложение-аутентификатор';

  @override
  String get verifyTelegramHint => 'Введите код, который мы отправили в Telegram';

  @override
  String get verifyTotpHint => 'Введите код из приложения-аутентификатора';

  @override
  String get code => 'Код';

  @override
  String get resendCode => 'Отправить код ещё раз';

  @override
  String get codeSent => 'Код отправлен';

  @override
  String get useAnotherLogin => 'Войти в другой аккаунт';

  @override
  String get signupTitle => 'Присоединяйтесь к Portfly';

  @override
  String get signupHint => 'Находите работу, собирайте команду и показывайте портфолио';

  @override
  String get firstName => 'Имя';

  @override
  String get lastName => 'Фамилия';

  @override
  String get resetTitle => 'Сброс пароля';

  @override
  String get resetHint => 'Мы отправим код в Telegram, привязанный к вашему аккаунту';

  @override
  String get resetCodeHint => 'Введите код из Telegram. Если вы используете приложение-аутентификатор, введите резервный код: приложение будет отключено.';

  @override
  String get sendCode => 'Отправить код';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get authenticatorCode => 'Код аутентификатора';

  @override
  String get changePassword => 'Сменить пароль';

  @override
  String get passwordChanged => 'Пароль изменён. Теперь можно войти.';

  @override
  String get errGeneric => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get errNetwork => 'Нет связи с сервером. Проверьте интернет.';

  @override
  String get errUnauthorized => 'Сеанс истёк. Войдите снова.';

  @override
  String get errForbidden => 'У вас нет доступа.';

  @override
  String get errNotFound => 'Не найдено.';

  @override
  String get errTooManyRequests => 'Слишком много запросов. Подождите немного.';

  @override
  String get errServer => 'Сбой на сервере. Повторите попытку позже.';

  @override
  String get retry => 'Повторить';

  @override
  String get cancel => 'Отмена';

  @override
  String get close => 'Закрыть';

  @override
  String get save => 'Сохранить';

  @override
  String get saved => 'Сохранено';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Изменить';

  @override
  String get back => 'Назад';

  @override
  String get next => 'Далее';

  @override
  String get search => 'Поиск';

  @override
  String get loading => 'Загрузка…';

  @override
  String get showMore => 'Показать ещё';

  @override
  String get language => 'Язык';

  @override
  String get minimize => 'Свернуть';

  @override
  String get maximize => 'Развернуть';

  @override
  String get restoreDown => 'Свернуть в окно';

  @override
  String get navPorts => 'Порты';

  @override
  String get navTasks => 'Задачи';

  @override
  String get navMessages => 'Сообщения';

  @override
  String get navNotifications => 'Уведомления';

  @override
  String get navSettings => 'Настройки';

  @override
  String get navProfile => 'Профиль';

  @override
  String get justNow => 'только что';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты назад',
      many: '$count минут назад',
      few: '$count минуты назад',
      one: '$count минуту назад',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа назад',
      many: '$count часов назад',
      few: '$count часа назад',
      one: '$count час назад',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String get phoneRequiredTitle => 'Подтвердите телефон';

  @override
  String get phoneRequiredAction => 'Открыть настройки безопасности';

  @override
  String get dateClear => 'Очистить';

  @override
  String get dateToday => 'Сегодня';

  @override
  String get datePreviousMonth => 'Предыдущий месяц';

  @override
  String get dateNextMonth => 'Следующий месяц';

  @override
  String get commonUsername => 'Имя пользователя';

  @override
  String get commonAgreedAmount => 'Согласованная сумма';

  @override
  String get commonPaymentVerified => 'Оплата подтверждена';

  @override
  String commonMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count участника',
      many: '$count участников',
      few: '$count участника',
      one: '$count участник',
    );
    return '$_temp0';
  }

  @override
  String commonDueDate(String date) {
    return 'Срок: $date';
  }

  @override
  String get commonOpenPort => 'Открыть порт';

  @override
  String get commonRequestToJoin => 'Подать заявку';

  @override
  String get commonRole => 'Роль';

  @override
  String get commonEGFrontendEngineer => 'например, фронтенд-разработчик';

  @override
  String get commonMessage => 'Сообщение';

  @override
  String get commonWhyYouAreA => 'Почему вы подходите: опыт, занятость, ссылки';

  @override
  String get commonNoPhoneEMail => 'Без телефона, e-mail и Telegram. После принятия общение идёт в чате порта.';

  @override
  String commonPortPricePrice(String price) {
    return 'Цена порта: $price';
  }

  @override
  String get commonDeliveryTime => 'Срок выполнения';

  @override
  String get commonDaysEG14 => 'В днях, например 14';

  @override
  String get commonSendRequest => 'Отправить заявку';

  @override
  String get commonAll => 'Все';

  @override
  String get commonOpenToWork => 'Открыт(а) к работе';

  @override
  String get commonPort => 'Порт';

  @override
  String get commonPriority => 'Приоритет';

  @override
  String get commonStatus => 'Статус';

  @override
  String get commonToDo => 'К выполнению';

  @override
  String get commonInProgress => 'В работе';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonAddToCandidates => 'Добавить в кандидаты';

  @override
  String get commonAccept => 'Принять';

  @override
  String get commonDecline => 'Отклонить';

  @override
  String get commonCopy => 'Скопировать';

  @override
  String get commonManage => 'Управлять';

  @override
  String get commonYesterday => 'Вчера';

  @override
  String get commonMembers => 'Участники';

  @override
  String get commonOwner => 'Владелец';

  @override
  String get commonMember => 'Участник';

  @override
  String get commonNoDescriptionYet => 'Описания пока нет.';

  @override
  String get commonCompleted => 'Завершён';

  @override
  String get commonAll2 => 'Все';

  @override
  String get commonNotSet => 'Не указано';

  @override
  String get commonUpload => 'Загрузить';

  @override
  String get commonOverview => 'Обзор';

  @override
  String get commonAnalytics => 'Аналитика';

  @override
  String get commonType => 'Тип';

  @override
  String get commonImage => 'Изображение';

  @override
  String get commonTitle => 'Название';

  @override
  String get commonDescription => 'Описание';

  @override
  String get commonDocument => 'Документ';

  @override
  String commonPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека',
      many: '$count человек',
      few: '$count человека',
      one: '$count человек',
    );
    return '$_temp0';
  }

  @override
  String get commonTrafficSources => 'Источники трафика';

  @override
  String get commonNewPort => 'Новый порт';

  @override
  String get commonInReview => 'На проверке';

  @override
  String commonDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count дня', many: '$count дней', few: '$count дня', one: '$count день');
    return '$_temp0';
  }

  @override
  String get commonDueDate2 => 'Срок';

  @override
  String get commonNoDueDate => 'Без срока';

  @override
  String get commonTeam => 'Команда';

  @override
  String get commonProgress => 'Прогресс';

  @override
  String get commonYou => 'Вы';

  @override
  String get commonInviteMember => 'Пригласить участника';

  @override
  String get commonStart => 'Начать';

  @override
  String commonDeleteName(String name) {
    return 'Удалить $name?';
  }

  @override
  String get commonCloseAndPayOut => 'Закрыть и выплатить';

  @override
  String get commonSignIn => 'Вход';

  @override
  String get commonNewTask => 'Новая задача';

  @override
  String get commonBacklog => 'Бэклог';

  @override
  String get lightTheme => 'Светлая тема';

  @override
  String get darkTheme => 'Тёмная тема';

  @override
  String get fullScreen => 'Полный экран';

  @override
  String get exitFullScreen => 'Выйти из полноэкранного режима';

  @override
  String get portfolioBadgeVerified => 'Подтверждено документами';

  @override
  String get portfolioBadgePremium => 'Premium-участник';

  @override
  String get homePlanPremium => 'Premium';

  @override
  String homePremiumUntil(String date) {
    return 'Активен до $date';
  }

  @override
  String confirmSolve(String problem) {
    return 'Решите, чтобы подтвердить: $problem';
  }

  @override
  String get confirmAnswer => 'Ответ';

  @override
  String get trayOpen => 'Открыть Portfly';

  @override
  String get trayQuit => 'Выйти';

  @override
  String get desktopStillRunning => 'Portfly продолжает работать';

  @override
  String get desktopStillRunningHint => 'Новые сообщения будут появляться здесь. Чтобы закрыть полностью, используйте значок возле часов.';

  @override
  String updateAvailable(String version) {
    return 'Доступна версия Portfly $version';
  }

  @override
  String updateInstall(String version) {
    return 'Установить $version';
  }

  @override
  String updateDownloading(String percent) {
    return 'Загрузка $percent%';
  }

  @override
  String get updateInstalling => 'Установка…';

  @override
  String get updateDownloadingPlain => 'Загрузка…';

  @override
  String get updateFailed => 'Не удалось установить обновление. Попробуйте ещё раз или скачайте его на portfly.me/download.';

  @override
  String get chatSearchHint => 'Поиск по портам и участникам';

  @override
  String get chatNoConversations => 'Чатов пока нет.';

  @override
  String chatNoMatches(String query) {
    return 'По запросу «$query» чатов нет.';
  }

  @override
  String get chatNoConversationsTitle => 'Чатов пока нет';

  @override
  String get chatNoConversationsHint => 'У каждого порта есть чат команды. Создайте порт или вступите в него, чтобы начать общение.';

  @override
  String get chatPickTitle => 'Выберите чат';

  @override
  String get chatPickHint => 'Выберите порт слева, чтобы открыть его чат.';

  @override
  String get chatCompleted => 'Завершённые';

  @override
  String get chatNoMessagesYet => 'Сообщений пока нет';

  @override
  String get chatDeletedUser => 'Удалённый пользователь';

  @override
  String get chatPhoto => 'Фото';

  @override
  String chatPhotoFrom(String name) {
    return 'Фото: $name';
  }

  @override
  String get chatPhotoFromYou => 'Ваше фото';

  @override
  String get chatImageFailed => 'Не удалось загрузить изображение.';

  @override
  String get chatEdited => 'изменено';

  @override
  String get chatEditing => 'Редактирование сообщения';

  @override
  String get chatReply => 'Ответить';

  @override
  String chatReplyingTo(String name) {
    return 'Ответ для $name';
  }

  @override
  String get chatCancelReply => 'Отменить ответ';

  @override
  String get chatWriteHint => 'Напишите сообщение…';

  @override
  String get chatSend => 'Отправить';

  @override
  String get chatAttachImage => 'Прикрепить изображение';

  @override
  String get chatRemoveImage => 'Убрать изображение';

  @override
  String get chatImages => 'Изображения';

  @override
  String get chatLoadOlder => 'Загрузить ранние сообщения';

  @override
  String get chatNoMessages => 'Сообщений нет.';

  @override
  String get chatSayHello => 'Сообщений пока нет. Поздоровайтесь!';

  @override
  String get chatClosedNote => 'Этот порт закрыт. История чата доступна только для чтения.';

  @override
  String get chatDeleteTitle => 'Удалить это сообщение?';

  @override
  String get chatDeleteMessage => 'Сообщение будет удалено для всех в порту.';

  @override
  String get chatMessageDeleted => 'Сообщение удалено';

  @override
  String get chatTaskNoAccess => 'Эта задача не назначена вам. Открыть её могут только владелец порта, администраторы и исполнители.';

  @override
  String chatMemberYou(String name) {
    return '$name (вы)';
  }

  @override
  String chatPortDue(String date) {
    return 'Срок: $date';
  }

  @override
  String get chatOpenInPort => 'Открыть в порту';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count непрочитанных сообщения',
      many: '$count непрочитанных сообщений',
      few: '$count непрочитанных сообщения',
      one: '$count непрочитанное сообщение',
    );
    return '$_temp0';
  }

  @override
  String chatSizeBytes(String value) {
    return '$value Б';
  }

  @override
  String chatSizeKb(String value) {
    return '$value КБ';
  }

  @override
  String chatSizeMb(String value) {
    return '$value МБ';
  }

  @override
  String chatSizeGb(String value) {
    return '$value ГБ';
  }

  @override
  String get chatAttach => 'Прикрепить';

  @override
  String get chatAttachFile => 'Прикрепить файл';

  @override
  String get chatPaste => 'Вставить из буфера';

  @override
  String get chatCopied => 'Скопировано';

  @override
  String get chatCopyFailed => 'Не удалось скопировать';

  @override
  String get chatCopyText => 'Копировать текст';

  @override
  String get chatCopyImage => 'Копировать изображение';

  @override
  String chatCopyFile(String name) {
    return 'Копировать $name';
  }

  @override
  String get notifUnread => 'Непрочитанные';

  @override
  String get notifMarkAllRead => 'Отметить все как прочитанные';

  @override
  String get notifShowOlder => 'Показать более ранние';

  @override
  String get notifCaughtUp => 'Всё прочитано';

  @override
  String get notifCaughtUpHint => 'Непрочитанных уведомлений нет.';

  @override
  String get notifEmpty => 'Уведомлений пока нет';

  @override
  String get notifEmptyHint => 'Здесь появятся приглашения, заявки, предложения и обновления задач.';

  @override
  String get portsSearchHint => 'Поиск портов';

  @override
  String get portsRoleOwner => 'Мои';

  @override
  String get portsRoleMember => 'Участвую';

  @override
  String get portsEmptyTitle => 'Здесь нет портов';

  @override
  String get portsEmptyHint => 'Измените фильтр или создайте новый порт.';

  @override
  String get portStatusTrack => 'По плану';

  @override
  String get portStatusRisk => 'Под угрозой';

  @override
  String get portVisibilityPublic => 'Публичный';

  @override
  String get portVisibilityLink => 'По ссылке';

  @override
  String get portVisibilityPrivate => 'Приватный';

  @override
  String get portVisibilityPublicHint => 'Показан в «Обзоре», любой может подать заявку';

  @override
  String get portVisibilityLinkHint => 'Не в списке, по ссылке можно посмотреть и подать заявку';

  @override
  String get portVisibilityPrivateHint => 'Только ваша команда';

  @override
  String get portRoleAdmin => 'Администратор';

  @override
  String portOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count открытые задачи',
      many: '$count открытых задач',
      few: '$count открытые задачи',
      one: '$count открытая задача',
    );
    return '$_temp0';
  }

  @override
  String get portNoOpenTasks => 'Нет открытых задач';

  @override
  String get portCreateAction => 'Создать порт';

  @override
  String get portName => 'Название';

  @override
  String get portNameHint => 'например, редизайн мобильного приложения';

  @override
  String portPriceLabel(String currency) {
    return 'Цена, $currency';
  }

  @override
  String get portPriceHint => 'например, 1500';

  @override
  String get portOptional => 'Необязательно';

  @override
  String get portDescriptionHint => 'Цель, объём, ссылки…';

  @override
  String get portVisibility => 'Видимость';

  @override
  String get portChat => 'Чат порта';

  @override
  String get portTabTimers => 'Таймеры';

  @override
  String get portTabHiring => 'Найм';

  @override
  String get portTabDocuments => 'Документы';

  @override
  String portOwnerLine(String name) {
    return 'Владелец: $name';
  }

  @override
  String get portClosedNote => 'Этот порт закрыт. Его история доступна только для чтения.';

  @override
  String get portAbout => 'О порте';

  @override
  String get portPrice => 'Цена';

  @override
  String get portNoFixedPrice => 'Без фиксированной цены';

  @override
  String get portHiringOpen => 'Открыт';

  @override
  String get portHiringPaused => 'Приостановлен';

  @override
  String get portHiringPausedButton => 'Найм приостановлен';

  @override
  String get portOpenRoles => 'Открытые роли';

  @override
  String get portAnyRole => 'Любая роль. Расскажите владельцу, чем можете помочь.';

  @override
  String get portMyStatusRequest => 'Заявка отправлена, ждём ответа владельца';

  @override
  String get portMyStatusCandidate => 'Вы кандидат';

  @override
  String get portMyStatusRejected => 'Ваша заявка отклонена';

  @override
  String get portMyStatusInvited => 'Вы приглашены в этот порт';

  @override
  String get portInvitationAccepted => 'Вы вступили в порт';

  @override
  String get portViewOffer => 'Посмотреть предложение';

  @override
  String get portRequestSent => 'Заявка отправлена';

  @override
  String get portJoinTitle => 'Заявка на вступление';

  @override
  String portJoinHint(String name) {
    return 'Владелец порта $name рассмотрит вашу заявку.';
  }

  @override
  String portJoinPrice(String currency) {
    return 'Ваша цена, $currency';
  }

  @override
  String get portStatProgressHint => 'С учётом уровня задач';

  @override
  String get portStatOpen => 'Открытые задачи';

  @override
  String portStatOpenHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count в бэклоге',
      many: '$count в бэклоге',
      few: '$count в бэклоге',
      one: '$count в бэклоге',
      zero: 'В бэклоге пусто',
    );
    return '$_temp0';
  }

  @override
  String get portStatReview => 'Ждут проверки';

  @override
  String get portStatNothingWaiting => 'Ничего не ждёт';

  @override
  String get portPaid => 'Оплачено';

  @override
  String portPaidOf(String paid, String total) {
    return '$paid из $total';
  }

  @override
  String get portUpdated => 'Обновлён';

  @override
  String get portView => 'Посмотреть';

  @override
  String get portOpenTasksAction => 'Открыть задачи';

  @override
  String get portOnlyOwnerManages => 'добавлять и удалять участников может только владелец';

  @override
  String get portInviteHint => 'Человек получит уведомление и вступит после принятия.';

  @override
  String get portInviteSend => 'Отправить приглашение';

  @override
  String portInviteSent(String name) {
    return 'Приглашение отправлено: $name';
  }

  @override
  String get portUsernameHint => 'например, omar_haddad';

  @override
  String get portMemberTitle => 'Должность';

  @override
  String portAgreed(String amount) {
    return 'согласовано $amount';
  }

  @override
  String get portLockedUntilClose => 'заблокировано до закрытия порта';

  @override
  String portAdminOn(String name) {
    return '$name теперь администратор';
  }

  @override
  String portAdminOff(String name) {
    return '$name больше не администратор';
  }

  @override
  String get portRemove => 'Удалить';

  @override
  String portRemoveTitle(String name) {
    return 'Удалить $name?';
  }

  @override
  String get portRemoveMessage => 'Участник потеряет доступ к этому порту.';

  @override
  String portRemoved(String name) {
    return '$name: удалён(а) из порта';
  }

  @override
  String get portPendingInvites => 'Ожидающие приглашения';

  @override
  String portInvitedAgo(String time) {
    return 'приглашён(а) $time';
  }

  @override
  String get portWaiting => 'Ожидание';

  @override
  String get portKeep => 'Оставить';

  @override
  String get portInviteCancel => 'Отменить приглашение';

  @override
  String portInviteCancelTitle(String name) {
    return 'Отменить приглашение: $name?';
  }

  @override
  String get portInviteCancelMessage => 'Приглашение перестанет действовать. Позже можно пригласить снова.';

  @override
  String get portInviteCancelled => 'Приглашение отменено';

  @override
  String get portStageRequested => 'Заявки';

  @override
  String get portStageCandidates => 'Кандидаты';

  @override
  String get portStageAccepted => 'Принятые';

  @override
  String get portStageRejected => 'Отклонённые';

  @override
  String get portStageRequestedEmpty => 'Новых заявок нет.';

  @override
  String get portStageCandidatesEmpty => 'Кандидатов пока нет. Добавьте людей из раздела «Заявки».';

  @override
  String get portStageAcceptedEmpty => 'Пока никто не принят.';

  @override
  String get portStageRejectedEmpty => 'Отклонённых заявок нет.';

  @override
  String get portHiringStateClosed => 'Этот порт закрыт, найм завершён';

  @override
  String get portHiringStateOpen => 'Найм открыт, можно подавать заявки';

  @override
  String get portHiringStatePaused => 'Найм приостановлен, новых заявок нет';

  @override
  String get portPause => 'Приостановить';

  @override
  String get portPauseTitle => 'Приостановить найм?';

  @override
  String get portPauseMessage => 'Новые заявки подать будет нельзя. Текущие останутся здесь.';

  @override
  String get portPauseConfirm => 'Приостановить найм';

  @override
  String get portHiringStartedToast => 'Найм начат';

  @override
  String get portHiringPausedToast => 'Найм приостановлен';

  @override
  String get portApplicant => 'Соискатель';

  @override
  String portRequestedOn(String date) {
    return 'Заявка: $date';
  }

  @override
  String portAsked(String amount) {
    return 'Запрошено: $amount';
  }

  @override
  String portOfferBadge(String amount) {
    return 'Предложение $amount, ожидание';
  }

  @override
  String get portReject => 'Отклонить';

  @override
  String portRejectTitle(String name) {
    return 'Отклонить $name?';
  }

  @override
  String get portRejectMessage => 'Заявка перейдёт в раздел «Отклонённые».';

  @override
  String portRejected(String name) {
    return '$name: заявка отклонена';
  }

  @override
  String get portReconsiderConfirm => 'Пересмотреть';

  @override
  String portReconsiderTitle(String name) {
    return 'Пересмотреть заявку: $name?';
  }

  @override
  String get portReconsiderMessage => 'Заявка вернётся в раздел «Заявки».';

  @override
  String portMovedToRequested(String name) {
    return '$name: заявка перемещена в «Заявки»';
  }

  @override
  String portCandidateTitle(String name) {
    return 'Добавить $name в кандидаты?';
  }

  @override
  String portCandidateMessage(String role) {
    return 'Заявка на роль: $role.';
  }

  @override
  String portCandidateMessageOffer(String role) {
    return 'Заявка на роль: $role. Затем можно отправить предложение.';
  }

  @override
  String portAddedCandidate(String name) {
    return '$name: добавлен(а) в кандидаты';
  }

  @override
  String portAcceptTitle(String name) {
    return 'Принять $name?';
  }

  @override
  String portAcceptMessage(String name, String port, String role) {
    return '$name вступит в порт $port на роль $role.';
  }

  @override
  String portJoinedPort(String name, String port) {
    return '$name вступил(а) в порт $port';
  }

  @override
  String get portJoinedBadge => 'Вступил(а) в порт';

  @override
  String get portOffer => 'Предложение';

  @override
  String portOfferTitleOwner(String name) {
    return 'Предложение для: $name';
  }

  @override
  String portOfferTitleCandidate(String name) {
    return 'Предложение от: $name';
  }

  @override
  String portOfferForRole(String applicant, String port) {
    return '$applicant для порта $port';
  }

  @override
  String portOfferFrom(String name) {
    return 'От: $name';
  }

  @override
  String get portOfferMake => 'Сделать предложение';

  @override
  String get portOfferChange => 'Изменить предложение';

  @override
  String get portOfferSend => 'Отправить предложение';

  @override
  String get portOfferSent => 'Предложение отправлено';

  @override
  String get portOfferAsked => 'Запрошено';

  @override
  String get portOfferYourBid => 'Ваша цена';

  @override
  String get portOfferAgreed => 'Согласовано';

  @override
  String get portOfferPendingTitle => 'Ожидающее предложение';

  @override
  String get portOfferWaiting => 'Ожидание ответа';

  @override
  String portOfferWaitingFor(String name) {
    return 'Ждём ответа: $name.';
  }

  @override
  String get portOfferClosedHint => 'Этот порт закрыт, поэтому предложение можно только отклонить.';

  @override
  String portOfferAcceptHint(String port) {
    return 'Примите, чтобы вступить в порт $port. Сумма будет выплачена при закрытии порта.';
  }

  @override
  String get portOfferAccept => 'Принять предложение';

  @override
  String portOfferJoined(String port) {
    return 'Вы вступили в порт $port';
  }

  @override
  String get portOfferDeclinedToast => 'Предложение отклонено';

  @override
  String get portOfferWithdraw => 'Отозвать';

  @override
  String get portOfferWithdrawnToast => 'Предложение отозвано';

  @override
  String get portOfferNone => 'Предложения пока нет. Владелец рассматривает кандидатов.';

  @override
  String get portOfferPayFirst => 'Сначала оплатите цену порта. Предложения можно отправлять после подтверждения оплаты.';

  @override
  String portOfferAmount(String currency) {
    return 'Сумма, $currency';
  }

  @override
  String portOfferAvailable(String amount) {
    return 'От цены порта осталось до $amount.';
  }

  @override
  String get portOfferNote => 'Примечание';

  @override
  String get portOfferNoteHint => 'Объём, сроки, этапы…';

  @override
  String get portOfferHistory => 'История';

  @override
  String get portOfferAccepted => 'Принято';

  @override
  String get portOfferDeclined => 'Отклонено';

  @override
  String get portOfferWithdrawn => 'Отозвано';

  @override
  String get portOfferPending => 'Ожидает';

  @override
  String portOfferAnswered(String created, String responded) {
    return '$created, ответ: $responded';
  }

  @override
  String get portDocSearch => 'Поиск по названию или ключу';

  @override
  String portUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Загрузка: $count…',
      many: 'Загрузка: $count…',
      few: 'Загрузка: $count…',
      one: 'Загрузка: $count…',
    );
    return '$_temp0';
  }

  @override
  String portUploaded(String file, String key) {
    return 'Файл $file загружен как $key';
  }

  @override
  String portDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count файла', many: '$count файлов', few: '$count файла', one: '$count файл');
    return '$_temp0';
  }

  @override
  String get portDocEmptyTitle => 'Документов пока нет';

  @override
  String get portDocEmptyHint => 'Загрузите ТЗ, таблицы, PDF или изображения один раз и обсуждайте их в чате по ключу.';

  @override
  String get portDocEmptyClosed => 'Этот порт закрыт, и документов в нём нет.';

  @override
  String portDocNoMatch(String query) {
    return 'По запросу «$query» документов нет.';
  }

  @override
  String get portDocKindSheet => 'Таблица';

  @override
  String get portDocKindPdf => 'PDF';

  @override
  String portCopyKey(String key) {
    return 'Скопировать $key';
  }

  @override
  String portKeyCopied(String key) {
    return '$key скопирован, вставьте в чат';
  }

  @override
  String portDownload(String name) {
    return 'Скачать: $name';
  }

  @override
  String get portDocOpenFailed => 'Не удалось открыть файл.';

  @override
  String get portDocDeleteMessage => 'В сообщениях чата, где упомянут этот документ, он будет показан как удалённый.';

  @override
  String portDocDeleted(String name) {
    return '$name: удалено';
  }

  @override
  String get portSettingsGeneral => 'Общие';

  @override
  String get portSettingsJobPost => 'Объявление о работе';

  @override
  String get portSettingsSaved => 'Настройки сохранены';

  @override
  String get portPriceVerifiedHint => 'Фиксированная цена. После оплаты у объявления появится отметка «Оплата подтверждена».';

  @override
  String get portRolesHint => 'Через запятую. При подаче заявки человек выбирает одну.';

  @override
  String get portRolesPlaceholder => 'Фронтенд-разработчик, дизайнер';

  @override
  String get portPayment => 'Оплата';

  @override
  String portPay(String amount) {
    return 'Оплатить $amount';
  }

  @override
  String get portPayStarting => 'Запуск…';

  @override
  String portPayHintVerified(String amount) {
    return 'Оплачено $amount. В объявлении показывается «Оплата подтверждена».';
  }

  @override
  String get portPayHintNothing => 'За этот порт ничего не оплачено.';

  @override
  String get portPayHintNoPrice => 'Сначала укажите цену, затем оплатите её, чтобы получить отметку «Оплата подтверждена».';

  @override
  String get portPayHintSave => 'Перед оплатой сохраните новую цену.';

  @override
  String portPayHintPay(String amount) {
    return 'Оплатите $amount, чтобы получить отметку «Оплата подтверждена».';
  }

  @override
  String portPaymentWaiting(String amount, String time) {
    return 'Платёж $amount начат $time, ждём подтверждения от платёжной системы.';
  }

  @override
  String portPaymentPaidOn(String created, String paid) {
    return '$created, оплачено: $paid';
  }

  @override
  String get portPaymentPending => 'Ожидает';

  @override
  String get portPaymentPaid => 'Оплачено';

  @override
  String get portPaymentCancelled => 'Отменено';

  @override
  String get portPaymentRefunded => 'Возвращено';

  @override
  String get portCloseHint =>
      'Порт получит статус «Завершён», каждый участник получит согласованную сумму, а неизрасходованная часть цены вернётся вам. Это нельзя отменить.';

  @override
  String get portCloseReview => 'Проверить и закрыть';

  @override
  String get portClosedPaid => 'Команда получила выплату. Деньги на балансе в разделе «Заработок».';

  @override
  String get portTransferRefund => 'Неизрасходованный остаток';

  @override
  String portFeeLine(String amount, String fee) {
    return '$amount, комиссия $fee';
  }

  @override
  String portFee(String amount) {
    return 'комиссия $amount';
  }

  @override
  String portCloseModalTitle(String name) {
    return 'Закрыть $name?';
  }

  @override
  String get portCloseModalHint => 'Все перечисленные ниже получат выплату из цены порта. Это нельзя отменить.';

  @override
  String get portCloseRefund => 'Неизрасходованная часть цены';

  @override
  String get portCloseNothing => 'За этот порт ничего не оплачено, он просто получит статус «Завершён».';

  @override
  String portClosePaid(String amount) {
    return 'Оплачено: $amount';
  }

  @override
  String portClosePaidFee(String paid, String percent, String total) {
    return 'Оплачено $paid, комиссия Portfly $percent% = $total';
  }

  @override
  String get portClosedToast => 'Порт закрыт, команда получила выплату';

  @override
  String get portDangerZone => 'Опасная зона';

  @override
  String get portDeleteHint => 'Удаляет все задачи, документы, чат, участников и данные о найме. Порт с оплаченными средствами нужно сначала закрыть.';

  @override
  String get portDeleteMessage => 'Все задачи, документы, чат, участники и данные о найме будут удалены. Это нельзя отменить.';

  @override
  String get portDeleteConfirm => 'Удалить порт';

  @override
  String get portUnsaved => 'Есть несохранённые изменения';

  @override
  String get portDiscard => 'Отменить';

  @override
  String get portAnalyticsCompleted => 'Выполнено';

  @override
  String portAnalyticsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Всего $count задачи',
      many: 'Всего $count задач',
      few: 'Всего $count задачи',
      one: 'Всего $count задача',
    );
    return '$_temp0';
  }

  @override
  String get portAnalyticsBugs => 'Открытые баги';

  @override
  String get portAnalyticsNoBugs => 'Открытых багов нет';

  @override
  String get portAnalyticsFixBugs => 'Исправьте до следующего релиза';

  @override
  String get portNoPriceSet => 'Цена не указана';

  @override
  String get portAnalyticsByStatus => 'Задачи по статусам';

  @override
  String get portAnalyticsByStatusHint => 'Доска и бэклог вместе';

  @override
  String get portAnalyticsWorkload => 'Нагрузка';

  @override
  String get portAnalyticsWorkloadHint => 'Открытые задачи на участника с учётом уровня';

  @override
  String portAnalyticsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count открыто',
      many: '$count открыто',
      few: '$count открыто',
      one: '$count открыта',
    );
    return '$_temp0';
  }

  @override
  String get portAnalyticsByType => 'Задачи по типам';

  @override
  String get portAnalyticsByTypeHint => 'Истории, задачи и баги';

  @override
  String get portAnalyticsFunnel => 'Воронка найма';

  @override
  String get portAnalyticsFunnelHint => 'Соискатели по этапам';

  @override
  String get portStatusReviewTask => 'На проверке';

  @override
  String get portTypeStories => 'Истории';

  @override
  String get portTypeBugs => 'Баги';

  @override
  String get portCreateDiscardTitle => 'Отменить создание порта?';

  @override
  String get portCreateDiscardHint => 'Введённые данные не сохранятся.';

  @override
  String get portCreateDiscard => 'Отменить';

  @override
  String get portStepBasicsTitle => 'О чём этот порт?';

  @override
  String get portStepBasicsHint => 'Дайте понятное название и опишите цель.';

  @override
  String get portStepTermsTitle => 'Цена и срок';

  @override
  String get portStepTermsHint => 'Их можно изменить позже.';

  @override
  String get portStepTeamTitle => 'Кто его увидит?';

  @override
  String get portStepTeamHint => 'Выберите видимость и нужные роли.';

  @override
  String portStepOf(String step, String total) {
    return 'Шаг $step из $total';
  }

  @override
  String get portNext => 'Далее';

  @override
  String get portPreview => 'Предпросмотр';

  @override
  String portInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Через $count дня',
      many: 'Через $count дней',
      few: 'Через $count дня',
      one: 'Через $count день',
    );
    return '$_temp0';
  }

  @override
  String get portRolesLabel => 'Нужные роли';

  @override
  String get portRoleAdd => 'Добавить роль';

  @override
  String get portRoleRemove => 'Удалить роль';

  @override
  String portInvitedTo(String port) {
    return 'Вас пригласили в $port';
  }

  @override
  String get portsAssignedToMe => 'Назначено мне';

  @override
  String get portsDueSoon => 'Скоро срок';

  @override
  String get portsNoMyTasks => 'Нет открытых задач, назначенных вам.';

  @override
  String get portsSelectHint => 'Выберите порт, чтобы увидеть сводку и открыть его.';

  @override
  String get portYourRole => 'Ваша роль';

  @override
  String get portProfessions => 'Профессии';

  @override
  String get portSkills => 'Навыки';

  @override
  String get portProfessionsSearch => 'Поиск профессий…';

  @override
  String get portSkillsSearch => 'Поиск навыков…';

  @override
  String get portTagsAddMore => 'Добавить ещё…';

  @override
  String portProfessionsLimit(String max) {
    return 'Не более $max профессий';
  }

  @override
  String portSkillsLimit(String max) {
    return 'Не больше $max навыков';
  }

  @override
  String portProfessionsEmpty(String query) {
    return 'Нет профессий по запросу «$query»';
  }

  @override
  String portSkillsEmpty(String query) {
    return 'По запросу «$query» навыков нет';
  }

  @override
  String portTagRemove(String name) {
    return 'Убрать: $name';
  }

  @override
  String get settingsAppearance => 'Оформление';

  @override
  String get theme => 'Тема';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get settingsProfileHint => 'Фото, имя, описание и рабочие предпочтения.';

  @override
  String get settingsSecurity => 'Безопасность';

  @override
  String get settingsSecurityHint => 'Пароль, двухэтапный вход, телефон и устройства.';

  @override
  String get settingsBilling => 'Тариф и лимиты';

  @override
  String get settingsBillingHint => 'Ваш тариф, что использовано и что даёт Premium.';

  @override
  String get settingsPlanFree => 'Бесплатный';

  @override
  String get settingsPlanTitle => 'Ваш тариф';

  @override
  String get settingsCurrentPlan => 'Текущий тариф';

  @override
  String get settingsPlanFreeHint => 'Premium — это больше заявок и портов в день, большая команда и верхние места в поиске.';

  @override
  String get settingsPaymentSoon => 'Онлайн-оплата скоро появится.';

  @override
  String get settingsCompare => 'Бесплатный и Premium';

  @override
  String get settingsCompareHint =>
      'Дневные лимиты считаются за последние 24 часа. После окончания Premium ничего не удаляется — просто нельзя добавлять сверх бесплатных лимитов.';

  @override
  String get settingsUnlimited => 'Без ограничений';

  @override
  String get settingsLimitActivePorts => 'Активные порты';

  @override
  String get settingsStorageByPort => 'Хранилище по портам';

  @override
  String get settingsStorageHint => 'Сколько места занимают ваши порты — по каждому порту.';

  @override
  String settingsStorageOf(String size) {
    return 'из $size';
  }

  @override
  String get settingsStorageChatImagesTitle => 'Изображения в чате';

  @override
  String settingsStorageUpsell(String size) {
    return 'В Premium — $size.';
  }

  @override
  String get settingsStorageEmpty => 'Файлов пока нет';

  @override
  String get settingsStorageEmptyHint => 'Здесь появятся документы и изображения из чатов ваших портов, кто бы их ни загрузил.';

  @override
  String get settingsSeePremium => 'Посмотреть Premium';

  @override
  String get settingsStorageByPortHint =>
      'Файлы во всех ваших портах занимают ваше хранилище, кто бы их ни загрузил. Завершённые порты тоже учитываются — удаляйте ненужные файлы.';

  @override
  String settingsStorageChatImages(String size) {
    return 'изображения в чате $size';
  }

  @override
  String get settingsLimitDailyPorts => 'Новых портов в день';

  @override
  String get settingsLimitMembers => 'Участников на порт';

  @override
  String get settingsLimitStorage => 'Хранилище';

  @override
  String get settingsLimitInvites => 'Приглашений в день';

  @override
  String get settingsLimitRequests => 'Заявок в день';

  @override
  String get settingsLimitOpenRequests => 'Заявок в ожидании одновременно';

  @override
  String get settingsLimitProjects => 'Работы портфолио';

  @override
  String get settingsLimitPhotos => 'Фото на работу';

  @override
  String get settingsLimitFeatured => 'Выделенные работы';

  @override
  String get settingsLimitSkills => 'Навыки';

  @override
  String get settingsLimitAnalyticsDays => 'История аналитики профиля';

  @override
  String get settingsPerkTop => 'Вверху списка соискателей';

  @override
  String get settingsPerkSearch => 'Выше в поиске специалистов';

  @override
  String get settingsUsagePorts => 'Новые порты, 24 ч';

  @override
  String get settingsUsageRequests => 'Заявки, 24 ч';

  @override
  String get settingsUsageOpenRequests => 'Заявки в ожидании';

  @override
  String get settingsUsageInvites => 'Приглашения, 24 ч';

  @override
  String get settingsUploadPhoto => 'Загрузить фото';

  @override
  String get settingsRemovePhoto => 'Удалить';

  @override
  String get settingsRemovePhotoTitle => 'Удалить фото профиля?';

  @override
  String get settingsRemovePhotoMessage => 'Вместо него будут показаны ваши инициалы.';

  @override
  String get settingsPhotoHint => 'Квадратное, не меньше 400×400 px. JPEG, PNG или WebP.';

  @override
  String get settingsPhotoUpdated => 'Фото обновлено';

  @override
  String get settingsPhotoRemoved => 'Фото удалено';

  @override
  String get settingsVerifiedName => 'Подтверждено документами — чтобы изменить имя, обратитесь в поддержку.';

  @override
  String get settingsBio => 'О себе';

  @override
  String get settingsBioHint => 'Навыки, опыт и образование находятся в портфолио.';

  @override
  String get settingsBirthday => 'Дата рождения';

  @override
  String get settingsTimezone => 'Часовой пояс';

  @override
  String get settingsNothingFound => 'Ничего не найдено';

  @override
  String get settingsOpenToWorkHint => 'Показывается в публичном профиле — клиенты и владельцы портов увидят, что вы берёте новую работу.';

  @override
  String get settingsPasswordHintNever => 'Используйте надёжный пароль, который нигде больше не применяете.';

  @override
  String settingsPasswordChangedAgo(String ago) {
    return 'Последнее изменение: $ago.';
  }

  @override
  String get settingsCurrentPassword => 'Текущий пароль';

  @override
  String get settingsOtherDevicesSignedOut => 'Другие устройства выйдут из аккаунта.';

  @override
  String get settingsPasswordChanged => 'Пароль изменён. Другие устройства вышли из аккаунта.';

  @override
  String get settingsEnabled => 'Включено';

  @override
  String get settingsConnected => 'Подключено';

  @override
  String get settingsSetUp => 'Настроить';

  @override
  String get settingsDisable => 'Отключить';

  @override
  String get settingsChange => 'Изменить';

  @override
  String get settingsConnect => 'Подключить';

  @override
  String get settingsDisconnect => 'Отключить';

  @override
  String get settingsConfirm => 'Подтвердить';

  @override
  String get settingsTotpOnHint => 'Включено — при входе запрашивается код из приложения.';

  @override
  String get settingsTotpOffHint => 'Коды из Google Authenticator, 1Password, Aegis…';

  @override
  String get settingsTotpSetupTitle => 'Настройка приложения-аутентификатора';

  @override
  String get settingsTotpDisableTitle => 'Отключить приложение-аутентификатор?';

  @override
  String get settingsTotpScan => 'Отсканируйте QR-код приложением-аутентификатором, затем введите показанный 6-значный код.';

  @override
  String get settingsOpenAuthenticator => 'Открыть приложение-аутентификатор';

  @override
  String get settingsManualKey => 'Не получается? Введите этот ключ вручную';

  @override
  String get settingsKeyCopied => 'Ключ скопирован';

  @override
  String get settingsAppCode => 'Код из приложения';

  @override
  String get settingsConfirmPassword => 'Подтвердите пароль';

  @override
  String get settingsTurnOn => 'Включить';

  @override
  String get settingsTotpOff => 'Приложение-аутентификатор отключено.';

  @override
  String get settingsRecoveryTitle => 'Сохраните резервные коды';

  @override
  String get settingsRecoveryHint =>
      'Каждый код работает один раз. Храните их в надёжном месте: если вы забудете пароль, один код сбросит его и отключит аутентификатор.';

  @override
  String get settingsCodesCopied => 'Коды скопированы';

  @override
  String get settingsSavedThem => 'Я сохранил(а)';

  @override
  String get settingsPhoneTelegram => 'Телефон и Telegram';

  @override
  String settingsPhoneOnHint(String phone) {
    return '$phone — вход по этому номеру; коды и сброс пароля приходят в Telegram.';
  }

  @override
  String get settingsPhoneOffHint => 'Привяжите телефон через наш Telegram-бот, чтобы входить по нему и сбрасывать пароль.';

  @override
  String get settingsLinkPhoneTitle => 'Привязать номер телефона';

  @override
  String get settingsPhoneNumber => 'Номер телефона';

  @override
  String settingsPhoneCodeWaiting(String phone) {
    return 'Если $phone подтверждён в нашем Telegram-боте, код уже ждёт вас в этом Telegram.';
  }

  @override
  String get settingsBotStep => 'Нет кода? Подтвердите номер в боте: откройте его и нажмите «Отправить номер», затем отправьте код ещё раз.';

  @override
  String get settingsOpenBot => 'Открыть Telegram-бот';

  @override
  String get settingsChangeNumber => 'Сменить номер';

  @override
  String settingsResendIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Отправить снова через $seconds секунды',
      many: 'Отправить снова через $seconds секунд',
      few: 'Отправить снова через $seconds секунды',
      one: 'Отправить снова через $seconds секунду',
    );
    return '$_temp0';
  }

  @override
  String get settingsPhoneLinked => 'Телефон и Telegram подключены.';

  @override
  String get settingsPhoneUnlinked => 'Телефон и Telegram отключены.';

  @override
  String get settingsUnlinkPhoneTitle => 'Отключить телефон и Telegram?';

  @override
  String get settingsUnlinkPhoneHint => 'Вы не сможете входить по этому номеру, а коды входа и сброс пароля перестанут приходить в Telegram.';

  @override
  String get settingsProofConfirmWith => 'Подтвердите, что это вы, через';

  @override
  String get settingsProofTelegramOption => 'Текущий Telegram';

  @override
  String get settingsProofTelegramLabel => 'Код из текущего Telegram';

  @override
  String get settingsProofTelegramHint => 'Мы отправили его в Telegram, привязанный к этому аккаунту.';

  @override
  String get settingsProofTotpHint => 'Откройте приложение-аутентификатор и введите 6-значный код.';

  @override
  String get settingsProofSessionOption => 'Я потерял(а) Telegram';

  @override
  String get settingsProofSessionHint => 'Код не нужен. Работает только на устройстве, где вход выполнен давно.';

  @override
  String get settingsSessions => 'Активные сеансы';

  @override
  String settingsSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вход выполнен на $count устройствах',
      many: 'Вход выполнен на $count устройствах',
      few: 'Вход выполнен на $count устройствах',
      one: 'Вход выполнен на $count устройстве',
    );
    return '$_temp0';
  }

  @override
  String settingsSessionTooNew(String date) {
    return 'В целях безопасности это устройство сможет завершать другие сеансы с $date. Выйти на этом устройстве можно всегда.';
  }

  @override
  String get settingsThisDevice => 'Это устройство';

  @override
  String get settingsThisDeviceName => 'это устройство';

  @override
  String get settingsUnknownDevice => 'Неизвестное устройство';

  @override
  String get settingsUnknownLocation => 'Неизвестное местоположение';

  @override
  String get settingsActiveNow => 'Активен сейчас';

  @override
  String get settingsSignOut => 'Выйти';

  @override
  String settingsSignOutDeviceTitle(String device) {
    return 'Завершить сеанс: $device?';
  }

  @override
  String get settingsSignOutDeviceMessage => 'На том устройстве потребуется войти снова.';

  @override
  String get settingsDeviceSignedOut => 'Выход с устройства выполнен.';

  @override
  String get settingsSignOutOthers => 'Выйти на других';

  @override
  String get settingsSignOutOthersTitle => 'Выйти на других устройствах?';

  @override
  String settingsSignOutOthersMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На $count других устройствах потребуется войти снова. Здесь вы останетесь в аккаунте.',
      many: 'На $count других устройствах потребуется войти снова. Здесь вы останетесь в аккаунте.',
      few: 'На $count других устройствах потребуется войти снова. Здесь вы останетесь в аккаунте.',
      one: 'На $count другом устройстве потребуется войти снова. Здесь вы останетесь в аккаунте.',
    );
    return '$_temp0';
  }

  @override
  String get settingsOthersSignedOut => 'Выход на других устройствах выполнен.';

  @override
  String get settingsSignOutEverywhere => 'Выйти везде';

  @override
  String get settingsSignOutEverywhereTitle => 'Выйти везде?';

  @override
  String get settingsSignOutEverywhereMessage => 'Выход будет выполнен на всех устройствах, включая это. Потребуется войти снова.';

  @override
  String get settingsActivity => 'Недавние входы';

  @override
  String get settingsNoActivity => 'Активности пока нет';

  @override
  String get settingsEventReset => 'Сброс пароля';

  @override
  String get settingsResultSuccess => 'Успешно';

  @override
  String get settingsResultFailed => 'Ошибка';

  @override
  String get settingsResultIncomplete => 'Не завершено';

  @override
  String get settingsUsernameChange => 'Изменить имя пользователя';

  @override
  String get settingsUsernameNew => 'Новое имя пользователя';

  @override
  String get settingsUsernameRule => 'Менять можно раз в месяц.';

  @override
  String get settingsUsernameWarning => 'Менять можно раз в месяц. Ссылки со старым именем перестанут работать.';

  @override
  String settingsUsernameNext(String date) {
    return 'Снова изменить можно $date.';
  }

  @override
  String get settingsUsernameVerified => 'В подтверждённых аккаунтах нельзя менять имя пользователя.';

  @override
  String get settingsUsernameChanged => 'Имя пользователя изменено.';

  @override
  String settingsUsernameConfirmTitle(String username) {
    return 'Изменить имя пользователя на @$username?';
  }

  @override
  String get settingsUsernameConfirmHint => 'В течение следующих 30 дней изменить его снова будет нельзя.';

  @override
  String get settingsDesktop => 'На этом компьютере';

  @override
  String get settingsDesktopAlerts => 'Показывать уведомления на экране';

  @override
  String get settingsDesktopAlertsHint => 'Новые сообщения, задачи и заявки. Открытый чат не беспокоит.';

  @override
  String get settingsDesktopTray => 'Продолжать работу после закрытия';

  @override
  String get settingsDesktopTrayHint => 'Окно закроется, значок возле часов останется.';

  @override
  String get settingsDesktopAutostart => 'Открывать при включении компьютера';

  @override
  String settingsDesktopVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get settingsDesktopTimer => 'Таймер поверх других окон';

  @override
  String get settingsDesktopTimerHint =>
      'Пока идёт ваш таймер, на экране остаются маленькие часы. Их можно перенести куда угодно и переключать задачи прямо из них.';

  @override
  String get taskScreenTitle => 'Мои задачи';

  @override
  String get taskScopeMine => 'Мои';

  @override
  String get taskEditTitle => 'Изменить задачу';

  @override
  String get taskCreate => 'Создать задачу';

  @override
  String get taskDone => 'Готово';

  @override
  String taskProgressHint(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(total, locale: localeName, other: '$total задачи', many: '$total задач', few: '$total задач', one: '$total задачи');
    return 'Выполнено $done из $_temp0';
  }

  @override
  String taskPriorityOf(String name) {
    return 'Приоритет: $name';
  }

  @override
  String taskLevelOf(String name) {
    return 'Уровень: $name';
  }

  @override
  String get taskTabActive => 'Активные';

  @override
  String get taskTabDoing => 'В работе';

  @override
  String get taskTabDone => 'Выполненные';

  @override
  String get taskAllPorts => 'Все порты';

  @override
  String taskFilterOverdue(String count) {
    return 'Просрочено · $count';
  }

  @override
  String get taskFilterHigh => 'Высокий приоритет';

  @override
  String get taskClearFilters => 'Сбросить фильтры';

  @override
  String get taskQuickAddHint => 'Добавьте задачу… нажмите Enter';

  @override
  String taskAdded(String key) {
    return 'Добавлено: $key';
  }

  @override
  String taskDragToReorder(String key) {
    return 'Переместить $key: перетащите';
  }

  @override
  String get taskEmptyTitle => 'Здесь пусто';

  @override
  String get taskEmptyFiltered => 'Нет задач по этим фильтрам.';

  @override
  String get taskEmptyCalm => 'Здесь нет задач. Наслаждайтесь покоем.';

  @override
  String get taskEmptyTeam => 'Здесь появятся задачи портов, которыми вы владеете или управляете.';

  @override
  String get taskEmptyMine => 'Здесь появятся задачи, назначенные вам в ваших портах.';

  @override
  String get taskUpdated => 'Обновлено';

  @override
  String get taskUnassigned => 'Не назначено';

  @override
  String get taskFieldLevel => 'Уровень';

  @override
  String get taskFieldAssignees => 'Исполнители';

  @override
  String get taskFieldPlace => 'Куда добавить';

  @override
  String get taskTitleHint => 'например, добавить кнопку повтора для неудачных платежей';

  @override
  String get taskDescriptionHint => 'Детали, ссылки, критерии приёмки…';

  @override
  String get taskPlaceBoardHint => 'Сразу на доске';

  @override
  String get taskPlaceBacklogHint => 'Запланировать на потом';

  @override
  String get taskNoPorts => 'Портов пока нет';

  @override
  String get taskNoPortsHint => 'Задачи находятся в портах, которыми вы владеете или управляете. Сначала создайте порт.';

  @override
  String taskDeleteTitle(String key) {
    return 'Удалить $key?';
  }

  @override
  String get taskDeleteMessage => 'Задача будет удалена из порта для всей команды. Это действие нельзя отменить.';

  @override
  String get taskDeleted => 'Задача удалена';

  @override
  String get taskPortClosedNote => 'Этот порт закрыт, поэтому его задачи доступны только для чтения.';

  @override
  String get taskReadOnlyNote => 'Изменять эту задачу могут только владелец порта, администратор или исполнитель.';

  @override
  String get taskResume => 'Продолжить';

  @override
  String get taskPause => 'Пауза';

  @override
  String get taskReopen => 'Открыть снова';

  @override
  String get taskYourTimer => 'Ваш таймер';

  @override
  String get taskTimeSpent => 'Затраченное время';

  @override
  String taskTotalSpent(String time) {
    return 'Всего $time';
  }

  @override
  String get taskNoTimeTracked => 'Время пока не учтено.';

  @override
  String get taskTimerDoneHint => 'Эта задача выполнена. Откройте её снова, чтобы учитывать время.';

  @override
  String get taskTimerReviewHint => 'Эта задача на проверке. Время снова можно учитывать, когда она вернётся в работу.';

  @override
  String taskSpentMinutes(String minutes) {
    return '$minutes мин';
  }

  @override
  String taskSpentHours(String hours) {
    return '$hours ч';
  }

  @override
  String taskBoardSummary(String done, String open) {
    return 'Открыто: $open · Готово: $done';
  }

  @override
  String taskBacklogSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count открытые задачи ещё не в «Задачах»',
      many: '$count открытых задач ещё не в «Задачах»',
      few: '$count открытые задачи ещё не в «Задачах»',
      one: '$count открытая задача ещё не в «Задачах»',
    );
    return '$_temp0';
  }

  @override
  String get taskBacklogPlanHint => 'что перейдёт в «Задачи», планируют владелец порта и администраторы';

  @override
  String get taskBacklogEmpty => 'Бэклог пуст. Все задачи в разделе «Задачи».';

  @override
  String get taskMoveTo => 'Переместить…';

  @override
  String get taskMoveToBoard => 'Переместить в «Задачи»';

  @override
  String taskMovedToBoard(String key) {
    return '$key перемещена в «Задачи»';
  }

  @override
  String get taskEmptyTodo => 'Задач нет. Перенесите их из бэклога или добавьте новую.';

  @override
  String get taskEmptyProgress => 'В работе ничего нет.';

  @override
  String get taskEmptyReview => 'Ничего не ждёт проверки.';

  @override
  String get taskEmptyDone => 'Пока ничего не выполнено.';

  @override
  String get taskPeriodWeek => 'Эта неделя';

  @override
  String get taskPeriodMonth => 'Этот месяц';

  @override
  String get taskPeriodAll => 'Всё время';

  @override
  String get taskPeriodTodayHint => 'С полуночи';

  @override
  String get taskPeriodWeekHint => 'С понедельника';

  @override
  String get taskPeriodMonthHint => 'С 1-го числа';

  @override
  String get taskPeriodAllHint => 'С начала порта';

  @override
  String get taskTimersMember => 'Участник';

  @override
  String get taskTimersEveryone => 'Все';

  @override
  String get taskTimersOnlyYours => 'Здесь показано только ваше время';

  @override
  String get taskTimersTracked => 'Учтённое время';

  @override
  String get taskTimersRunning => 'Сейчас работают';

  @override
  String taskTimersRunningHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'таймера запущено',
      many: 'таймеров запущено',
      few: 'таймера запущено',
      one: 'таймер запущен',
    );
    return '$_temp0';
  }

  @override
  String get taskTimersNobody => 'Никто не ведёт учёт';

  @override
  String taskTimersTasksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'задачи со временем',
      many: 'задач со временем',
      few: 'задачи со временем',
      one: 'задача со временем',
    );
    return '$_temp0';
  }

  @override
  String get taskTimersPeople => 'Люди';

  @override
  String get taskTimersPeopleHint => 'учитывали время';

  @override
  String get taskTimersEntries => 'Записи';

  @override
  String get taskTimersEntriesHint => 'отрезки работы';

  @override
  String get taskTimersLive => 'В реальном времени, обновляется каждую секунду';

  @override
  String get taskTimersNoneRunning => 'Таймеры не запущены. Откройте задачу и нажмите «Начать», чтобы учитывать время.';

  @override
  String get taskTimersByMember => 'По участникам';

  @override
  String get taskTimersByTask => 'По задачам';

  @override
  String get taskTimersNothing => 'За этот период время не учтено.';

  @override
  String get taskTimersLog => 'Журнал времени';

  @override
  String get taskTimersLogHint => 'Каждый запуск и пауза, сначала новые';

  @override
  String get taskTimersLogEmpty => 'Время пока не учтено';

  @override
  String get taskTimersLogEmptyHint => 'Откройте задачу на доске и нажмите «Начать». Здесь появится каждый отрезок работы.';

  @override
  String get taskTimersNow => 'сейчас';

  @override
  String get commonHigh => 'Высокий';

  @override
  String get commonMedium => 'Средний';

  @override
  String get commonLow => 'Низкий';

  @override
  String get taskLevelEasy => 'Лёгкий';

  @override
  String get taskLevelNormal => 'Обычный';

  @override
  String get taskLevelHard => 'Сложный';

  @override
  String get taskTypeStory => 'История';

  @override
  String get commonTask => 'Задача';

  @override
  String get taskTypeBug => 'Баг';

  @override
  String get taskFilters => 'Фильтры';

  @override
  String get taskViewTable => 'Таблица';

  @override
  String get taskViewBoard => 'Доска';

  @override
  String get taskTimerRunning => 'Ваш таймер идёт';

  @override
  String get taskTimerLong => 'Ваш таймер всё ещё идёт — поставьте на паузу, если закончили работу';

  @override
  String get taskTeamWorking => 'Команда сейчас работает';

  @override
  String get taskSortByPriority => 'Сортировать по приоритету';

  @override
  String get taskSortConfirmTitle => 'Сортировать по приоритету?';

  @override
  String get taskSortConfirmText =>
      'Задачи в этом списке встанут в порядке Высокий → Средний → Низкий. Ваш ручной порядок будет заменён — потом их снова можно перетаскивать.';

  @override
  String get taskSort => 'Сортировать';

  @override
  String get taskSorted => 'Отсортировано по приоритету';

  @override
  String taskSpentYears(String years) {
    return '$years г.';
  }

  @override
  String taskSpentMonths(String months) {
    return '$months мес';
  }

  @override
  String taskSpentDays(String days) {
    return '$days д';
  }

  @override
  String taskSpentSeconds(String seconds) {
    return '$seconds с';
  }

  @override
  String get taskByStatus => 'По статусу';

  @override
  String get taskByPriority => 'По приоритету';

  @override
  String get taskByPort => 'По портам';

  @override
  String get taskSelectHint => 'Выберите задачу, чтобы увидеть подробности.';

  @override
  String get taskByPerson => 'По людям';

  @override
  String taskPersonStat(String open, String percent) {
    return 'Открыто: $open · Готово на $percent%';
  }

  @override
  String get taskBoardNoPorts => 'На доске показаны открытые порты, где вы владелец или администратор.';

  @override
  String get taskAddImages => 'Добавить изображения';

  @override
  String taskImageNumber(String number) {
    return 'Изображение $number';
  }

  @override
  String taskImagesHint(String count) {
    return 'До $count изображений.';
  }

  @override
  String taskImagesLimit(String count) {
    return 'К задаче можно прикрепить до $count изображений.';
  }

  @override
  String taskCreatedImagesFailed(String key, String reason) {
    return '$key создана, но некоторые изображения не загрузились: $reason';
  }

  @override
  String taskSavedImagesFailed(String reason) {
    return 'Сохранено, но некоторые изображения не обновились: $reason';
  }

  @override
  String get taskImagesOnly => 'Прикреплять можно только изображения — другие файлы загружайте в «Документы».';

  @override
  String get timerPanelPaused => 'На паузе';

  @override
  String get timerPanelMyTasks => 'Мои задачи';

  @override
  String get timerPanelNoTasks => 'Других открытых задач нет';

  @override
  String get timerPanelOpen => 'Открыть задачу';
}
