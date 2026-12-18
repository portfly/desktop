// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get signIn => 'Anmelden';

  @override
  String get signUp => 'Konto erstellen';

  @override
  String get logOut => 'Abmelden';

  @override
  String get logOutConfirm => 'Auf diesem Gerät von Portfly abmelden?';

  @override
  String get loginWelcome => 'Willkommen zurück';

  @override
  String get loginHint => 'Melden Sie sich mit Benutzername oder Telefonnummer an';

  @override
  String get loginField => 'Benutzername oder Telefon';

  @override
  String get password => 'Passwort';

  @override
  String get passwordRepeat => 'Passwort wiederholen';

  @override
  String get passwordsDiffer => 'Passwörter stimmen nicht überein';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get noAccount => 'Neu bei Portfly?';

  @override
  String get haveAccount => 'Sie haben bereits ein Konto?';

  @override
  String get verifyTitle => 'Bestätigen Sie, dass Sie es sind';

  @override
  String get methodTelegram => 'Telegram';

  @override
  String get methodTotp => 'Authenticator-App';

  @override
  String get verifyTelegramHint => 'Geben Sie den Code ein, den wir an Ihr Telegram gesendet haben';

  @override
  String get verifyTotpHint => 'Geben Sie den Code aus Ihrer Authenticator-App ein';

  @override
  String get code => 'Code';

  @override
  String get resendCode => 'Code erneut senden';

  @override
  String get codeSent => 'Code gesendet';

  @override
  String get useAnotherLogin => 'Anderes Konto verwenden';

  @override
  String get signupTitle => 'Portfly beitreten';

  @override
  String get signupHint => 'Finden Sie Arbeit, bauen Sie ein Team auf und zeigen Sie Ihr Portfolio';

  @override
  String get firstName => 'Vorname';

  @override
  String get lastName => 'Nachname';

  @override
  String get resetTitle => 'Passwort zurücksetzen';

  @override
  String get resetHint => 'Wir senden einen Code an das mit Ihrem Konto verknüpfte Telegram';

  @override
  String get resetCodeHint =>
      'Gib den Code aus Telegram ein. Wenn du eine Authenticator-App nutzt, gib stattdessen einen Wiederherstellungscode ein: Die App wird deaktiviert.';

  @override
  String get sendCode => 'Code senden';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get authenticatorCode => 'Authenticator-Code';

  @override
  String get changePassword => 'Passwort ändern';

  @override
  String get passwordChanged => 'Passwort geändert. Sie können sich jetzt anmelden.';

  @override
  String get errGeneric => 'Etwas ist schiefgelaufen. Bitte versuchen Sie es erneut.';

  @override
  String get errNetwork => 'Keine Verbindung zum Server. Prüfen Sie Ihr Internet.';

  @override
  String get errUnauthorized => 'Ihre Sitzung ist abgelaufen. Bitte melden Sie sich erneut an.';

  @override
  String get errForbidden => 'Sie haben darauf keinen Zugriff.';

  @override
  String get errNotFound => 'Nicht gefunden.';

  @override
  String get errTooManyRequests => 'Zu viele Anfragen. Bitte warten Sie einen Moment.';

  @override
  String get errServer => 'Der Server hat Probleme. Bitte versuchen Sie es bald erneut.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get save => 'Speichern';

  @override
  String get saved => 'Gespeichert';

  @override
  String get delete => 'Löschen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get back => 'Zurück';

  @override
  String get next => 'Weiter';

  @override
  String get search => 'Suchen';

  @override
  String get loading => 'Wird geladen…';

  @override
  String get showMore => 'Mehr anzeigen';

  @override
  String get language => 'Sprache';

  @override
  String get minimize => 'Minimieren';

  @override
  String get maximize => 'Maximieren';

  @override
  String get restoreDown => 'Verkleinern';

  @override
  String get navPorts => 'Ports';

  @override
  String get navTasks => 'Aufgaben';

  @override
  String get navMessages => 'Nachrichten';

  @override
  String get navNotifications => 'Benachrichtigungen';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get navProfile => 'Profil';

  @override
  String get justNow => 'gerade eben';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $count Minuten', one: 'vor 1 Minute');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $count Stunden', one: 'vor 1 Stunde');
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $count Tagen', one: 'vor 1 Tag');
    return '$_temp0';
  }

  @override
  String get phoneRequiredTitle => 'Telefon verifizieren';

  @override
  String get phoneRequiredAction => 'Sicherheitseinstellungen öffnen';

  @override
  String get dateClear => 'Löschen';

  @override
  String get dateToday => 'Heute';

  @override
  String get datePreviousMonth => 'Vorheriger Monat';

  @override
  String get dateNextMonth => 'Nächster Monat';

  @override
  String get commonUsername => 'Benutzername';

  @override
  String get commonAgreedAmount => 'Vereinbarter Betrag';

  @override
  String get commonPaymentVerified => 'Zahlung verifiziert';

  @override
  String commonMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Mitglieder', one: '$count Mitglied');
    return '$_temp0';
  }

  @override
  String commonDueDate(String date) {
    return 'Fällig am $date';
  }

  @override
  String get commonOpenPort => 'Port öffnen';

  @override
  String get commonRequestToJoin => 'Beitritt anfragen';

  @override
  String get commonRole => 'Rolle';

  @override
  String get commonEGFrontendEngineer => 'z. B. Frontend-Entwickler';

  @override
  String get commonMessage => 'Nachricht';

  @override
  String get commonWhyYouAreA => 'Warum Sie gut passen: Erfahrung, Verfügbarkeit, Links';

  @override
  String get commonNoPhoneEMail => 'Keine Telefonnummer, E-Mail oder Telegram. Nach der Aufnahme sprechen Sie im Port-Chat.';

  @override
  String commonPortPricePrice(String price) {
    return 'Port-Preis: $price';
  }

  @override
  String get commonDeliveryTime => 'Lieferzeit';

  @override
  String get commonDaysEG14 => 'Tage, z. B. 14';

  @override
  String get commonSendRequest => 'Anfrage senden';

  @override
  String get commonAll => 'Alle';

  @override
  String get commonOpenToWork => 'Offen für Aufträge';

  @override
  String get commonPort => 'Port';

  @override
  String get commonPriority => 'Priorität';

  @override
  String get commonStatus => 'Status';

  @override
  String get commonToDo => 'Zu erledigen';

  @override
  String get commonInProgress => 'In Bearbeitung';

  @override
  String get commonDone => 'Erledigt';

  @override
  String get commonAddToCandidates => 'Zu Kandidaten hinzufügen';

  @override
  String get commonAccept => 'Annehmen';

  @override
  String get commonDecline => 'Ablehnen';

  @override
  String get commonCopy => 'Kopieren';

  @override
  String get commonManage => 'Verwalten';

  @override
  String get commonYesterday => 'Gestern';

  @override
  String get commonMembers => 'Mitglieder';

  @override
  String get commonOwner => 'Inhaber';

  @override
  String get commonMember => 'Mitglied';

  @override
  String get commonNoDescriptionYet => 'Noch keine Beschreibung.';

  @override
  String get commonCompleted => 'Abgeschlossen';

  @override
  String get commonAll2 => 'Alle';

  @override
  String get commonNotSet => 'Nicht festgelegt';

  @override
  String get commonUpload => 'Hochladen';

  @override
  String get commonOverview => 'Übersicht';

  @override
  String get commonAnalytics => 'Statistiken';

  @override
  String get commonType => 'Typ';

  @override
  String get commonImage => 'Bild';

  @override
  String get commonTitle => 'Titel';

  @override
  String get commonDescription => 'Beschreibung';

  @override
  String get commonDocument => 'Dokument';

  @override
  String commonPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Personen', one: '$count Person');
    return '$_temp0';
  }

  @override
  String get commonTrafficSources => 'Traffic-Quellen';

  @override
  String get commonNewPort => 'Neuer Port';

  @override
  String get commonInReview => 'In Prüfung';

  @override
  String commonDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Tage', one: '$count Tag');
    return '$_temp0';
  }

  @override
  String get commonDueDate2 => 'Fälligkeitsdatum';

  @override
  String get commonNoDueDate => 'Kein Fälligkeitsdatum';

  @override
  String get commonTeam => 'Team';

  @override
  String get commonProgress => 'Fortschritt';

  @override
  String get commonYou => 'Sie';

  @override
  String get commonInviteMember => 'Mitglied einladen';

  @override
  String get commonStart => 'Starten';

  @override
  String commonDeleteName(String name) {
    return '$name löschen?';
  }

  @override
  String get commonCloseAndPayOut => 'Schließen und auszahlen';

  @override
  String get commonSignIn => 'Anmeldung';

  @override
  String get commonNewTask => 'Neue Aufgabe';

  @override
  String get commonBacklog => 'Backlog';

  @override
  String get lightTheme => 'Helles Design';

  @override
  String get darkTheme => 'Dunkles Design';

  @override
  String get fullScreen => 'Vollbild';

  @override
  String get exitFullScreen => 'Vollbild beenden';

  @override
  String get portfolioBadgeVerified => 'Mit Dokumenten verifiziert';

  @override
  String get portfolioBadgePremium => 'Premium-Mitglied';

  @override
  String get homePlanPremium => 'Premium';

  @override
  String homePremiumUntil(String date) {
    return 'Aktiv bis $date';
  }

  @override
  String confirmSolve(String problem) {
    return 'Zum Bestätigen lösen: $problem';
  }

  @override
  String get confirmAnswer => 'Antwort';

  @override
  String get trayOpen => 'Portfly öffnen';

  @override
  String get trayQuit => 'Beenden';

  @override
  String get desktopStillRunning => 'Portfly läuft weiter';

  @override
  String get desktopStillRunningHint => 'Neue Nachrichten erscheinen hier. Zum vollständigen Beenden das Symbol neben der Uhr verwenden.';

  @override
  String updateAvailable(String version) {
    return 'Portfly $version ist verfügbar';
  }

  @override
  String updateInstall(String version) {
    return '$version installieren';
  }

  @override
  String updateDownloading(String percent) {
    return 'Wird heruntergeladen $percent%';
  }

  @override
  String get updateInstalling => 'Wird installiert…';

  @override
  String get updateDownloadingPlain => 'Wird heruntergeladen…';

  @override
  String get updateFailed => 'Das Update konnte nicht installiert werden. Versuche es erneut oder lade es von portfly.me/download herunter.';

  @override
  String get chatSearchHint => 'Ports und Mitglieder suchen';

  @override
  String get chatNoConversations => 'Noch keine Unterhaltungen.';

  @override
  String chatNoMatches(String query) {
    return 'Keine Unterhaltungen passen zu „$query“.';
  }

  @override
  String get chatNoConversationsTitle => 'Noch keine Unterhaltungen';

  @override
  String get chatNoConversationsHint => 'Jeder Port hat einen Team-Chat. Erstellen Sie einen Port oder treten Sie einem bei, um mit dem Team zu sprechen.';

  @override
  String get chatPickTitle => 'Unterhaltung auswählen';

  @override
  String get chatPickHint => 'Wählen Sie in der Liste einen Port, um seinen Chat zu öffnen.';

  @override
  String get chatCompleted => 'Abgeschlossen';

  @override
  String get chatNoMessagesYet => 'Noch keine Nachrichten';

  @override
  String get chatDeletedUser => 'Gelöschter Benutzer';

  @override
  String get chatPhoto => 'Foto';

  @override
  String chatPhotoFrom(String name) {
    return 'Foto von $name';
  }

  @override
  String get chatPhotoFromYou => 'Foto von Ihnen';

  @override
  String get chatImageFailed => 'Das Bild konnte nicht geladen werden.';

  @override
  String get chatEdited => 'bearbeitet';

  @override
  String get chatEditing => 'Nachricht wird bearbeitet';

  @override
  String get chatReply => 'Antworten';

  @override
  String chatReplyingTo(String name) {
    return 'Antwort an $name';
  }

  @override
  String get chatCancelReply => 'Antwort abbrechen';

  @override
  String get chatWriteHint => 'Nachricht schreiben…';

  @override
  String get chatSend => 'Senden';

  @override
  String get chatAttachImage => 'Bild anhängen';

  @override
  String get chatRemoveImage => 'Bild entfernen';

  @override
  String get chatImages => 'Bilder';

  @override
  String get chatLoadOlder => 'Ältere Nachrichten laden';

  @override
  String get chatNoMessages => 'Keine Nachrichten.';

  @override
  String get chatSayHello => 'Noch keine Nachrichten. Sagen Sie Hallo!';

  @override
  String get chatClosedNote => 'Dieser Port ist geschlossen. Der Chatverlauf ist schreibgeschützt.';

  @override
  String get chatDeleteTitle => 'Diese Nachricht löschen?';

  @override
  String get chatDeleteMessage => 'Die Nachricht wird für alle im Port entfernt.';

  @override
  String get chatMessageDeleted => 'Nachricht gelöscht';

  @override
  String get chatTaskNoAccess => 'Diese Aufgabe ist Ihnen nicht zugewiesen. Nur der Port-Inhaber, Admins und die zugewiesenen Personen können sie öffnen.';

  @override
  String chatMemberYou(String name) {
    return '$name (Sie)';
  }

  @override
  String chatPortDue(String date) {
    return 'Fällig am $date';
  }

  @override
  String get chatOpenInPort => 'Im Port öffnen';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ungelesene Nachrichten', one: '$count ungelesene Nachricht');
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
  String get chatAttach => 'Anhängen';

  @override
  String get chatAttachFile => 'Datei anhängen';

  @override
  String get chatPaste => 'Aus Zwischenablage einfügen';

  @override
  String get chatCopied => 'Kopiert';

  @override
  String get chatCopyFailed => 'Kopieren fehlgeschlagen';

  @override
  String get chatCopyText => 'Text kopieren';

  @override
  String get chatCopyImage => 'Bild kopieren';

  @override
  String chatCopyFile(String name) {
    return '$name kopieren';
  }

  @override
  String get notifUnread => 'Ungelesen';

  @override
  String get notifMarkAllRead => 'Alle als gelesen markieren';

  @override
  String get notifShowOlder => 'Ältere anzeigen';

  @override
  String get notifCaughtUp => 'Sie sind auf dem Laufenden';

  @override
  String get notifCaughtUpHint => 'Keine ungelesenen Benachrichtigungen.';

  @override
  String get notifEmpty => 'Noch keine Benachrichtigungen';

  @override
  String get notifEmptyHint => 'Einladungen, Anfragen, Angebote und Aufgaben-Updates erscheinen hier.';

  @override
  String get portsSearchHint => 'Ports suchen';

  @override
  String get portsRoleOwner => 'Eigene';

  @override
  String get portsRoleMember => 'Beigetreten';

  @override
  String get portsEmptyTitle => 'Keine Ports hier';

  @override
  String get portsEmptyHint => 'Versuchen Sie einen anderen Filter oder erstellen Sie einen neuen Port.';

  @override
  String get portStatusTrack => 'Im Plan';

  @override
  String get portStatusRisk => 'Gefährdet';

  @override
  String get portVisibilityPublic => 'Öffentlich';

  @override
  String get portVisibilityLink => 'Link';

  @override
  String get portVisibilityPrivate => 'Privat';

  @override
  String get portVisibilityPublicHint => 'In „Entdecken“ gelistet, jeder kann Beitritt anfragen';

  @override
  String get portVisibilityLinkHint => 'Nicht gelistet; jeder mit dem Link kann ansehen und anfragen';

  @override
  String get portVisibilityPrivateHint => 'Nur Ihr Team';

  @override
  String get portRoleAdmin => 'Admin';

  @override
  String portOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count offene Aufgaben', one: '$count offene Aufgabe');
    return '$_temp0';
  }

  @override
  String get portNoOpenTasks => 'Keine offenen Aufgaben';

  @override
  String get portCreateAction => 'Port erstellen';

  @override
  String get portName => 'Name';

  @override
  String get portNameHint => 'z. B. Redesign der Mobile-App';

  @override
  String portPriceLabel(String currency) {
    return 'Preis, $currency';
  }

  @override
  String get portPriceHint => 'z. B. 1500';

  @override
  String get portOptional => 'Optional';

  @override
  String get portDescriptionHint => 'Ziel, Umfang, Links…';

  @override
  String get portVisibility => 'Sichtbarkeit';

  @override
  String get portChat => 'Port-Chat';

  @override
  String get portTabTimers => 'Timer';

  @override
  String get portTabHiring => 'Recruiting';

  @override
  String get portTabDocuments => 'Dokumente';

  @override
  String portOwnerLine(String name) {
    return 'Inhaber: $name';
  }

  @override
  String get portClosedNote => 'Dieser Port ist geschlossen. Sein Verlauf bleibt schreibgeschützt.';

  @override
  String get portAbout => 'Über diesen Port';

  @override
  String get portPrice => 'Preis';

  @override
  String get portNoFixedPrice => 'Kein Festpreis';

  @override
  String get portHiringOpen => 'Offen';

  @override
  String get portHiringPaused => 'Pausiert';

  @override
  String get portHiringPausedButton => 'Recruiting ist pausiert';

  @override
  String get portOpenRoles => 'Offene Rollen';

  @override
  String get portAnyRole => 'Jede Rolle. Sagen Sie dem Inhaber, wie Sie helfen können.';

  @override
  String get portMyStatusRequest => 'Anfrage gesendet, wartet auf den Inhaber';

  @override
  String get portMyStatusCandidate => 'Sie stehen auf der Kandidatenliste';

  @override
  String get portMyStatusRejected => 'Ihre Anfrage wurde abgelehnt';

  @override
  String get portMyStatusInvited => 'Sie sind zu diesem Port eingeladen';

  @override
  String get portInvitationAccepted => 'Sie sind dem Port beigetreten';

  @override
  String get portViewOffer => 'Angebot ansehen';

  @override
  String get portRequestSent => 'Anfrage gesendet';

  @override
  String get portJoinTitle => 'Beitritt anfragen';

  @override
  String portJoinHint(String name) {
    return 'Der Inhaber von $name prüft Ihre Anfrage.';
  }

  @override
  String portJoinPrice(String currency) {
    return 'Ihr Preis, $currency';
  }

  @override
  String get portStatProgressHint => 'Gewichtet nach Schwierigkeit der Aufgaben';

  @override
  String get portStatOpen => 'Offene Aufgaben';

  @override
  String portStatOpenHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count im Backlog', one: '$count im Backlog', zero: 'Keine im Backlog');
    return '$_temp0';
  }

  @override
  String get portStatReview => 'Wartet auf Prüfung';

  @override
  String get portStatNothingWaiting => 'Nichts wartet';

  @override
  String get portPaid => 'Bezahlt';

  @override
  String portPaidOf(String paid, String total) {
    return '$paid von $total';
  }

  @override
  String get portUpdated => 'Aktualisiert';

  @override
  String get portView => 'Ansehen';

  @override
  String get portOpenTasksAction => 'Aufgaben öffnen';

  @override
  String get portOnlyOwnerManages => 'nur der Inhaber kann Mitglieder hinzufügen oder entfernen';

  @override
  String get portInviteHint => 'Die Person erhält eine Benachrichtigung und tritt nach der Annahme bei.';

  @override
  String get portInviteSend => 'Einladung senden';

  @override
  String portInviteSent(String name) {
    return 'Einladung an $name gesendet';
  }

  @override
  String get portUsernameHint => 'z. B. omar_haddad';

  @override
  String get portMemberTitle => 'Titel';

  @override
  String portAgreed(String amount) {
    return 'vereinbart $amount';
  }

  @override
  String get portLockedUntilClose => 'gesperrt bis zum Abschluss des Ports';

  @override
  String portAdminOn(String name) {
    return '$name ist jetzt Admin';
  }

  @override
  String portAdminOff(String name) {
    return '$name ist kein Admin mehr';
  }

  @override
  String get portRemove => 'Entfernen';

  @override
  String portRemoveTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get portRemoveMessage => 'Die Person verliert den Zugriff auf diesen Port.';

  @override
  String portRemoved(String name) {
    return '$name entfernt';
  }

  @override
  String get portPendingInvites => 'Offene Einladungen';

  @override
  String portInvitedAgo(String time) {
    return 'eingeladen $time';
  }

  @override
  String get portWaiting => 'Wartet';

  @override
  String get portKeep => 'Behalten';

  @override
  String get portInviteCancel => 'Einladung zurückziehen';

  @override
  String portInviteCancelTitle(String name) {
    return 'Einladung für $name zurückziehen?';
  }

  @override
  String get portInviteCancelMessage => 'Die Einladung wird ungültig. Sie können die Person später erneut einladen.';

  @override
  String get portInviteCancelled => 'Einladung zurückgezogen';

  @override
  String get portStageRequested => 'Angefragt';

  @override
  String get portStageCandidates => 'Kandidaten';

  @override
  String get portStageAccepted => 'Aufgenommen';

  @override
  String get portStageRejected => 'Abgelehnt';

  @override
  String get portStageRequestedEmpty => 'Keine neuen Anfragen.';

  @override
  String get portStageCandidatesEmpty => 'Noch keine Kandidaten. Fügen Sie Personen aus „Angefragt“ hinzu.';

  @override
  String get portStageAcceptedEmpty => 'Noch niemand aufgenommen.';

  @override
  String get portStageRejectedEmpty => 'Keine abgelehnten Anfragen.';

  @override
  String get portHiringStateClosed => 'Dieser Port ist geschlossen, das Recruiting ist beendet';

  @override
  String get portHiringStateOpen => 'Recruiting ist offen, Personen können Beitritt anfragen';

  @override
  String get portHiringStatePaused => 'Recruiting ist pausiert, keine neuen Anfragen';

  @override
  String get portPause => 'Pausieren';

  @override
  String get portPauseTitle => 'Recruiting pausieren?';

  @override
  String get portPauseMessage => 'Niemand kann neue Anfragen senden. Aktuelle Anfragen bleiben hier.';

  @override
  String get portPauseConfirm => 'Recruiting pausieren';

  @override
  String get portHiringStartedToast => 'Recruiting gestartet';

  @override
  String get portHiringPausedToast => 'Recruiting pausiert';

  @override
  String get portApplicant => 'Bewerber';

  @override
  String portRequestedOn(String date) {
    return 'Angefragt am $date';
  }

  @override
  String portAsked(String amount) {
    return 'Gefordert: $amount';
  }

  @override
  String portOfferBadge(String amount) {
    return 'Angebot $amount, wartet';
  }

  @override
  String get portReject => 'Ablehnen';

  @override
  String portRejectTitle(String name) {
    return '$name ablehnen?';
  }

  @override
  String get portRejectMessage => 'Die Anfrage wird zu „Abgelehnt“ verschoben.';

  @override
  String portRejected(String name) {
    return '$name abgelehnt';
  }

  @override
  String get portReconsiderConfirm => 'Erneut prüfen';

  @override
  String portReconsiderTitle(String name) {
    return '$name erneut prüfen?';
  }

  @override
  String get portReconsiderMessage => 'Die Anfrage geht zurück zu „Angefragt“.';

  @override
  String portMovedToRequested(String name) {
    return '$name nach „Angefragt“ verschoben';
  }

  @override
  String portCandidateTitle(String name) {
    return '$name zu Kandidaten hinzufügen?';
  }

  @override
  String portCandidateMessage(String role) {
    return 'Beworben als $role.';
  }

  @override
  String portCandidateMessageOffer(String role) {
    return 'Beworben als $role. Danach können Sie ein Angebot senden.';
  }

  @override
  String portAddedCandidate(String name) {
    return '$name zu Kandidaten hinzugefügt';
  }

  @override
  String portAcceptTitle(String name) {
    return '$name aufnehmen?';
  }

  @override
  String portAcceptMessage(String name, String port, String role) {
    return '$name tritt $port als $role bei.';
  }

  @override
  String portJoinedPort(String name, String port) {
    return '$name ist $port beigetreten';
  }

  @override
  String get portJoinedBadge => 'Dem Port beigetreten';

  @override
  String get portOffer => 'Angebot';

  @override
  String portOfferTitleOwner(String name) {
    return 'Angebot für $name';
  }

  @override
  String portOfferTitleCandidate(String name) {
    return 'Angebot von $name';
  }

  @override
  String portOfferForRole(String applicant, String port) {
    return '$applicant für $port';
  }

  @override
  String portOfferFrom(String name) {
    return 'Von $name';
  }

  @override
  String get portOfferMake => 'Angebot machen';

  @override
  String get portOfferChange => 'Angebot ändern';

  @override
  String get portOfferSend => 'Angebot senden';

  @override
  String get portOfferSent => 'Angebot gesendet';

  @override
  String get portOfferAsked => 'Gefordert';

  @override
  String get portOfferYourBid => 'Ihr Gebot';

  @override
  String get portOfferAgreed => 'Vereinbart';

  @override
  String get portOfferPendingTitle => 'Offenes Angebot';

  @override
  String get portOfferWaiting => 'Wartet auf Antwort';

  @override
  String portOfferWaitingFor(String name) {
    return 'Warten auf die Antwort von $name.';
  }

  @override
  String get portOfferClosedHint => 'Dieser Port ist geschlossen, das Angebot kann nur noch abgelehnt werden.';

  @override
  String portOfferAcceptHint(String port) {
    return 'Nehmen Sie an, um $port beizutreten. Der Betrag wird ausgezahlt, wenn der Port geschlossen wird.';
  }

  @override
  String get portOfferAccept => 'Angebot annehmen';

  @override
  String portOfferJoined(String port) {
    return 'Sie sind $port beigetreten';
  }

  @override
  String get portOfferDeclinedToast => 'Angebot abgelehnt';

  @override
  String get portOfferWithdraw => 'Zurückziehen';

  @override
  String get portOfferWithdrawnToast => 'Angebot zurückgezogen';

  @override
  String get portOfferNone => 'Noch kein Angebot. Der Inhaber prüft die Kandidaten.';

  @override
  String get portOfferPayFirst => 'Bezahlen Sie zuerst den Port-Preis. Angebote können gesendet werden, sobald die Zahlung verifiziert ist.';

  @override
  String portOfferAmount(String currency) {
    return 'Betrag, $currency';
  }

  @override
  String portOfferAvailable(String amount) {
    return 'Es bleiben bis zu $amount vom Port-Preis.';
  }

  @override
  String get portOfferNote => 'Notiz';

  @override
  String get portOfferNoteHint => 'Umfang, Zeitplan, Meilensteine…';

  @override
  String get portOfferHistory => 'Verlauf';

  @override
  String get portOfferAccepted => 'Angenommen';

  @override
  String get portOfferDeclined => 'Abgelehnt';

  @override
  String get portOfferWithdrawn => 'Zurückgezogen';

  @override
  String get portOfferPending => 'Offen';

  @override
  String portOfferAnswered(String created, String responded) {
    return '$created, beantwortet $responded';
  }

  @override
  String get portDocSearch => 'Nach Name oder Kürzel suchen';

  @override
  String portUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count wird hochgeladen…');
    return '$_temp0';
  }

  @override
  String portUploaded(String file, String key) {
    return '$file als $key hochgeladen';
  }

  @override
  String portDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Dateien', one: '$count Datei');
    return '$_temp0';
  }

  @override
  String get portDocEmptyTitle => 'Noch keine Dokumente';

  @override
  String get portDocEmptyHint => 'Laden Sie Spezifikationen, Tabellen, PDFs oder Bilder einmal hoch und besprechen Sie sie dann im Chat über ihr Kürzel.';

  @override
  String get portDocEmptyClosed => 'Dieser Port ist geschlossen und hat keine Dokumente.';

  @override
  String portDocNoMatch(String query) {
    return 'Keine Dokumente passen zu „$query“.';
  }

  @override
  String get portDocKindSheet => 'Tabelle';

  @override
  String get portDocKindPdf => 'PDF';

  @override
  String portCopyKey(String key) {
    return '$key kopieren';
  }

  @override
  String portKeyCopied(String key) {
    return '$key kopiert, fügen Sie es im Chat ein';
  }

  @override
  String portDownload(String name) {
    return '$name herunterladen';
  }

  @override
  String get portDocOpenFailed => 'Diese Datei konnte nicht geöffnet werden.';

  @override
  String get portDocDeleteMessage => 'Chatnachrichten, die dieses Dokument erwähnen, zeigen es als entfernt an.';

  @override
  String portDocDeleted(String name) {
    return '$name gelöscht';
  }

  @override
  String get portSettingsGeneral => 'Allgemein';

  @override
  String get portSettingsJobPost => 'Stellenanzeige';

  @override
  String get portSettingsSaved => 'Einstellungen gespeichert';

  @override
  String get portPriceVerifiedHint => 'Festpreis. Die Anzeige erhält „Zahlung verifiziert“, sobald sie bezahlt ist.';

  @override
  String get portRolesHint => 'Durch Kommas getrennt. Wer Beitritt anfragt, wählt eine Rolle aus.';

  @override
  String get portRolesPlaceholder => 'Frontend-Entwickler, Designer';

  @override
  String get portPayment => 'Zahlung';

  @override
  String portPay(String amount) {
    return '$amount bezahlen';
  }

  @override
  String get portPayStarting => 'Wird gestartet…';

  @override
  String portPayHintVerified(String amount) {
    return '$amount bezahlt. Die Anzeige zeigt „Zahlung verifiziert“.';
  }

  @override
  String get portPayHintNothing => 'Für diesen Port wurde nichts bezahlt.';

  @override
  String get portPayHintNoPrice => 'Legen Sie zuerst einen Preis fest und bezahlen Sie ihn, um „Zahlung verifiziert“ zu erhalten.';

  @override
  String get portPayHintSave => 'Speichern Sie den neuen Preis vor der Zahlung.';

  @override
  String portPayHintPay(String amount) {
    return 'Bezahlen Sie $amount, um „Zahlung verifiziert“ in der Anzeige zu erhalten.';
  }

  @override
  String portPaymentWaiting(String amount, String time) {
    return 'Zahlung über $amount gestartet $time, wartet auf Bestätigung durch das Zahlungssystem.';
  }

  @override
  String portPaymentPaidOn(String created, String paid) {
    return '$created, bezahlt $paid';
  }

  @override
  String get portPaymentPending => 'Offen';

  @override
  String get portPaymentPaid => 'Bezahlt';

  @override
  String get portPaymentCancelled => 'Abgebrochen';

  @override
  String get portPaymentRefunded => 'Erstattet';

  @override
  String get portCloseHint =>
      'Markiert den Port als abgeschlossen, zahlt jedem Mitglied den vereinbarten Betrag aus und erstattet Ihnen den nicht verbrauchten Teil des Preises. Das lässt sich nicht rückgängig machen.';

  @override
  String get portCloseReview => 'Prüfen und schließen';

  @override
  String get portClosedPaid => 'Das Team wurde bezahlt. Das Geld liegt in ihrem Einnahmen-Guthaben.';

  @override
  String get portTransferRefund => 'Nicht verbrauchter Preis';

  @override
  String portFeeLine(String amount, String fee) {
    return '$amount, Gebühr $fee';
  }

  @override
  String portFee(String amount) {
    return 'Gebühr $amount';
  }

  @override
  String portCloseModalTitle(String name) {
    return '$name schließen?';
  }

  @override
  String get portCloseModalHint => 'Alle unten werden aus dem Port-Preis bezahlt. Das lässt sich nicht rückgängig machen.';

  @override
  String get portCloseRefund => 'Nicht verbrauchter Teil des Preises';

  @override
  String get portCloseNothing => 'Für diesen Port wurde nichts bezahlt, er wird nur als abgeschlossen markiert.';

  @override
  String portClosePaid(String amount) {
    return '$amount bezahlt';
  }

  @override
  String portClosePaidFee(String paid, String percent, String total) {
    return '$paid bezahlt, Portfly-Gebühr $percent % = $total';
  }

  @override
  String get portClosedToast => 'Port geschlossen, das Team wurde bezahlt';

  @override
  String get portDangerZone => 'Gefahrenbereich';

  @override
  String get portDeleteHint =>
      'Entfernt alle Aufgaben, Dokumente, den Chat, Mitglieder und Recruiting-Daten. Ein Port mit bezahltem Geld muss zuerst geschlossen werden.';

  @override
  String get portDeleteMessage =>
      'Alle Aufgaben, Dokumente, der Chat, Mitglieder und Recruiting-Daten werden entfernt. Das lässt sich nicht rückgängig machen.';

  @override
  String get portDeleteConfirm => 'Port löschen';

  @override
  String get portUnsaved => 'Sie haben ungespeicherte Änderungen';

  @override
  String get portDiscard => 'Verwerfen';

  @override
  String get portAnalyticsCompleted => 'Abgeschlossen';

  @override
  String portAnalyticsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Aufgaben insgesamt', one: '$count Aufgabe insgesamt');
    return '$_temp0';
  }

  @override
  String get portAnalyticsBugs => 'Offene Bugs';

  @override
  String get portAnalyticsNoBugs => 'Keine offenen Bugs';

  @override
  String get portAnalyticsFixBugs => 'Vor dem nächsten Release beheben';

  @override
  String get portNoPriceSet => 'Kein Preis festgelegt';

  @override
  String get portAnalyticsByStatus => 'Aufgaben nach Status';

  @override
  String get portAnalyticsByStatusHint => 'Board und Backlog zusammen';

  @override
  String get portAnalyticsWorkload => 'Auslastung';

  @override
  String get portAnalyticsWorkloadHint => 'Offene Aufgaben pro Mitglied, gewichtet nach Schwierigkeit';

  @override
  String portAnalyticsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count offen');
    return '$_temp0';
  }

  @override
  String get portAnalyticsByType => 'Aufgaben nach Typ';

  @override
  String get portAnalyticsByTypeHint => 'Stories, Aufgaben und Bugs';

  @override
  String get portAnalyticsFunnel => 'Recruiting-Trichter';

  @override
  String get portAnalyticsFunnelHint => 'Bewerber nach Phase';

  @override
  String get portStatusReviewTask => 'Prüfung';

  @override
  String get portTypeStories => 'Stories';

  @override
  String get portTypeBugs => 'Bugs';

  @override
  String get portCreateDiscardTitle => 'Diesen Port verwerfen?';

  @override
  String get portCreateDiscardHint => 'Deine Eingaben werden nicht gespeichert.';

  @override
  String get portCreateDiscard => 'Verwerfen';

  @override
  String get portStepBasicsTitle => 'Worum geht es in dem Port?';

  @override
  String get portStepBasicsHint => 'Gib einen klaren Namen an und beschreibe das Ziel.';

  @override
  String get portStepTermsTitle => 'Preis und Frist';

  @override
  String get portStepTermsHint => 'Beides kannst du später ändern.';

  @override
  String get portStepTeamTitle => 'Wer kann ihn sehen?';

  @override
  String get portStepTeamHint => 'Wähle die Sichtbarkeit und die benötigten Rollen.';

  @override
  String portStepOf(String step, String total) {
    return 'Schritt $step von $total';
  }

  @override
  String get portNext => 'Weiter';

  @override
  String get portPreview => 'Vorschau';

  @override
  String portInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'In $count Tagen', one: 'In 1 Tag');
    return '$_temp0';
  }

  @override
  String get portRolesLabel => 'Benötigte Rollen';

  @override
  String get portRoleAdd => 'Rolle hinzufügen';

  @override
  String get portRoleRemove => 'Rolle entfernen';

  @override
  String portInvitedTo(String port) {
    return 'Du wurdest zu $port eingeladen';
  }

  @override
  String get portsAssignedToMe => 'Mir zugewiesen';

  @override
  String get portsDueSoon => 'Bald fällig';

  @override
  String get portsNoMyTasks => 'Keine offenen Aufgaben, die Ihnen zugewiesen sind.';

  @override
  String get portsSelectHint => 'Wählen Sie einen Port, um die Übersicht zu sehen und ihn zu öffnen.';

  @override
  String get portYourRole => 'Ihre Rolle';

  @override
  String get portProfessions => 'Berufe';

  @override
  String get portSkills => 'Fähigkeiten';

  @override
  String get portProfessionsSearch => 'Berufe suchen…';

  @override
  String get portSkillsSearch => 'Fähigkeiten suchen…';

  @override
  String get portTagsAddMore => 'Weitere hinzufügen…';

  @override
  String portProfessionsLimit(String max) {
    return 'Höchstens $max Berufe';
  }

  @override
  String portSkillsLimit(String max) {
    return 'Höchstens $max Fähigkeiten';
  }

  @override
  String portProfessionsEmpty(String query) {
    return 'Keine Berufe für „$query“';
  }

  @override
  String portSkillsEmpty(String query) {
    return 'Keine Fähigkeiten passen zu „$query“';
  }

  @override
  String portTagRemove(String name) {
    return '$name entfernen';
  }

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get theme => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsProfileHint => 'Foto, Name, Bio und Arbeitspräferenzen.';

  @override
  String get settingsSecurity => 'Sicherheit';

  @override
  String get settingsSecurityHint => 'Passwort, Zwei-Schritt-Anmeldung, Telefon und Geräte.';

  @override
  String get settingsBilling => 'Tarif und Limits';

  @override
  String get settingsBillingHint => 'Ihr Tarif, was Sie genutzt haben und was Premium bietet.';

  @override
  String get settingsPlanFree => 'Kostenlos';

  @override
  String get settingsPlanTitle => 'Ihr Tarif';

  @override
  String get settingsCurrentPlan => 'Aktueller Tarif';

  @override
  String get settingsPlanFreeHint => 'Premium bietet mehr Anfragen und Ports pro Tag, ein größeres Team und einen Top-Platz in der Suche.';

  @override
  String get settingsPaymentSoon => 'Online-Zahlung kommt bald.';

  @override
  String get settingsCompare => 'Kostenlos vs. Premium';

  @override
  String get settingsCompareHint =>
      'Tageslimits gelten für die letzten 24 Stunden. Wenn Premium endet, wird nichts gelöscht – Sie können nur über den kostenlosen Limits nichts mehr hinzufügen.';

  @override
  String get settingsUnlimited => 'Unbegrenzt';

  @override
  String get settingsLimitActivePorts => 'Aktive Ports';

  @override
  String get settingsStorageByPort => 'Speicher nach Port';

  @override
  String get settingsStorageHint => 'Wie viel Platz Ihre Ports belegen, Port für Port.';

  @override
  String settingsStorageOf(String size) {
    return 'von $size';
  }

  @override
  String get settingsStorageChatImagesTitle => 'Chatbilder';

  @override
  String settingsStorageUpsell(String size) {
    return 'Mit Premium: $size.';
  }

  @override
  String get settingsStorageEmpty => 'Noch keine Dateien';

  @override
  String get settingsStorageEmptyHint => 'Dokumente und Chatbilder in Ihren Ports erscheinen hier, egal wer sie hochgeladen hat.';

  @override
  String get settingsSeePremium => 'Premium ansehen';

  @override
  String get settingsStorageByPortHint =>
      'Dateien in all Ihren Ports zählen zu Ihrem Speicher, egal wer sie hochgeladen hat. Abgeschlossene Ports zählen ebenfalls — löschen Sie Dateien, die Sie nicht mehr brauchen.';

  @override
  String settingsStorageChatImages(String size) {
    return 'Chatbilder $size';
  }

  @override
  String get settingsLimitDailyPorts => 'Neue Ports pro Tag';

  @override
  String get settingsLimitMembers => 'Mitglieder pro Port';

  @override
  String get settingsLimitStorage => 'Speicher';

  @override
  String get settingsLimitInvites => 'Einladungen pro Tag';

  @override
  String get settingsLimitRequests => 'Anfragen pro Tag';

  @override
  String get settingsLimitOpenRequests => 'Gleichzeitig wartende Anfragen';

  @override
  String get settingsLimitProjects => 'Arbeiten';

  @override
  String get settingsLimitPhotos => 'Fotos pro Arbeit';

  @override
  String get settingsLimitFeatured => 'Hervorgehobene Arbeiten';

  @override
  String get settingsLimitSkills => 'Fähigkeiten';

  @override
  String get settingsLimitAnalyticsDays => 'Verlauf der Profilstatistiken';

  @override
  String get settingsPerkTop => 'Oben in Bewerberlisten';

  @override
  String get settingsPerkSearch => 'Höher in der Spezialisten-Suche';

  @override
  String get settingsUsagePorts => 'Neue Ports, 24 Std.';

  @override
  String get settingsUsageRequests => 'Anfragen, 24 Std.';

  @override
  String get settingsUsageOpenRequests => 'Wartende Anfragen';

  @override
  String get settingsUsageInvites => 'Einladungen, 24 Std.';

  @override
  String get settingsUploadPhoto => 'Foto hochladen';

  @override
  String get settingsRemovePhoto => 'Entfernen';

  @override
  String get settingsRemovePhotoTitle => 'Profilfoto entfernen?';

  @override
  String get settingsRemovePhotoMessage => 'Stattdessen werden Ihre Initialen angezeigt.';

  @override
  String get settingsPhotoHint => 'Quadratischer Zuschnitt, mindestens 400×400 px. JPEG, PNG oder WebP.';

  @override
  String get settingsPhotoUpdated => 'Foto aktualisiert';

  @override
  String get settingsPhotoRemoved => 'Foto entfernt';

  @override
  String get settingsVerifiedName => 'Mit Ihren Dokumenten verifiziert – wenden Sie sich an den Support, um Ihren Namen zu ändern.';

  @override
  String get settingsBio => 'Bio';

  @override
  String get settingsBioHint => 'Fähigkeiten, Erfahrung und Ausbildung finden Sie in Ihrem Portfolio.';

  @override
  String get settingsBirthday => 'Geburtstag';

  @override
  String get settingsTimezone => 'Zeitzone';

  @override
  String get settingsNothingFound => 'Nichts gefunden';

  @override
  String get settingsOpenToWorkHint => 'In Ihrem öffentlichen Profil sichtbar – Kunden und Port-Inhaber sehen, dass Sie neue Aufträge annehmen.';

  @override
  String get settingsPasswordHintNever => 'Verwenden Sie ein starkes Passwort, das Sie nirgendwo sonst nutzen.';

  @override
  String settingsPasswordChangedAgo(String ago) {
    return 'Zuletzt geändert $ago.';
  }

  @override
  String get settingsCurrentPassword => 'Aktuelles Passwort';

  @override
  String get settingsOtherDevicesSignedOut => 'Andere Geräte werden abgemeldet.';

  @override
  String get settingsPasswordChanged => 'Passwort geändert. Andere Geräte wurden abgemeldet.';

  @override
  String get settingsEnabled => 'Aktiviert';

  @override
  String get settingsConnected => 'Verbunden';

  @override
  String get settingsSetUp => 'Einrichten';

  @override
  String get settingsDisable => 'Deaktivieren';

  @override
  String get settingsChange => 'Ändern';

  @override
  String get settingsConnect => 'Verbinden';

  @override
  String get settingsDisconnect => 'Trennen';

  @override
  String get settingsConfirm => 'Bestätigen';

  @override
  String get settingsTotpOnHint => 'Aktiv – die Anmeldung fragt nach einem Code aus Ihrer App.';

  @override
  String get settingsTotpOffHint => 'Codes von Google Authenticator, 1Password, Aegis…';

  @override
  String get settingsTotpSetupTitle => 'Authenticator-App einrichten';

  @override
  String get settingsTotpDisableTitle => 'Authenticator-App deaktivieren?';

  @override
  String get settingsTotpScan => 'Scannen Sie den QR-Code mit Ihrer Authenticator-App und geben Sie dann den angezeigten 6-stelligen Code ein.';

  @override
  String get settingsOpenAuthenticator => 'Authenticator-App öffnen';

  @override
  String get settingsManualKey => 'Scannen nicht möglich? Geben Sie diesen Schlüssel manuell ein';

  @override
  String get settingsKeyCopied => 'Schlüssel kopiert';

  @override
  String get settingsAppCode => 'Code aus der App';

  @override
  String get settingsConfirmPassword => 'Passwort bestätigen';

  @override
  String get settingsTurnOn => 'Aktivieren';

  @override
  String get settingsTotpOff => 'Die Authenticator-App ist deaktiviert.';

  @override
  String get settingsRecoveryTitle => 'Wiederherstellungscodes speichern';

  @override
  String get settingsRecoveryHint =>
      'Jeder Code funktioniert einmal. Bewahre sie sicher auf: Wenn du dein Passwort vergisst, setzt ein Code es zurück und deaktiviert den Authenticator.';

  @override
  String get settingsCodesCopied => 'Codes kopiert';

  @override
  String get settingsSavedThem => 'Ich habe sie gespeichert';

  @override
  String get settingsPhoneTelegram => 'Telefon & Telegram';

  @override
  String settingsPhoneOnHint(String phone) {
    return '$phone – damit melden Sie sich an; Codes und Passwort-Zurücksetzung kommen über Telegram.';
  }

  @override
  String get settingsPhoneOffHint => 'Verknüpfen Sie Ihr Telefon über unseren Telegram-Bot, um sich damit anzumelden und Ihr Passwort zurückzusetzen.';

  @override
  String get settingsLinkPhoneTitle => 'Telefonnummer verknüpfen';

  @override
  String get settingsPhoneNumber => 'Telefonnummer';

  @override
  String settingsPhoneCodeWaiting(String phone) {
    return 'Wenn $phone in unserem Telegram-Bot bestätigt ist, wartet der Code in diesem Telegram.';
  }

  @override
  String get settingsBotStep =>
      'Kein Code? Bestätigen Sie Ihre Nummer im Bot: Öffnen Sie ihn, tippen Sie auf „Meine Nummer senden“ und senden Sie den Code dann erneut an.';

  @override
  String get settingsOpenBot => 'Telegram-Bot öffnen';

  @override
  String get settingsChangeNumber => 'Nummer ändern';

  @override
  String settingsResendIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(seconds, locale: localeName, other: 'Erneut senden in $seconds Sekunden', one: 'Erneut senden in $seconds Sekunde');
    return '$_temp0';
  }

  @override
  String get settingsPhoneLinked => 'Telefon und Telegram verbunden.';

  @override
  String get settingsPhoneUnlinked => 'Telefon und Telegram getrennt.';

  @override
  String get settingsUnlinkPhoneTitle => 'Telefon und Telegram trennen?';

  @override
  String get settingsUnlinkPhoneHint =>
      'Sie können sich mit dieser Nummer nicht mehr anmelden, und Anmeldecodes sowie Passwort-Zurücksetzung gehen nicht mehr an Telegram.';

  @override
  String get settingsProofConfirmWith => 'Bestätigen Sie, dass Sie es sind, mit';

  @override
  String get settingsProofTelegramOption => 'Aktuelles Telegram';

  @override
  String get settingsProofTelegramLabel => 'Code aus Ihrem aktuellen Telegram';

  @override
  String get settingsProofTelegramHint => 'Wir haben ihn an das mit diesem Konto verknüpfte Telegram gesendet.';

  @override
  String get settingsProofTotpHint => 'Öffnen Sie Ihre Authenticator-App und geben Sie den 6-stelligen Code ein.';

  @override
  String get settingsProofSessionOption => 'Ich habe mein Telegram verloren';

  @override
  String get settingsProofSessionHint => 'Kein Code nötig. Das funktioniert nur auf einem Gerät, das schon eine Weile angemeldet ist.';

  @override
  String get settingsSessions => 'Aktive Sitzungen';

  @override
  String settingsSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Auf $count Geräten angemeldet', one: 'Auf $count Gerät angemeldet');
    return '$_temp0';
  }

  @override
  String settingsSessionTooNew(String date) {
    return 'Aus Sicherheitsgründen kann dieses Gerät ab $date andere Geräte abmelden. Von diesem Gerät können Sie sich jederzeit abmelden.';
  }

  @override
  String get settingsThisDevice => 'Dieses Gerät';

  @override
  String get settingsThisDeviceName => 'dieses Gerät';

  @override
  String get settingsUnknownDevice => 'Unbekanntes Gerät';

  @override
  String get settingsUnknownLocation => 'Unbekannter Standort';

  @override
  String get settingsActiveNow => 'Jetzt aktiv';

  @override
  String get settingsSignOut => 'Abmelden';

  @override
  String settingsSignOutDeviceTitle(String device) {
    return '$device abmelden?';
  }

  @override
  String get settingsSignOutDeviceMessage => 'Dieses Gerät muss sich erneut anmelden.';

  @override
  String get settingsDeviceSignedOut => 'Gerät abgemeldet.';

  @override
  String get settingsSignOutOthers => 'Andere abmelden';

  @override
  String get settingsSignOutOthersTitle => 'Andere Geräte abmelden?';

  @override
  String settingsSignOutOthersMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andere Geräte müssen sich erneut anmelden. Sie bleiben hier angemeldet.',
      one: '$count anderes Gerät muss sich erneut anmelden. Sie bleiben hier angemeldet.',
    );
    return '$_temp0';
  }

  @override
  String get settingsOthersSignedOut => 'Andere Geräte abgemeldet.';

  @override
  String get settingsSignOutEverywhere => 'Überall abmelden';

  @override
  String get settingsSignOutEverywhereTitle => 'Überall abmelden?';

  @override
  String get settingsSignOutEverywhereMessage => 'Alle Geräte werden abgemeldet, auch dieses. Sie müssen sich erneut anmelden.';

  @override
  String get settingsActivity => 'Letzte Anmeldeaktivität';

  @override
  String get settingsNoActivity => 'Noch keine Aktivität';

  @override
  String get settingsEventReset => 'Passwort zurückgesetzt';

  @override
  String get settingsResultSuccess => 'Erfolgreich';

  @override
  String get settingsResultFailed => 'Fehlgeschlagen';

  @override
  String get settingsResultIncomplete => 'Nicht abgeschlossen';

  @override
  String get settingsUsernameChange => 'Benutzernamen ändern';

  @override
  String get settingsUsernameNew => 'Neuer Benutzername';

  @override
  String get settingsUsernameRule => 'Du kannst ihn einmal im Monat ändern.';

  @override
  String get settingsUsernameWarning => 'Du kannst ihn einmal im Monat ändern. Links mit dem alten Benutzernamen funktionieren dann nicht mehr.';

  @override
  String settingsUsernameNext(String date) {
    return 'Du kannst ihn am $date wieder ändern.';
  }

  @override
  String get settingsUsernameVerified => 'Verifizierte Konten können ihren Benutzernamen nicht ändern.';

  @override
  String get settingsUsernameChanged => 'Benutzername geändert.';

  @override
  String settingsUsernameConfirmTitle(String username) {
    return 'Benutzernamen in @$username ändern?';
  }

  @override
  String get settingsUsernameConfirmHint => 'Du kannst ihn 30 Tage lang nicht erneut ändern.';

  @override
  String get settingsDesktop => 'Auf diesem Computer';

  @override
  String get settingsDesktopAlerts => 'Benachrichtigungen auf dem Bildschirm anzeigen';

  @override
  String get settingsDesktopAlertsHint => 'Neue Nachrichten, Aufgaben und Anfragen. Der geöffnete Chat bleibt still.';

  @override
  String get settingsDesktopTray => 'Nach dem Schließen weiterlaufen';

  @override
  String get settingsDesktopTrayHint => 'Das Fenster schließt sich, das Symbol neben der Uhr bleibt.';

  @override
  String get settingsDesktopAutostart => 'Beim Start des Computers öffnen';

  @override
  String settingsDesktopVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsDesktopTimer => 'Timer über anderen Fenstern';

  @override
  String get settingsDesktopTimerHint =>
      'Solange Ihr Timer läuft, bleibt eine kleine Uhr auf dem Bildschirm. Verschieben Sie sie beliebig und wechseln Sie dort die Aufgabe.';

  @override
  String get taskScreenTitle => 'Meine Aufgaben';

  @override
  String get taskScopeMine => 'Meine';

  @override
  String get taskEditTitle => 'Aufgabe bearbeiten';

  @override
  String get taskCreate => 'Aufgabe erstellen';

  @override
  String get taskDone => 'Erledigt';

  @override
  String taskProgressHint(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(total, locale: localeName, other: '$total Aufgaben', one: '$total Aufgabe');
    return '$done von $_temp0 erledigt';
  }

  @override
  String taskPriorityOf(String name) {
    return 'Priorität: $name';
  }

  @override
  String taskLevelOf(String name) {
    return 'Schwierigkeit: $name';
  }

  @override
  String get taskTabActive => 'Aktiv';

  @override
  String get taskTabDoing => 'In Bearbeitung';

  @override
  String get taskTabDone => 'Abgeschlossen';

  @override
  String get taskAllPorts => 'Alle Ports';

  @override
  String taskFilterOverdue(String count) {
    return 'Überfällig · $count';
  }

  @override
  String get taskFilterHigh => 'Hohe Priorität';

  @override
  String get taskClearFilters => 'Filter löschen';

  @override
  String get taskQuickAddHint => 'Aufgabe hinzufügen… Enter drücken';

  @override
  String taskAdded(String key) {
    return '$key hinzugefügt';
  }

  @override
  String taskDragToReorder(String key) {
    return '$key verschieben: ziehen';
  }

  @override
  String get taskEmptyTitle => 'Hier ist nichts';

  @override
  String get taskEmptyFiltered => 'Keine Aufgaben passen zu diesen Filtern.';

  @override
  String get taskEmptyCalm => 'Keine Aufgaben in dieser Ansicht. Genießen Sie die Ruhe.';

  @override
  String get taskEmptyTeam => 'Aufgaben der Ports, die Sie besitzen oder verwalten, erscheinen hier.';

  @override
  String get taskEmptyMine => 'Aufgaben, die Ihnen in Ihren Ports zugewiesen werden, erscheinen hier.';

  @override
  String get taskUpdated => 'Aktualisiert';

  @override
  String get taskUnassigned => 'Nicht zugewiesen';

  @override
  String get taskFieldLevel => 'Schwierigkeit';

  @override
  String get taskFieldAssignees => 'Zugewiesen an';

  @override
  String get taskFieldPlace => 'Hinzufügen zu';

  @override
  String get taskTitleHint => 'z. B. Wiederholen-Button bei fehlgeschlagenen Zahlungen hinzufügen';

  @override
  String get taskDescriptionHint => 'Details, Links, Abnahmekriterien…';

  @override
  String get taskPlaceBoardHint => 'Sofort auf dem Board';

  @override
  String get taskPlaceBacklogHint => 'Für später einplanen';

  @override
  String get taskNoPorts => 'Noch keine Ports';

  @override
  String get taskNoPortsHint => 'Aufgaben gehören zu Ports, die Sie besitzen oder verwalten. Erstellen Sie zuerst einen Port.';

  @override
  String taskDeleteTitle(String key) {
    return '$key löschen?';
  }

  @override
  String get taskDeleteMessage => 'Die Aufgabe wird für das ganze Team aus dem Port entfernt. Das lässt sich nicht rückgängig machen.';

  @override
  String get taskDeleted => 'Aufgabe gelöscht';

  @override
  String get taskPortClosedNote => 'Dieser Port ist geschlossen, daher sind seine Aufgaben schreibgeschützt.';

  @override
  String get taskReadOnlyNote => 'Nur der Port-Inhaber, ein Admin oder eine zugewiesene Person kann diese Aufgabe ändern.';

  @override
  String get taskResume => 'Fortsetzen';

  @override
  String get taskPause => 'Pausieren';

  @override
  String get taskReopen => 'Wieder öffnen';

  @override
  String get taskYourTimer => 'Ihr Timer';

  @override
  String get taskTimeSpent => 'Aufgewendete Zeit';

  @override
  String taskTotalSpent(String time) {
    return '$time gesamt';
  }

  @override
  String get taskNoTimeTracked => 'Noch keine Zeit erfasst.';

  @override
  String get taskTimerDoneHint => 'Diese Aufgabe ist erledigt. Öffnen Sie sie erneut, um Zeit zu erfassen.';

  @override
  String get taskTimerReviewHint => 'Diese Aufgabe ist in Prüfung. Zeit wird wieder erfasst, sobald sie zurück in Bearbeitung ist.';

  @override
  String taskSpentMinutes(String minutes) {
    return '$minutes Min.';
  }

  @override
  String taskSpentHours(String hours) {
    return '$hours Std.';
  }

  @override
  String taskBoardSummary(String done, String open) {
    return '$open offen · $done erledigt';
  }

  @override
  String taskBacklogSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offene Aufgaben noch nicht in Aufgaben',
      one: '$count offene Aufgabe noch nicht in Aufgaben',
    );
    return '$_temp0';
  }

  @override
  String get taskBacklogPlanHint => 'der Port-Inhaber und Admins planen, was zu Aufgaben wechselt';

  @override
  String get taskBacklogEmpty => 'Das Backlog ist leer. Alle Aufgaben sind in Aufgaben.';

  @override
  String get taskMoveTo => 'Verschieben nach…';

  @override
  String get taskMoveToBoard => 'Zu Aufgaben verschieben';

  @override
  String taskMovedToBoard(String key) {
    return '$key zu Aufgaben verschoben';
  }

  @override
  String get taskEmptyTodo => 'Nichts zu tun. Verschieben Sie Aufgaben aus dem Backlog oder fügen Sie eine neue hinzu.';

  @override
  String get taskEmptyProgress => 'Nichts in Bearbeitung.';

  @override
  String get taskEmptyReview => 'Nichts wartet auf Prüfung.';

  @override
  String get taskEmptyDone => 'Noch nichts erledigt.';

  @override
  String get taskPeriodWeek => 'Diese Woche';

  @override
  String get taskPeriodMonth => 'Dieser Monat';

  @override
  String get taskPeriodAll => 'Gesamt';

  @override
  String get taskPeriodTodayHint => 'Seit Mitternacht';

  @override
  String get taskPeriodWeekHint => 'Seit Montag';

  @override
  String get taskPeriodMonthHint => 'Seit dem 1.';

  @override
  String get taskPeriodAllHint => 'Seit Beginn des Ports';

  @override
  String get taskTimersMember => 'Mitglied';

  @override
  String get taskTimersEveryone => 'Alle';

  @override
  String get taskTimersOnlyYours => 'Hier wird nur Ihre eigene Zeit angezeigt';

  @override
  String get taskTimersTracked => 'Erfasste Zeit';

  @override
  String get taskTimersRunning => 'Läuft gerade';

  @override
  String taskTimersRunningHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Timer laufen', one: 'Timer läuft');
    return '$_temp0';
  }

  @override
  String get taskTimersNobody => 'Niemand erfasst Zeit';

  @override
  String taskTimersTasksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Aufgaben mit erfasster Zeit', one: 'Aufgabe mit erfasster Zeit');
    return '$_temp0';
  }

  @override
  String get taskTimersPeople => 'Personen';

  @override
  String get taskTimersPeopleHint => 'erfasste Zeit';

  @override
  String get taskTimersEntries => 'Einträge';

  @override
  String get taskTimersEntriesHint => 'Arbeitsphasen';

  @override
  String get taskTimersLive => 'Live, Aktualisierung jede Sekunde';

  @override
  String get taskTimersNoneRunning => 'Kein Timer läuft. Öffnen Sie eine Aufgabe und drücken Sie Start, um Zeit zu erfassen.';

  @override
  String get taskTimersByMember => 'Nach Mitglied';

  @override
  String get taskTimersByTask => 'Nach Aufgabe';

  @override
  String get taskTimersNothing => 'In diesem Zeitraum wurde keine Zeit erfasst.';

  @override
  String get taskTimersLog => 'Zeitprotokoll';

  @override
  String get taskTimersLogHint => 'Jeder Start und jede Pause, neueste zuerst';

  @override
  String get taskTimersLogEmpty => 'Noch keine Zeit erfasst';

  @override
  String get taskTimersLogEmptyHint => 'Öffnen Sie eine Aufgabe auf dem Board und drücken Sie Start. Jede Arbeitsphase erscheint hier.';

  @override
  String get taskTimersNow => 'jetzt';

  @override
  String get commonHigh => 'Hoch';

  @override
  String get commonMedium => 'Mittel';

  @override
  String get commonLow => 'Niedrig';

  @override
  String get taskLevelEasy => 'Einfach';

  @override
  String get taskLevelNormal => 'Normal';

  @override
  String get taskLevelHard => 'Schwer';

  @override
  String get taskTypeStory => 'Story';

  @override
  String get commonTask => 'Aufgabe';

  @override
  String get taskTypeBug => 'Bug';

  @override
  String get taskFilters => 'Filter';

  @override
  String get taskViewTable => 'Tabelle';

  @override
  String get taskViewBoard => 'Board';

  @override
  String get taskTimerRunning => 'Dein Timer läuft';

  @override
  String get taskTimerLong => 'Dein Timer läuft noch — pausiere ihn, wenn du nicht mehr arbeitest';

  @override
  String get taskTeamWorking => 'Team arbeitet gerade';

  @override
  String get taskSortByPriority => 'Nach Priorität sortieren';

  @override
  String get taskSortConfirmTitle => 'Nach Priorität sortieren?';

  @override
  String get taskSortConfirmText =>
      'Die Aufgaben in dieser Liste werden nach Hoch → Mittel → Niedrig geordnet. Ihre manuelle Reihenfolge wird ersetzt – danach können Sie sie wieder verschieben.';

  @override
  String get taskSort => 'Sortieren';

  @override
  String get taskSorted => 'Nach Priorität sortiert';

  @override
  String taskSpentYears(String years) {
    return '$years J.';
  }

  @override
  String taskSpentMonths(String months) {
    return '$months Mon.';
  }

  @override
  String taskSpentDays(String days) {
    return '$days T.';
  }

  @override
  String taskSpentSeconds(String seconds) {
    return '$seconds Sek.';
  }

  @override
  String get taskByStatus => 'Nach Status';

  @override
  String get taskByPriority => 'Nach Priorität';

  @override
  String get taskByPort => 'Nach Port';

  @override
  String get taskSelectHint => 'Wählen Sie eine Aufgabe, um die Details zu sehen.';

  @override
  String get taskByPerson => 'Nach Person';

  @override
  String taskPersonStat(String open, String percent) {
    return '$open offen · $percent % erledigt';
  }

  @override
  String get taskBoardNoPorts => 'Das Board zeigt offene Ports, in denen du Inhaber oder Admin bist.';

  @override
  String get taskAddImages => 'Bilder hinzufügen';

  @override
  String taskImageNumber(String number) {
    return 'Bild $number';
  }

  @override
  String taskImagesHint(String count) {
    return 'Bis zu $count Bilder.';
  }

  @override
  String taskImagesLimit(String count) {
    return 'Eine Aufgabe kann bis zu $count Bilder enthalten.';
  }

  @override
  String taskCreatedImagesFailed(String key, String reason) {
    return '$key erstellt, aber einige Bilder wurden nicht hochgeladen: $reason';
  }

  @override
  String taskSavedImagesFailed(String reason) {
    return 'Gespeichert, aber einige Bilder wurden nicht aktualisiert: $reason';
  }

  @override
  String get taskImagesOnly => 'Nur Bilder können angehängt werden – andere Dateien laden Sie unter „Dokumente“ hoch.';

  @override
  String get timerPanelPaused => 'Pausiert';

  @override
  String get timerPanelMyTasks => 'Meine Aufgaben';

  @override
  String get timerPanelNoTasks => 'Keine weiteren offenen Aufgaben';

  @override
  String get timerPanelOpen => 'Aufgabe öffnen';
}
