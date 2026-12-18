// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get signIn => 'Se connecter';

  @override
  String get signUp => 'Créer un compte';

  @override
  String get logOut => 'Se déconnecter';

  @override
  String get logOutConfirm => 'Se déconnecter de Portfly sur cet appareil ?';

  @override
  String get loginWelcome => 'Bon retour';

  @override
  String get loginHint => 'Connectez-vous avec votre nom d’utilisateur ou votre numéro de téléphone';

  @override
  String get loginField => 'Nom d’utilisateur ou téléphone';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordRepeat => 'Répéter le mot de passe';

  @override
  String get passwordsDiffer => 'Les mots de passe ne correspondent pas';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get noAccount => 'Nouveau sur Portfly ?';

  @override
  String get haveAccount => 'Vous avez déjà un compte ?';

  @override
  String get verifyTitle => 'Confirmez votre identité';

  @override
  String get methodTelegram => 'Telegram';

  @override
  String get methodTotp => 'Application d’authentification';

  @override
  String get verifyTelegramHint => 'Saisissez le code envoyé sur votre Telegram';

  @override
  String get verifyTotpHint => 'Saisissez le code de votre application d’authentification';

  @override
  String get code => 'Code';

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String get codeSent => 'Code envoyé';

  @override
  String get useAnotherLogin => 'Utiliser un autre compte';

  @override
  String get signupTitle => 'Rejoindre Portfly';

  @override
  String get signupHint => 'Trouvez du travail, constituez une équipe et présentez votre portfolio';

  @override
  String get firstName => 'Prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get resetTitle => 'Réinitialiser le mot de passe';

  @override
  String get resetHint => 'Nous enverrons un code au Telegram lié à votre compte';

  @override
  String get resetCodeHint =>
      'Saisissez le code reçu sur Telegram. Si vous utilisez une application d’authentification, saisissez plutôt un code de récupération : l’application sera désactivée.';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get authenticatorCode => 'Code d’authentification';

  @override
  String get changePassword => 'Modifier le mot de passe';

  @override
  String get passwordChanged => 'Mot de passe modifié. Vous pouvez maintenant vous connecter.';

  @override
  String get errGeneric => 'Une erreur s’est produite. Veuillez réessayer.';

  @override
  String get errNetwork => 'Aucune connexion au serveur. Vérifiez votre accès à Internet.';

  @override
  String get errUnauthorized => 'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get errForbidden => 'Vous n’y avez pas accès.';

  @override
  String get errNotFound => 'Introuvable.';

  @override
  String get errTooManyRequests => 'Trop de requêtes. Veuillez patienter un instant.';

  @override
  String get errServer => 'Le serveur rencontre un problème. Veuillez réessayer bientôt.';

  @override
  String get retry => 'Réessayer';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get save => 'Enregistrer';

  @override
  String get saved => 'Enregistré';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get back => 'Retour';

  @override
  String get next => 'Suivant';

  @override
  String get search => 'Rechercher';

  @override
  String get loading => 'Chargement…';

  @override
  String get showMore => 'Afficher plus';

  @override
  String get language => 'Langue';

  @override
  String get minimize => 'Réduire';

  @override
  String get maximize => 'Agrandir';

  @override
  String get restoreDown => 'Restaurer';

  @override
  String get navPorts => 'Ports';

  @override
  String get navTasks => 'Tâches';

  @override
  String get navMessages => 'Messages';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get navProfile => 'Profil';

  @override
  String get justNow => 'à l’instant';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'il y a $count minutes', many: 'il y a $count de minutes', one: 'il y a 1 minute');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'il y a $count heures', many: 'il y a $count d’heures', one: 'il y a 1 heure');
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'il y a $count jours', many: 'il y a $count de jours', one: 'il y a 1 jour');
    return '$_temp0';
  }

  @override
  String get phoneRequiredTitle => 'Vérifier votre téléphone';

  @override
  String get phoneRequiredAction => 'Ouvrir les paramètres de sécurité';

  @override
  String get dateClear => 'Effacer';

  @override
  String get dateToday => 'Aujourd’hui';

  @override
  String get datePreviousMonth => 'Mois précédent';

  @override
  String get dateNextMonth => 'Mois suivant';

  @override
  String get commonUsername => 'Nom d’utilisateur';

  @override
  String get commonAgreedAmount => 'Montant convenu';

  @override
  String get commonPaymentVerified => 'Paiement vérifié';

  @override
  String commonMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count membres', many: '$count de membres', one: '$count membre');
    return '$_temp0';
  }

  @override
  String commonDueDate(String date) {
    return 'Échéance $date';
  }

  @override
  String get commonOpenPort => 'Ouvrir le port';

  @override
  String get commonRequestToJoin => 'Demander à rejoindre';

  @override
  String get commonRole => 'Rôle';

  @override
  String get commonEGFrontendEngineer => 'ex. : développeur front-end';

  @override
  String get commonMessage => 'Message';

  @override
  String get commonWhyYouAreA => 'Pourquoi vous êtes la bonne personne : expérience, disponibilité, liens';

  @override
  String get commonNoPhoneEMail => 'Ni téléphone, ni e-mail, ni Telegram. Vous échangerez dans le chat du port une fois la demande acceptée.';

  @override
  String commonPortPricePrice(String price) {
    return 'Prix du port : $price';
  }

  @override
  String get commonDeliveryTime => 'Délai de livraison';

  @override
  String get commonDaysEG14 => 'Jours, ex. : 14';

  @override
  String get commonSendRequest => 'Envoyer la demande';

  @override
  String get commonAll => 'Tous';

  @override
  String get commonOpenToWork => 'Disponible pour du travail';

  @override
  String get commonPort => 'Port';

  @override
  String get commonPriority => 'Priorité';

  @override
  String get commonStatus => 'Statut';

  @override
  String get commonToDo => 'À faire';

  @override
  String get commonInProgress => 'En cours';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonAddToCandidates => 'Ajouter aux candidats';

  @override
  String get commonAccept => 'Accepter';

  @override
  String get commonDecline => 'Refuser';

  @override
  String get commonCopy => 'Copier';

  @override
  String get commonManage => 'Gérer';

  @override
  String get commonYesterday => 'Hier';

  @override
  String get commonMembers => 'Membres';

  @override
  String get commonOwner => 'Propriétaire';

  @override
  String get commonMember => 'Membre';

  @override
  String get commonNoDescriptionYet => 'Aucune description pour le moment.';

  @override
  String get commonCompleted => 'Terminé';

  @override
  String get commonAll2 => 'Toutes';

  @override
  String get commonNotSet => 'Non défini';

  @override
  String get commonUpload => 'Téléverser';

  @override
  String get commonOverview => 'Aperçu';

  @override
  String get commonAnalytics => 'Statistiques';

  @override
  String get commonType => 'Type';

  @override
  String get commonImage => 'Image';

  @override
  String get commonTitle => 'Titre';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonDocument => 'Document';

  @override
  String commonPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count personnes', many: '$count de personnes', one: '$count personne');
    return '$_temp0';
  }

  @override
  String get commonTrafficSources => 'Sources de trafic';

  @override
  String get commonNewPort => 'Nouveau port';

  @override
  String get commonInReview => 'En révision';

  @override
  String commonDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count jours', many: '$count de jours', one: '$count jour');
    return '$_temp0';
  }

  @override
  String get commonDueDate2 => 'Date d’échéance';

  @override
  String get commonNoDueDate => 'Aucune échéance';

  @override
  String get commonTeam => 'Équipe';

  @override
  String get commonProgress => 'Progression';

  @override
  String get commonYou => 'Vous';

  @override
  String get commonInviteMember => 'Inviter un membre';

  @override
  String get commonStart => 'Démarrer';

  @override
  String commonDeleteName(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get commonCloseAndPayOut => 'Clôturer et verser';

  @override
  String get commonSignIn => 'Connexion';

  @override
  String get commonNewTask => 'Nouvelle tâche';

  @override
  String get commonBacklog => 'Backlog';

  @override
  String get lightTheme => 'Thème clair';

  @override
  String get darkTheme => 'Thème sombre';

  @override
  String get fullScreen => 'Plein écran';

  @override
  String get exitFullScreen => 'Quitter le plein écran';

  @override
  String get portfolioBadgeVerified => 'Vérifié avec des documents';

  @override
  String get portfolioBadgePremium => 'Membre Premium';

  @override
  String get homePlanPremium => 'Premium';

  @override
  String homePremiumUntil(String date) {
    return 'Actif jusqu’au $date';
  }

  @override
  String confirmSolve(String problem) {
    return 'Résolvez pour confirmer : $problem';
  }

  @override
  String get confirmAnswer => 'Réponse';

  @override
  String get trayOpen => 'Ouvrir Portfly';

  @override
  String get trayQuit => 'Quitter';

  @override
  String get desktopStillRunning => 'Portfly reste ouvert';

  @override
  String get desktopStillRunningHint => 'Les nouveaux messages s’afficheront ici. Pour quitter complètement, utilisez l’icône près de l’horloge.';

  @override
  String updateAvailable(String version) {
    return 'Portfly $version est disponible';
  }

  @override
  String updateInstall(String version) {
    return 'Installer $version';
  }

  @override
  String updateDownloading(String percent) {
    return 'Téléchargement $percent%';
  }

  @override
  String get updateInstalling => 'Installation…';

  @override
  String get updateDownloadingPlain => 'Téléchargement…';

  @override
  String get updateFailed => 'Impossible d\'installer la mise à jour. Réessayez ou téléchargez-la sur portfly.me/download.';

  @override
  String get chatSearchHint => 'Rechercher des ports et des membres';

  @override
  String get chatNoConversations => 'Aucune conversation pour le moment.';

  @override
  String chatNoMatches(String query) {
    return 'Aucune conversation ne correspond à « $query ».';
  }

  @override
  String get chatNoConversationsTitle => 'Aucune conversation';

  @override
  String get chatNoConversationsHint => 'Chaque port a un chat d’équipe. Créez un port ou rejoignez-en un pour discuter avec l’équipe.';

  @override
  String get chatPickTitle => 'Choisir une conversation';

  @override
  String get chatPickHint => 'Choisissez un port dans la liste pour ouvrir son chat.';

  @override
  String get chatCompleted => 'Terminé';

  @override
  String get chatNoMessagesYet => 'Aucun message';

  @override
  String get chatDeletedUser => 'Utilisateur supprimé';

  @override
  String get chatPhoto => 'Photo';

  @override
  String chatPhotoFrom(String name) {
    return 'Photo de $name';
  }

  @override
  String get chatPhotoFromYou => 'Votre photo';

  @override
  String get chatImageFailed => 'L’image n’a pas pu être chargée.';

  @override
  String get chatEdited => 'modifié';

  @override
  String get chatEditing => 'Modification du message';

  @override
  String get chatReply => 'Répondre';

  @override
  String chatReplyingTo(String name) {
    return 'Réponse à $name';
  }

  @override
  String get chatCancelReply => 'Annuler la réponse';

  @override
  String get chatWriteHint => 'Écrire un message…';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatAttachImage => 'Joindre une image';

  @override
  String get chatRemoveImage => 'Retirer l’image';

  @override
  String get chatImages => 'Images';

  @override
  String get chatLoadOlder => 'Charger les messages précédents';

  @override
  String get chatNoMessages => 'Aucun message.';

  @override
  String get chatSayHello => 'Aucun message pour le moment. Dites bonjour !';

  @override
  String get chatClosedNote => 'Ce port est fermé. L’historique du chat est en lecture seule.';

  @override
  String get chatDeleteTitle => 'Supprimer ce message ?';

  @override
  String get chatDeleteMessage => 'Le message sera supprimé pour tous les membres du port.';

  @override
  String get chatMessageDeleted => 'Message supprimé';

  @override
  String get chatTaskNoAccess =>
      'Cette tâche ne vous est pas assignée. Seuls le propriétaire du port, les administrateurs et les personnes assignées peuvent l’ouvrir.';

  @override
  String chatMemberYou(String name) {
    return '$name (vous)';
  }

  @override
  String chatPortDue(String date) {
    return 'Échéance : $date';
  }

  @override
  String get chatOpenInPort => 'Ouvrir dans le port';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages non lus',
      many: '$count de messages non lus',
      one: '$count message non lu',
    );
    return '$_temp0';
  }

  @override
  String chatSizeBytes(String value) {
    return '$value o';
  }

  @override
  String chatSizeKb(String value) {
    return '$value Ko';
  }

  @override
  String chatSizeMb(String value) {
    return '$value Mo';
  }

  @override
  String chatSizeGb(String value) {
    return '$value Go';
  }

  @override
  String get chatAttach => 'Joindre';

  @override
  String get chatAttachFile => 'Joindre un fichier';

  @override
  String get chatPaste => 'Coller depuis le presse-papiers';

  @override
  String get chatCopied => 'Copié';

  @override
  String get chatCopyFailed => 'Copie impossible';

  @override
  String get chatCopyText => 'Copier le texte';

  @override
  String get chatCopyImage => 'Copier l’image';

  @override
  String chatCopyFile(String name) {
    return 'Copier $name';
  }

  @override
  String get notifUnread => 'Non lues';

  @override
  String get notifMarkAllRead => 'Tout marquer comme lu';

  @override
  String get notifShowOlder => 'Afficher les plus anciennes';

  @override
  String get notifCaughtUp => 'Vous êtes à jour';

  @override
  String get notifCaughtUpHint => 'Aucune notification non lue.';

  @override
  String get notifEmpty => 'Aucune notification';

  @override
  String get notifEmptyHint => 'Les invitations, demandes, offres et mises à jour de tâches apparaîtront ici.';

  @override
  String get portsSearchHint => 'Rechercher des ports';

  @override
  String get portsRoleOwner => 'Créés';

  @override
  String get portsRoleMember => 'Rejoints';

  @override
  String get portsEmptyTitle => 'Aucun port ici';

  @override
  String get portsEmptyHint => 'Essayez un autre filtre ou créez un nouveau port.';

  @override
  String get portStatusTrack => 'Dans les temps';

  @override
  String get portStatusRisk => 'À risque';

  @override
  String get portVisibilityPublic => 'Public';

  @override
  String get portVisibilityLink => 'Lien';

  @override
  String get portVisibilityPrivate => 'Privé';

  @override
  String get portVisibilityPublicHint => 'Listé dans Explorer, chacun peut demander à rejoindre';

  @override
  String get portVisibilityLinkHint => 'Non listé : toute personne ayant le lien peut consulter et faire une demande';

  @override
  String get portVisibilityPrivateHint => 'Uniquement votre équipe';

  @override
  String get portRoleAdmin => 'Administrateur';

  @override
  String portOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches ouvertes',
      many: '$count de tâches ouvertes',
      one: '$count tâche ouverte',
    );
    return '$_temp0';
  }

  @override
  String get portNoOpenTasks => 'Aucune tâche ouverte';

  @override
  String get portCreateAction => 'Créer le port';

  @override
  String get portName => 'Nom';

  @override
  String get portNameHint => 'ex. : refonte de l’application mobile';

  @override
  String portPriceLabel(String currency) {
    return 'Prix, $currency';
  }

  @override
  String get portPriceHint => 'ex. : 1500';

  @override
  String get portOptional => 'Facultatif';

  @override
  String get portDescriptionHint => 'Objectif, périmètre, liens…';

  @override
  String get portVisibility => 'Visibilité';

  @override
  String get portChat => 'Chat du port';

  @override
  String get portTabTimers => 'Minuteurs';

  @override
  String get portTabHiring => 'Recrutement';

  @override
  String get portTabDocuments => 'Documents';

  @override
  String portOwnerLine(String name) {
    return 'Propriétaire : $name';
  }

  @override
  String get portClosedNote => 'Ce port est fermé. Son historique reste en lecture seule.';

  @override
  String get portAbout => 'À propos de ce port';

  @override
  String get portPrice => 'Prix';

  @override
  String get portNoFixedPrice => 'Pas de prix fixe';

  @override
  String get portHiringOpen => 'Ouvert';

  @override
  String get portHiringPaused => 'En pause';

  @override
  String get portHiringPausedButton => 'Le recrutement est en pause';

  @override
  String get portOpenRoles => 'Rôles ouverts';

  @override
  String get portAnyRole => 'Tout rôle. Dites au propriétaire comment vous pouvez aider.';

  @override
  String get portMyStatusRequest => 'Demande envoyée, en attente du propriétaire';

  @override
  String get portMyStatusCandidate => 'Vous figurez parmi les candidats';

  @override
  String get portMyStatusRejected => 'Votre demande a été refusée';

  @override
  String get portMyStatusInvited => 'Vous avez reçu une invitation pour ce port';

  @override
  String get portInvitationAccepted => 'Vous avez rejoint le port';

  @override
  String get portViewOffer => 'Voir l’offre';

  @override
  String get portRequestSent => 'Demande envoyée';

  @override
  String get portJoinTitle => 'Demander à rejoindre';

  @override
  String portJoinHint(String name) {
    return 'Le propriétaire de $name examine votre demande.';
  }

  @override
  String portJoinPrice(String currency) {
    return 'Votre prix, $currency';
  }

  @override
  String get portStatProgressHint => 'Pondérée par le niveau des tâches';

  @override
  String get portStatOpen => 'Tâches ouvertes';

  @override
  String portStatOpenHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dans le backlog',
      many: '$count dans le backlog',
      one: '$count dans le backlog',
      zero: 'Aucune dans le backlog',
    );
    return '$_temp0';
  }

  @override
  String get portStatReview => 'En attente de révision';

  @override
  String get portStatNothingWaiting => 'Rien en attente';

  @override
  String get portPaid => 'Payé';

  @override
  String portPaidOf(String paid, String total) {
    return '$paid sur $total';
  }

  @override
  String get portUpdated => 'Mis à jour';

  @override
  String get portView => 'Voir';

  @override
  String get portOpenTasksAction => 'Ouvrir les tâches';

  @override
  String get portOnlyOwnerManages => 'seul le propriétaire peut ajouter ou retirer des membres';

  @override
  String get portInviteHint => 'La personne reçoit une notification et rejoint le port après avoir accepté.';

  @override
  String get portInviteSend => 'Envoyer l’invitation';

  @override
  String portInviteSent(String name) {
    return 'Invitation envoyée à $name';
  }

  @override
  String get portUsernameHint => 'ex. : omar_haddad';

  @override
  String get portMemberTitle => 'Titre';

  @override
  String portAgreed(String amount) {
    return 'convenu : $amount';
  }

  @override
  String get portLockedUntilClose => 'bloqué jusqu’à la clôture du port';

  @override
  String portAdminOn(String name) {
    return '$name est maintenant administrateur';
  }

  @override
  String portAdminOff(String name) {
    return '$name n’est plus administrateur';
  }

  @override
  String get portRemove => 'Retirer';

  @override
  String portRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get portRemoveMessage => 'La personne perdra l’accès à ce port.';

  @override
  String portRemoved(String name) {
    return '$name retiré';
  }

  @override
  String get portPendingInvites => 'Invitations en attente';

  @override
  String portInvitedAgo(String time) {
    return 'invité $time';
  }

  @override
  String get portWaiting => 'En attente';

  @override
  String get portKeep => 'Garder';

  @override
  String get portInviteCancel => 'Annuler l’invitation';

  @override
  String portInviteCancelTitle(String name) {
    return 'Annuler l’invitation de $name ?';
  }

  @override
  String get portInviteCancelMessage => 'L’invitation ne fonctionnera plus. Vous pourrez réinviter la personne plus tard.';

  @override
  String get portInviteCancelled => 'Invitation annulée';

  @override
  String get portStageRequested => 'Demandes';

  @override
  String get portStageCandidates => 'Candidats';

  @override
  String get portStageAccepted => 'Acceptés';

  @override
  String get portStageRejected => 'Refusés';

  @override
  String get portStageRequestedEmpty => 'Aucune nouvelle demande.';

  @override
  String get portStageCandidatesEmpty => 'Aucun candidat pour le moment. Ajoutez des personnes depuis Demandes.';

  @override
  String get portStageAcceptedEmpty => 'Personne n’a encore été accepté.';

  @override
  String get portStageRejectedEmpty => 'Aucune demande refusée.';

  @override
  String get portHiringStateClosed => 'Ce port est fermé, le recrutement est terminé';

  @override
  String get portHiringStateOpen => 'Le recrutement est ouvert, chacun peut demander à rejoindre';

  @override
  String get portHiringStatePaused => 'Le recrutement est en pause, pas de nouvelles demandes';

  @override
  String get portPause => 'Mettre en pause';

  @override
  String get portPauseTitle => 'Mettre le recrutement en pause ?';

  @override
  String get portPauseMessage => 'Personne ne pourra envoyer de nouvelles demandes. Les demandes en cours restent ici.';

  @override
  String get portPauseConfirm => 'Mettre en pause';

  @override
  String get portHiringStartedToast => 'Recrutement lancé';

  @override
  String get portHiringPausedToast => 'Recrutement en pause';

  @override
  String get portApplicant => 'Postulant';

  @override
  String portRequestedOn(String date) {
    return 'Demandé le $date';
  }

  @override
  String portAsked(String amount) {
    return 'Demandé : $amount';
  }

  @override
  String portOfferBadge(String amount) {
    return 'Offre de $amount, en attente';
  }

  @override
  String get portReject => 'Refuser';

  @override
  String portRejectTitle(String name) {
    return 'Refuser $name ?';
  }

  @override
  String get portRejectMessage => 'La demande passera dans Refusés.';

  @override
  String portRejected(String name) {
    return '$name refusé';
  }

  @override
  String get portReconsiderConfirm => 'Réexaminer';

  @override
  String portReconsiderTitle(String name) {
    return 'Réexaminer $name ?';
  }

  @override
  String get portReconsiderMessage => 'La demande retournera dans Demandes.';

  @override
  String portMovedToRequested(String name) {
    return '$name remis dans Demandes';
  }

  @override
  String portCandidateTitle(String name) {
    return 'Ajouter $name aux candidats ?';
  }

  @override
  String portCandidateMessage(String role) {
    return 'A postulé comme $role.';
  }

  @override
  String portCandidateMessageOffer(String role) {
    return 'A postulé comme $role. Vous pourrez ensuite envoyer une offre.';
  }

  @override
  String portAddedCandidate(String name) {
    return '$name ajouté aux candidats';
  }

  @override
  String portAcceptTitle(String name) {
    return 'Accepter $name ?';
  }

  @override
  String portAcceptMessage(String name, String port, String role) {
    return '$name rejoindra $port en tant que $role.';
  }

  @override
  String portJoinedPort(String name, String port) {
    return '$name a rejoint $port';
  }

  @override
  String get portJoinedBadge => 'A rejoint le port';

  @override
  String get portOffer => 'Offre';

  @override
  String portOfferTitleOwner(String name) {
    return 'Offre pour $name';
  }

  @override
  String portOfferTitleCandidate(String name) {
    return 'Offre de $name';
  }

  @override
  String portOfferForRole(String applicant, String port) {
    return '$applicant pour $port';
  }

  @override
  String portOfferFrom(String name) {
    return 'De $name';
  }

  @override
  String get portOfferMake => 'Faire une offre';

  @override
  String get portOfferChange => 'Modifier l’offre';

  @override
  String get portOfferSend => 'Envoyer l’offre';

  @override
  String get portOfferSent => 'Offre envoyée';

  @override
  String get portOfferAsked => 'Demandé';

  @override
  String get portOfferYourBid => 'Votre proposition';

  @override
  String get portOfferAgreed => 'Convenu';

  @override
  String get portOfferPendingTitle => 'Offre en attente';

  @override
  String get portOfferWaiting => 'En attente de réponse';

  @override
  String portOfferWaitingFor(String name) {
    return 'En attente de la réponse de $name.';
  }

  @override
  String get portOfferClosedHint => 'Ce port est fermé : l’offre ne peut plus qu’être refusée.';

  @override
  String portOfferAcceptHint(String port) {
    return 'Acceptez pour rejoindre $port. Le montant est versé à la clôture du port.';
  }

  @override
  String get portOfferAccept => 'Accepter l’offre';

  @override
  String portOfferJoined(String port) {
    return 'Vous avez rejoint $port';
  }

  @override
  String get portOfferDeclinedToast => 'Offre refusée';

  @override
  String get portOfferWithdraw => 'Retirer';

  @override
  String get portOfferWithdrawnToast => 'Offre retirée';

  @override
  String get portOfferNone => 'Pas encore d’offre. Le propriétaire examine les candidats.';

  @override
  String get portOfferPayFirst => 'Payez d’abord le prix du port. Les offres peuvent être envoyées une fois le paiement vérifié.';

  @override
  String portOfferAmount(String currency) {
    return 'Montant, $currency';
  }

  @override
  String portOfferAvailable(String amount) {
    return 'Il reste jusqu’à $amount du prix du port.';
  }

  @override
  String get portOfferNote => 'Note';

  @override
  String get portOfferNoteHint => 'Périmètre, calendrier, jalons…';

  @override
  String get portOfferHistory => 'Historique';

  @override
  String get portOfferAccepted => 'Accepté';

  @override
  String get portOfferDeclined => 'Refusé';

  @override
  String get portOfferWithdrawn => 'Retiré';

  @override
  String get portOfferPending => 'En attente';

  @override
  String portOfferAnswered(String created, String responded) {
    return '$created, réponse le $responded';
  }

  @override
  String get portDocSearch => 'Rechercher par nom ou clé';

  @override
  String portUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Téléversement de $count…');
    return '$_temp0';
  }

  @override
  String portUploaded(String file, String key) {
    return '$file téléversé sous $key';
  }

  @override
  String portDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fichiers', many: '$count de fichiers', one: '$count fichier');
    return '$_temp0';
  }

  @override
  String get portDocEmptyTitle => 'Aucun document';

  @override
  String get portDocEmptyHint => 'Téléversez une fois des spécifications, tableurs, PDF ou images, puis discutez-en dans le chat avec leur clé.';

  @override
  String get portDocEmptyClosed => 'Ce port est fermé et n’a aucun document.';

  @override
  String portDocNoMatch(String query) {
    return 'Aucun document ne correspond à « $query ».';
  }

  @override
  String get portDocKindSheet => 'Tableur';

  @override
  String get portDocKindPdf => 'PDF';

  @override
  String portCopyKey(String key) {
    return 'Copier $key';
  }

  @override
  String portKeyCopied(String key) {
    return '$key copié, collez-le dans le chat';
  }

  @override
  String portDownload(String name) {
    return 'Télécharger $name';
  }

  @override
  String get portDocOpenFailed => 'Impossible d’ouvrir ce fichier.';

  @override
  String get portDocDeleteMessage => 'Les messages du chat qui mentionnent ce document l’afficheront comme supprimé.';

  @override
  String portDocDeleted(String name) {
    return '$name supprimé';
  }

  @override
  String get portSettingsGeneral => 'Général';

  @override
  String get portSettingsJobPost => 'Offre d’emploi';

  @override
  String get portSettingsSaved => 'Paramètres enregistrés';

  @override
  String get portPriceVerifiedHint => 'Prix fixe. L’annonce reçoit « Paiement vérifié » une fois payée.';

  @override
  String get portRolesHint => 'Séparés par des virgules. Les personnes en choisissent un en demandant à rejoindre.';

  @override
  String get portRolesPlaceholder => 'Développeur front-end, Designer';

  @override
  String get portPayment => 'Paiement';

  @override
  String portPay(String amount) {
    return 'Payer $amount';
  }

  @override
  String get portPayStarting => 'Démarrage…';

  @override
  String portPayHintVerified(String amount) {
    return '$amount payés. L’annonce affiche « Paiement vérifié ».';
  }

  @override
  String get portPayHintNothing => 'Rien n’a été payé pour ce port.';

  @override
  String get portPayHintNoPrice => 'Définissez d’abord un prix, puis payez-le pour obtenir « Paiement vérifié ».';

  @override
  String get portPayHintSave => 'Enregistrez le nouveau prix avant de payer.';

  @override
  String portPayHintPay(String amount) {
    return 'Payez $amount pour obtenir « Paiement vérifié » sur l’annonce.';
  }

  @override
  String portPaymentWaiting(String amount, String time) {
    return 'Paiement de $amount lancé $time, en attente de confirmation du système de paiement.';
  }

  @override
  String portPaymentPaidOn(String created, String paid) {
    return '$created, payé $paid';
  }

  @override
  String get portPaymentPending => 'En attente';

  @override
  String get portPaymentPaid => 'Payé';

  @override
  String get portPaymentCancelled => 'Annulé';

  @override
  String get portPaymentRefunded => 'Remboursé';

  @override
  String get portCloseHint =>
      'Marque le port comme terminé, verse à chaque membre le montant convenu et vous rembourse la part non dépensée du prix. Cette action est irréversible.';

  @override
  String get portCloseReview => 'Vérifier et clôturer';

  @override
  String get portClosedPaid => 'L’équipe a été payée. L’argent est sur son solde dans Revenus.';

  @override
  String get portTransferRefund => 'Prix non dépensé';

  @override
  String portFeeLine(String amount, String fee) {
    return '$amount, frais $fee';
  }

  @override
  String portFee(String amount) {
    return 'frais $amount';
  }

  @override
  String portCloseModalTitle(String name) {
    return 'Clôturer $name ?';
  }

  @override
  String get portCloseModalHint => 'Toutes les personnes ci-dessous sont payées sur le prix du port. Cette action est irréversible.';

  @override
  String get portCloseRefund => 'Part non dépensée du prix';

  @override
  String get portCloseNothing => 'Rien n’a été payé pour ce port, il sera seulement marqué comme terminé.';

  @override
  String portClosePaid(String amount) {
    return '$amount payés';
  }

  @override
  String portClosePaidFee(String paid, String percent, String total) {
    return '$paid payés, frais Portfly $percent % = $total';
  }

  @override
  String get portClosedToast => 'Port clôturé, l’équipe a été payée';

  @override
  String get portDangerZone => 'Zone de danger';

  @override
  String get portDeleteHint =>
      'Supprime toutes les tâches, tous les documents, le chat, les membres et les données de recrutement. Un port contenant de l’argent payé doit d’abord être clôturé.';

  @override
  String get portDeleteMessage =>
      'Toutes les tâches, tous les documents, le chat, les membres et les données de recrutement seront supprimés. Cette action est irréversible.';

  @override
  String get portDeleteConfirm => 'Supprimer le port';

  @override
  String get portUnsaved => 'Vous avez des modifications non enregistrées';

  @override
  String get portDiscard => 'Abandonner';

  @override
  String get portAnalyticsCompleted => 'Terminées';

  @override
  String portAnalyticsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches au total',
      many: '$count de tâches au total',
      one: '$count tâche au total',
    );
    return '$_temp0';
  }

  @override
  String get portAnalyticsBugs => 'Bugs ouverts';

  @override
  String get portAnalyticsNoBugs => 'Aucun bug ouvert';

  @override
  String get portAnalyticsFixBugs => 'À corriger avant la prochaine version';

  @override
  String get portNoPriceSet => 'Aucun prix défini';

  @override
  String get portAnalyticsByStatus => 'Tâches par statut';

  @override
  String get portAnalyticsByStatusHint => 'Tableau et backlog réunis';

  @override
  String get portAnalyticsWorkload => 'Charge de travail';

  @override
  String get portAnalyticsWorkloadHint => 'Tâches ouvertes par membre, pondérées par niveau';

  @override
  String portAnalyticsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ouvertes');
    return '$_temp0';
  }

  @override
  String get portAnalyticsByType => 'Tâches par type';

  @override
  String get portAnalyticsByTypeHint => 'Stories, tâches et bugs';

  @override
  String get portAnalyticsFunnel => 'Entonnoir de recrutement';

  @override
  String get portAnalyticsFunnelHint => 'Postulants par étape';

  @override
  String get portStatusReviewTask => 'Révision';

  @override
  String get portTypeStories => 'Stories';

  @override
  String get portTypeBugs => 'Bugs';

  @override
  String get portCreateDiscardTitle => 'Abandonner ce port ?';

  @override
  String get portCreateDiscardHint => 'Ce que vous avez saisi ne sera pas enregistré.';

  @override
  String get portCreateDiscard => 'Abandonner';

  @override
  String get portStepBasicsTitle => 'De quoi parle ce port ?';

  @override
  String get portStepBasicsHint => 'Donnez-lui un nom clair et décrivez l’objectif.';

  @override
  String get portStepTermsTitle => 'Prix et échéance';

  @override
  String get portStepTermsHint => 'Vous pourrez modifier les deux plus tard.';

  @override
  String get portStepTeamTitle => 'Qui peut le voir ?';

  @override
  String get portStepTeamHint => 'Choisissez la visibilité et les rôles recherchés.';

  @override
  String portStepOf(String step, String total) {
    return 'Étape $step sur $total';
  }

  @override
  String get portNext => 'Suivant';

  @override
  String get portPreview => 'Aperçu';

  @override
  String portInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Dans $count jours', one: 'Dans 1 jour');
    return '$_temp0';
  }

  @override
  String get portRolesLabel => 'Rôles recherchés';

  @override
  String get portRoleAdd => 'Ajouter un rôle';

  @override
  String get portRoleRemove => 'Retirer le rôle';

  @override
  String portInvitedTo(String port) {
    return 'Vous êtes invité à $port';
  }

  @override
  String get portsAssignedToMe => 'Qui me sont assignées';

  @override
  String get portsDueSoon => 'Échéance proche';

  @override
  String get portsNoMyTasks => 'Aucune tâche ouverte ne vous est assignée.';

  @override
  String get portsSelectHint => 'Sélectionnez un port pour voir son résumé et l’ouvrir.';

  @override
  String get portYourRole => 'Votre rôle';

  @override
  String get portProfessions => 'Métiers';

  @override
  String get portSkills => 'Compétences';

  @override
  String get portProfessionsSearch => 'Rechercher des métiers…';

  @override
  String get portSkillsSearch => 'Rechercher des compétences…';

  @override
  String get portTagsAddMore => 'Ajouter d’autres…';

  @override
  String portProfessionsLimit(String max) {
    return '$max métiers au maximum';
  }

  @override
  String portSkillsLimit(String max) {
    return '$max compétences au maximum';
  }

  @override
  String portProfessionsEmpty(String query) {
    return 'Aucun métier pour « $query »';
  }

  @override
  String portSkillsEmpty(String query) {
    return 'Aucune compétence ne correspond à « $query »';
  }

  @override
  String portTagRemove(String name) {
    return 'Retirer $name';
  }

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get theme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsProfileHint => 'Photo, nom, bio et préférences de travail.';

  @override
  String get settingsSecurity => 'Sécurité';

  @override
  String get settingsSecurityHint => 'Mot de passe, connexion en deux étapes, téléphone et appareils.';

  @override
  String get settingsBilling => 'Offre et limites';

  @override
  String get settingsBillingHint => 'Votre offre, votre utilisation et ce qu’apporte Premium.';

  @override
  String get settingsPlanFree => 'Gratuite';

  @override
  String get settingsPlanTitle => 'Votre offre';

  @override
  String get settingsCurrentPlan => 'Offre actuelle';

  @override
  String get settingsPlanFreeHint => 'Premium offre plus de demandes et de ports par jour, une équipe plus grande et une place en tête de la recherche.';

  @override
  String get settingsPaymentSoon => 'Le paiement en ligne arrive bientôt.';

  @override
  String get settingsCompare => 'Gratuite vs Premium';

  @override
  String get settingsCompareHint =>
      'Les limites quotidiennes portent sur les dernières 24 heures. Rien n’est supprimé à la fin de Premium : vous ne pouvez simplement plus rien ajouter au-delà des limites gratuites.';

  @override
  String get settingsUnlimited => 'Illimité';

  @override
  String get settingsLimitActivePorts => 'Ports actifs';

  @override
  String get settingsStorageByPort => 'Stockage par port';

  @override
  String get settingsStorageHint => 'L\'espace occupé par vos ports, port par port.';

  @override
  String settingsStorageOf(String size) {
    return 'sur $size';
  }

  @override
  String get settingsStorageChatImagesTitle => 'Images du chat';

  @override
  String settingsStorageUpsell(String size) {
    return 'Premium vous donne $size.';
  }

  @override
  String get settingsStorageEmpty => 'Aucun fichier pour l\'instant';

  @override
  String get settingsStorageEmptyHint => 'Les documents et images du chat de vos ports apparaissent ici, quel que soit l\'auteur de l\'envoi.';

  @override
  String get settingsSeePremium => 'Découvrir Premium';

  @override
  String get settingsStorageByPortHint =>
      'Les fichiers de tous vos ports comptent dans votre stockage, quel que soit l\'auteur de l\'envoi. Les ports terminés comptent aussi — supprimez les fichiers dont vous n\'avez plus besoin.';

  @override
  String settingsStorageChatImages(String size) {
    return 'images du chat $size';
  }

  @override
  String get settingsLimitDailyPorts => 'Nouveaux ports par jour';

  @override
  String get settingsLimitMembers => 'Membres par port';

  @override
  String get settingsLimitStorage => 'Stockage';

  @override
  String get settingsLimitInvites => 'Invitations par jour';

  @override
  String get settingsLimitRequests => 'Demandes par jour';

  @override
  String get settingsLimitOpenRequests => 'Demandes en attente simultanées';

  @override
  String get settingsLimitProjects => 'Réalisations';

  @override
  String get settingsLimitPhotos => 'Photos par réalisation';

  @override
  String get settingsLimitFeatured => 'Réalisations en vedette';

  @override
  String get settingsLimitSkills => 'Compétences';

  @override
  String get settingsLimitAnalyticsDays => 'Historique des statistiques du profil';

  @override
  String get settingsPerkTop => 'En tête des listes de postulants';

  @override
  String get settingsPerkSearch => 'Mieux classé dans la recherche de spécialistes';

  @override
  String get settingsUsagePorts => 'Nouveaux ports, 24 h';

  @override
  String get settingsUsageRequests => 'Demandes, 24 h';

  @override
  String get settingsUsageOpenRequests => 'Demandes en attente';

  @override
  String get settingsUsageInvites => 'Invitations, 24 h';

  @override
  String get settingsUploadPhoto => 'Téléverser une photo';

  @override
  String get settingsRemovePhoto => 'Retirer';

  @override
  String get settingsRemovePhotoTitle => 'Retirer la photo de profil ?';

  @override
  String get settingsRemovePhotoMessage => 'Vos initiales s’afficheront à la place.';

  @override
  String get settingsPhotoHint => 'Recadrage carré, au moins 400×400 px. JPEG, PNG ou WebP.';

  @override
  String get settingsPhotoUpdated => 'Photo mise à jour';

  @override
  String get settingsPhotoRemoved => 'Photo retirée';

  @override
  String get settingsVerifiedName => 'Vérifié avec vos documents : contactez l’assistance pour modifier votre nom.';

  @override
  String get settingsBio => 'Bio';

  @override
  String get settingsBioHint => 'Compétences, expérience et formation se trouvent dans votre portfolio.';

  @override
  String get settingsBirthday => 'Date de naissance';

  @override
  String get settingsTimezone => 'Fuseau horaire';

  @override
  String get settingsNothingFound => 'Aucun résultat';

  @override
  String get settingsOpenToWorkHint =>
      'Affiché sur votre profil public : les clients et les propriétaires de port voient que vous acceptez de nouvelles missions.';

  @override
  String get settingsPasswordHintNever => 'Utilisez un mot de passe robuste que vous n’utilisez nulle part ailleurs.';

  @override
  String settingsPasswordChangedAgo(String ago) {
    return 'Dernière modification $ago.';
  }

  @override
  String get settingsCurrentPassword => 'Mot de passe actuel';

  @override
  String get settingsOtherDevicesSignedOut => 'Les autres appareils seront déconnectés.';

  @override
  String get settingsPasswordChanged => 'Mot de passe modifié. Les autres appareils ont été déconnectés.';

  @override
  String get settingsEnabled => 'Activé';

  @override
  String get settingsConnected => 'Connecté';

  @override
  String get settingsSetUp => 'Configurer';

  @override
  String get settingsDisable => 'Désactiver';

  @override
  String get settingsChange => 'Modifier';

  @override
  String get settingsConnect => 'Connecter';

  @override
  String get settingsDisconnect => 'Déconnecter';

  @override
  String get settingsConfirm => 'Confirmer';

  @override
  String get settingsTotpOnHint => 'Activée : la connexion demande un code de votre application.';

  @override
  String get settingsTotpOffHint => 'Codes de Google Authenticator, 1Password, Aegis…';

  @override
  String get settingsTotpSetupTitle => 'Configurer l’application d’authentification';

  @override
  String get settingsTotpDisableTitle => 'Désactiver l’application d’authentification ?';

  @override
  String get settingsTotpScan => 'Scannez le code QR avec votre application d’authentification, puis saisissez le code à 6 chiffres affiché.';

  @override
  String get settingsOpenAuthenticator => 'Ouvrir l’application d’authentification';

  @override
  String get settingsManualKey => 'Impossible de scanner ? Saisissez cette clé manuellement';

  @override
  String get settingsKeyCopied => 'Clé copiée';

  @override
  String get settingsAppCode => 'Code de l’application';

  @override
  String get settingsConfirmPassword => 'Confirmez votre mot de passe';

  @override
  String get settingsTurnOn => 'Activer';

  @override
  String get settingsTotpOff => 'L’application d’authentification est désactivée.';

  @override
  String get settingsRecoveryTitle => 'Enregistrez vos codes de récupération';

  @override
  String get settingsRecoveryHint =>
      'Chaque code ne fonctionne qu’une fois. Conservez-les en lieu sûr : si vous oubliez votre mot de passe, un code le réinitialise et désactive l’authentificateur.';

  @override
  String get settingsCodesCopied => 'Codes copiés';

  @override
  String get settingsSavedThem => 'Je les ai enregistrés';

  @override
  String get settingsPhoneTelegram => 'Téléphone et Telegram';

  @override
  String settingsPhoneOnHint(String phone) {
    return '$phone : sert à vous connecter ; les codes et la réinitialisation du mot de passe arrivent sur Telegram.';
  }

  @override
  String get settingsPhoneOffHint => 'Liez votre téléphone via notre bot Telegram pour vous connecter avec et réinitialiser votre mot de passe.';

  @override
  String get settingsLinkPhoneTitle => 'Lier un numéro de téléphone';

  @override
  String get settingsPhoneNumber => 'Numéro de téléphone';

  @override
  String settingsPhoneCodeWaiting(String phone) {
    return 'Si $phone est confirmé dans notre bot Telegram, le code vous attend dans ce Telegram.';
  }

  @override
  String get settingsBotStep => 'Pas de code ? Confirmez votre numéro dans le bot : ouvrez-le, appuyez sur « Envoyer mon numéro », puis renvoyez le code.';

  @override
  String get settingsOpenBot => 'Ouvrir le bot Telegram';

  @override
  String get settingsChangeNumber => 'Changer de numéro';

  @override
  String settingsResendIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Renvoyer dans $seconds secondes',
      many: 'Renvoyer dans $seconds de secondes',
      one: 'Renvoyer dans $seconds seconde',
    );
    return '$_temp0';
  }

  @override
  String get settingsPhoneLinked => 'Téléphone et Telegram connectés.';

  @override
  String get settingsPhoneUnlinked => 'Téléphone et Telegram déconnectés.';

  @override
  String get settingsUnlinkPhoneTitle => 'Déconnecter le téléphone et Telegram ?';

  @override
  String get settingsUnlinkPhoneHint =>
      'Vous ne pourrez plus vous connecter avec ce numéro, et les codes de connexion et la réinitialisation du mot de passe n’arriveront plus sur Telegram.';

  @override
  String get settingsProofConfirmWith => 'Confirmez votre identité avec';

  @override
  String get settingsProofTelegramOption => 'Telegram actuel';

  @override
  String get settingsProofTelegramLabel => 'Code de votre Telegram actuel';

  @override
  String get settingsProofTelegramHint => 'Nous l’avons envoyé au Telegram lié à ce compte.';

  @override
  String get settingsProofTotpHint => 'Ouvrez votre application d’authentification et saisissez le code à 6 chiffres.';

  @override
  String get settingsProofSessionOption => 'J’ai perdu mon Telegram';

  @override
  String get settingsProofSessionHint => 'Aucun code requis. Cela ne fonctionne que sur un appareil connecté depuis un moment.';

  @override
  String get settingsSessions => 'Sessions actives';

  @override
  String settingsSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Connecté sur $count appareils',
      many: 'Connecté sur $count d’appareils',
      one: 'Connecté sur $count appareil',
    );
    return '$_temp0';
  }

  @override
  String settingsSessionTooNew(String date) {
    return 'Pour votre sécurité, cet appareil pourra déconnecter les autres appareils à partir du $date. Vous pouvez toujours vous déconnecter de celui-ci.';
  }

  @override
  String get settingsThisDevice => 'Cet appareil';

  @override
  String get settingsThisDeviceName => 'cet appareil';

  @override
  String get settingsUnknownDevice => 'Appareil inconnu';

  @override
  String get settingsUnknownLocation => 'Lieu inconnu';

  @override
  String get settingsActiveNow => 'Actif maintenant';

  @override
  String get settingsSignOut => 'Déconnecter';

  @override
  String settingsSignOutDeviceTitle(String device) {
    return 'Déconnecter $device ?';
  }

  @override
  String get settingsSignOutDeviceMessage => 'Cet appareil devra se reconnecter.';

  @override
  String get settingsDeviceSignedOut => 'Appareil déconnecté.';

  @override
  String get settingsSignOutOthers => 'Déconnecter les autres';

  @override
  String get settingsSignOutOthersTitle => 'Déconnecter les autres appareils ?';

  @override
  String settingsSignOutOthersMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres appareils devront se reconnecter. Votre session reste ouverte ici.',
      many: '$count d’autres appareils devront se reconnecter. Votre session reste ouverte ici.',
      one: '$count autre appareil devra se reconnecter. Votre session reste ouverte ici.',
    );
    return '$_temp0';
  }

  @override
  String get settingsOthersSignedOut => 'Autres appareils déconnectés.';

  @override
  String get settingsSignOutEverywhere => 'Se déconnecter partout';

  @override
  String get settingsSignOutEverywhereTitle => 'Se déconnecter partout ?';

  @override
  String get settingsSignOutEverywhereMessage => 'Tous les appareils seront déconnectés, y compris celui-ci. Vous devrez vous reconnecter.';

  @override
  String get settingsActivity => 'Activité de connexion récente';

  @override
  String get settingsNoActivity => 'Aucune activité';

  @override
  String get settingsEventReset => 'Réinitialisation du mot de passe';

  @override
  String get settingsResultSuccess => 'Réussie';

  @override
  String get settingsResultFailed => 'Échouée';

  @override
  String get settingsResultIncomplete => 'Non terminée';

  @override
  String get settingsUsernameChange => 'Changer le nom d’utilisateur';

  @override
  String get settingsUsernameNew => 'Nouveau nom d’utilisateur';

  @override
  String get settingsUsernameRule => 'Vous pouvez le changer une fois par mois.';

  @override
  String get settingsUsernameWarning => 'Vous pouvez le changer une fois par mois. Les liens avec l’ancien nom ne fonctionneront plus.';

  @override
  String settingsUsernameNext(String date) {
    return 'Vous pourrez le changer à nouveau le $date.';
  }

  @override
  String get settingsUsernameVerified => 'Les comptes vérifiés ne peuvent pas changer leur nom d’utilisateur.';

  @override
  String get settingsUsernameChanged => 'Nom d’utilisateur modifié.';

  @override
  String settingsUsernameConfirmTitle(String username) {
    return 'Changer le nom d’utilisateur en @$username ?';
  }

  @override
  String get settingsUsernameConfirmHint => 'Vous ne pourrez plus le changer pendant 30 jours.';

  @override
  String get settingsDesktop => 'Sur cet ordinateur';

  @override
  String get settingsDesktopAlerts => 'Afficher les notifications à l’écran';

  @override
  String get settingsDesktopAlertsHint => 'Nouveaux messages, tâches et demandes. La discussion ouverte reste silencieuse.';

  @override
  String get settingsDesktopTray => 'Rester actif après la fermeture';

  @override
  String get settingsDesktopTrayHint => 'La fenêtre se ferme, l’icône près de l’horloge reste.';

  @override
  String get settingsDesktopAutostart => 'Ouvrir au démarrage de l’ordinateur';

  @override
  String settingsDesktopVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsDesktopTimer => 'Minuteur au-dessus des autres fenêtres';

  @override
  String get settingsDesktopTimerHint =>
      'Pendant que votre minuteur tourne, une petite horloge reste à l\'écran. Déplacez-la où vous voulez et changez de tâche depuis elle.';

  @override
  String get taskScreenTitle => 'Mes tâches';

  @override
  String get taskScopeMine => 'Les miennes';

  @override
  String get taskEditTitle => 'Modifier la tâche';

  @override
  String get taskCreate => 'Créer la tâche';

  @override
  String get taskDone => 'Terminé';

  @override
  String taskProgressHint(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(total, locale: localeName, other: '$total tâches', many: '$total de tâches', one: '$total tâche');
    return 'Terminées : $done sur $_temp0';
  }

  @override
  String taskPriorityOf(String name) {
    return 'Priorité : $name';
  }

  @override
  String taskLevelOf(String name) {
    return 'Niveau : $name';
  }

  @override
  String get taskTabActive => 'Actives';

  @override
  String get taskTabDoing => 'En cours';

  @override
  String get taskTabDone => 'Terminées';

  @override
  String get taskAllPorts => 'Tous les ports';

  @override
  String taskFilterOverdue(String count) {
    return 'En retard · $count';
  }

  @override
  String get taskFilterHigh => 'Priorité haute';

  @override
  String get taskClearFilters => 'Effacer les filtres';

  @override
  String get taskQuickAddHint => 'Ajouter une tâche… appuyez sur Entrée';

  @override
  String taskAdded(String key) {
    return '$key ajoutée';
  }

  @override
  String taskDragToReorder(String key) {
    return 'Déplacer $key : faites glisser';
  }

  @override
  String get taskEmptyTitle => 'Rien ici';

  @override
  String get taskEmptyFiltered => 'Aucune tâche ne correspond à ces filtres.';

  @override
  String get taskEmptyCalm => 'Aucune tâche dans cette vue. Profitez du calme.';

  @override
  String get taskEmptyTeam => 'Les tâches des ports que vous possédez ou gérez apparaîtront ici.';

  @override
  String get taskEmptyMine => 'Les tâches qui vous sont assignées dans vos ports apparaîtront ici.';

  @override
  String get taskUpdated => 'Mis à jour';

  @override
  String get taskUnassigned => 'Non assignée';

  @override
  String get taskFieldLevel => 'Niveau';

  @override
  String get taskFieldAssignees => 'Assignés';

  @override
  String get taskFieldPlace => 'Ajouter à';

  @override
  String get taskTitleHint => 'ex. : ajouter un bouton « Réessayer » aux paiements échoués';

  @override
  String get taskDescriptionHint => 'Détails, liens, critères d’acceptation…';

  @override
  String get taskPlaceBoardHint => 'Directement sur le tableau';

  @override
  String get taskPlaceBacklogHint => 'À planifier pour plus tard';

  @override
  String get taskNoPorts => 'Aucun port';

  @override
  String get taskNoPortsHint => 'Les tâches vivent dans les ports que vous possédez ou gérez. Créez d’abord un port.';

  @override
  String taskDeleteTitle(String key) {
    return 'Supprimer $key ?';
  }

  @override
  String get taskDeleteMessage => 'La tâche sera supprimée du port pour toute l’équipe. Cette action est irréversible.';

  @override
  String get taskDeleted => 'Tâche supprimée';

  @override
  String get taskPortClosedNote => 'Ce port est fermé : ses tâches sont en lecture seule.';

  @override
  String get taskReadOnlyNote => 'Seuls le propriétaire du port, un administrateur ou une personne assignée peuvent modifier cette tâche.';

  @override
  String get taskResume => 'Reprendre';

  @override
  String get taskPause => 'Mettre en pause';

  @override
  String get taskReopen => 'Rouvrir';

  @override
  String get taskYourTimer => 'Votre minuteur';

  @override
  String get taskTimeSpent => 'Temps passé';

  @override
  String taskTotalSpent(String time) {
    return '$time au total';
  }

  @override
  String get taskNoTimeTracked => 'Aucun temps suivi pour le moment.';

  @override
  String get taskTimerDoneHint => 'Cette tâche est terminée. Rouvrez-la pour suivre le temps.';

  @override
  String get taskTimerReviewHint => 'Cette tâche est en révision. Le suivi du temps reprend quand elle repasse « En cours ».';

  @override
  String taskSpentMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String taskSpentHours(String hours) {
    return '$hours h';
  }

  @override
  String taskBoardSummary(String done, String open) {
    return '$open ouvertes · $done terminées';
  }

  @override
  String taskBacklogSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches ouvertes pas encore dans Tâches',
      many: '$count de tâches ouvertes pas encore dans Tâches',
      one: '$count tâche ouverte pas encore dans Tâches',
    );
    return '$_temp0';
  }

  @override
  String get taskBacklogPlanHint => 'le propriétaire du port et les administrateurs planifient ce qui passe dans Tâches';

  @override
  String get taskBacklogEmpty => 'Le backlog est vide. Toutes les tâches sont dans Tâches.';

  @override
  String get taskMoveTo => 'Déplacer vers…';

  @override
  String get taskMoveToBoard => 'Déplacer vers Tâches';

  @override
  String taskMovedToBoard(String key) {
    return '$key déplacé vers Tâches';
  }

  @override
  String get taskEmptyTodo => 'Rien à faire. Déplacez des tâches du backlog ou ajoutez-en une nouvelle.';

  @override
  String get taskEmptyProgress => 'Rien en cours.';

  @override
  String get taskEmptyReview => 'Rien n’attend de révision.';

  @override
  String get taskEmptyDone => 'Rien de terminé pour le moment.';

  @override
  String get taskPeriodWeek => 'Cette semaine';

  @override
  String get taskPeriodMonth => 'Ce mois-ci';

  @override
  String get taskPeriodAll => 'Depuis toujours';

  @override
  String get taskPeriodTodayHint => 'Depuis minuit';

  @override
  String get taskPeriodWeekHint => 'Depuis lundi';

  @override
  String get taskPeriodMonthHint => 'Depuis le 1er';

  @override
  String get taskPeriodAllHint => 'Depuis le début du port';

  @override
  String get taskTimersMember => 'Membre';

  @override
  String get taskTimersEveryone => 'Tout le monde';

  @override
  String get taskTimersOnlyYours => 'Seul votre propre temps est affiché ici';

  @override
  String get taskTimersTracked => 'Temps suivi';

  @override
  String get taskTimersRunning => 'En cours';

  @override
  String taskTimersRunningHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'minuteurs en cours', many: 'minuteurs en cours', one: 'minuteur en cours');
    return '$_temp0';
  }

  @override
  String get taskTimersNobody => 'Personne ne suit de temps';

  @override
  String taskTimersTasksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tâches avec du temps suivi',
      many: 'tâches avec du temps suivi',
      one: 'tâche avec du temps suivi',
    );
    return '$_temp0';
  }

  @override
  String get taskTimersPeople => 'Personnes';

  @override
  String get taskTimersPeopleHint => 'temps suivi';

  @override
  String get taskTimersEntries => 'Entrées';

  @override
  String get taskTimersEntriesHint => 'périodes de travail';

  @override
  String get taskTimersLive => 'En direct, mise à jour chaque seconde';

  @override
  String get taskTimersNoneRunning => 'Aucun minuteur en cours. Ouvrez une tâche et appuyez sur Démarrer pour suivre le temps.';

  @override
  String get taskTimersByMember => 'Par membre';

  @override
  String get taskTimersByTask => 'Par tâche';

  @override
  String get taskTimersNothing => 'Aucun temps suivi sur cette période.';

  @override
  String get taskTimersLog => 'Journal du temps';

  @override
  String get taskTimersLogHint => 'Chaque démarrage et chaque pause, du plus récent au plus ancien';

  @override
  String get taskTimersLogEmpty => 'Aucun temps suivi';

  @override
  String get taskTimersLogEmptyHint => 'Ouvrez une tâche sur le tableau et appuyez sur Démarrer. Chaque période de travail apparaît ici.';

  @override
  String get taskTimersNow => 'maintenant';

  @override
  String get commonHigh => 'Haute';

  @override
  String get commonMedium => 'Moyenne';

  @override
  String get commonLow => 'Basse';

  @override
  String get taskLevelEasy => 'Facile';

  @override
  String get taskLevelNormal => 'Normal';

  @override
  String get taskLevelHard => 'Difficile';

  @override
  String get taskTypeStory => 'Story';

  @override
  String get commonTask => 'Tâche';

  @override
  String get taskTypeBug => 'Bug';

  @override
  String get taskFilters => 'Filtres';

  @override
  String get taskViewTable => 'Tableau';

  @override
  String get taskViewBoard => 'Kanban';

  @override
  String get taskTimerRunning => 'Votre minuteur tourne';

  @override
  String get taskTimerLong => 'Votre minuteur tourne toujours — mettez-le en pause si vous avez arrêté';

  @override
  String get taskTeamWorking => 'L\'équipe travaille en ce moment';

  @override
  String get taskSortByPriority => 'Trier par priorité';

  @override
  String get taskSortConfirmTitle => 'Trier par priorité ?';

  @override
  String get taskSortConfirmText =>
      'Les tâches de cette liste passent dans l\'ordre Haute → Moyenne → Basse. Votre ordre manuel est remplacé — vous pourrez les déplacer à nouveau ensuite.';

  @override
  String get taskSort => 'Trier';

  @override
  String get taskSorted => 'Trié par priorité';

  @override
  String taskSpentYears(String years) {
    return '$years a';
  }

  @override
  String taskSpentMonths(String months) {
    return '$months mois';
  }

  @override
  String taskSpentDays(String days) {
    return '$days j';
  }

  @override
  String taskSpentSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get taskByStatus => 'Par statut';

  @override
  String get taskByPriority => 'Par priorité';

  @override
  String get taskByPort => 'Par port';

  @override
  String get taskSelectHint => 'Sélectionnez une tâche pour voir ses détails.';

  @override
  String get taskByPerson => 'Par personne';

  @override
  String taskPersonStat(String open, String percent) {
    return '$open ouvertes · $percent % effectué';
  }

  @override
  String get taskBoardNoPorts => 'Le kanban affiche les ports ouverts dont vous êtes propriétaire ou administrateur.';

  @override
  String get taskAddImages => 'Ajouter des images';

  @override
  String taskImageNumber(String number) {
    return 'Image $number';
  }

  @override
  String taskImagesHint(String count) {
    return 'Jusqu’à $count images.';
  }

  @override
  String taskImagesLimit(String count) {
    return 'Une tâche peut contenir jusqu’à $count images.';
  }

  @override
  String taskCreatedImagesFailed(String key, String reason) {
    return '$key créée, mais certaines images n’ont pas été téléversées : $reason';
  }

  @override
  String taskSavedImagesFailed(String reason) {
    return 'Enregistré, mais certaines images n’ont pas été mises à jour : $reason';
  }

  @override
  String get taskImagesOnly => 'Seules les images peuvent être jointes : téléversez les autres fichiers dans Documents.';

  @override
  String get timerPanelPaused => 'En pause';

  @override
  String get timerPanelMyTasks => 'Mes tâches';

  @override
  String get timerPanelNoTasks => 'Aucune autre tâche ouverte';

  @override
  String get timerPanelOpen => 'Ouvrir la tâche';
}
