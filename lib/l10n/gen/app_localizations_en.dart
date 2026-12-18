// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutConfirm => 'Log out of Portfly on this device?';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginHint => 'Sign in with your username or phone number';

  @override
  String get loginField => 'Username or phone';

  @override
  String get password => 'Password';

  @override
  String get passwordRepeat => 'Repeat password';

  @override
  String get passwordsDiffer => 'Passwords don\'t match';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get noAccount => 'New to Portfly?';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get verifyTitle => 'Confirm it\'s you';

  @override
  String get methodTelegram => 'Telegram';

  @override
  String get methodTotp => 'Authenticator app';

  @override
  String get verifyTelegramHint => 'Enter the code we sent to your Telegram';

  @override
  String get verifyTotpHint => 'Enter the code from your authenticator app';

  @override
  String get code => 'Code';

  @override
  String get resendCode => 'Send the code again';

  @override
  String get codeSent => 'Code sent';

  @override
  String get useAnotherLogin => 'Use another account';

  @override
  String get signupTitle => 'Join Portfly';

  @override
  String get signupHint => 'Find work, build a team and show your portfolio';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get resetTitle => 'Reset your password';

  @override
  String get resetHint => 'We\'ll send a code to the Telegram linked to your account';

  @override
  String get resetCodeHint => 'Enter the code from Telegram. If you use an authenticator app, enter a recovery code instead: the app will be turned off.';

  @override
  String get sendCode => 'Send code';

  @override
  String get newPassword => 'New password';

  @override
  String get authenticatorCode => 'Authenticator code';

  @override
  String get changePassword => 'Change password';

  @override
  String get passwordChanged => 'Password changed. You can sign in now.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get errNetwork => 'No connection to the server. Check your internet.';

  @override
  String get errUnauthorized => 'Your session has expired. Please sign in again.';

  @override
  String get errForbidden => 'You don\'t have access to this.';

  @override
  String get errNotFound => 'Not found.';

  @override
  String get errTooManyRequests => 'Too many requests. Please wait a little.';

  @override
  String get errServer => 'The server is having trouble. Please try again soon.';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get search => 'Search';

  @override
  String get loading => 'Loading…';

  @override
  String get showMore => 'Show more';

  @override
  String get language => 'Language';

  @override
  String get minimize => 'Minimize';

  @override
  String get maximize => 'Maximize';

  @override
  String get restoreDown => 'Restore down';

  @override
  String get navPorts => 'Ports';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navMessages => 'Messages';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navSettings => 'Settings';

  @override
  String get navProfile => 'Profile';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count minutes ago', one: '1 minute ago');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hours ago', one: '1 hour ago');
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days ago', one: '1 day ago');
    return '$_temp0';
  }

  @override
  String get phoneRequiredTitle => 'Verify your phone';

  @override
  String get phoneRequiredAction => 'Open security settings';

  @override
  String get dateClear => 'Clear';

  @override
  String get dateToday => 'Today';

  @override
  String get datePreviousMonth => 'Previous month';

  @override
  String get dateNextMonth => 'Next month';

  @override
  String get commonUsername => 'Username';

  @override
  String get commonAgreedAmount => 'Agreed amount';

  @override
  String get commonPaymentVerified => 'Payment verified';

  @override
  String commonMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count members', one: '1 member');
    return '$_temp0';
  }

  @override
  String commonDueDate(String date) {
    return 'Due $date';
  }

  @override
  String get commonOpenPort => 'Open port';

  @override
  String get commonRequestToJoin => 'Request to join';

  @override
  String get commonRole => 'Role';

  @override
  String get commonEGFrontendEngineer => 'e.g. Frontend engineer';

  @override
  String get commonMessage => 'Message';

  @override
  String get commonWhyYouAreA => 'Why you are a good fit: experience, availability, links';

  @override
  String get commonNoPhoneEMail => 'No phone, e-mail or Telegram. You talk in the port chat once accepted.';

  @override
  String commonPortPricePrice(String price) {
    return 'Port price: $price';
  }

  @override
  String get commonDeliveryTime => 'Delivery time';

  @override
  String get commonDaysEG14 => 'Days, e.g. 14';

  @override
  String get commonSendRequest => 'Send request';

  @override
  String get commonAll => 'All';

  @override
  String get commonOpenToWork => 'Open to work';

  @override
  String get commonPort => 'Port';

  @override
  String get commonPriority => 'Priority';

  @override
  String get commonStatus => 'Status';

  @override
  String get commonToDo => 'To do';

  @override
  String get commonInProgress => 'In progress';

  @override
  String get commonDone => 'Done';

  @override
  String get commonAddToCandidates => 'Add to candidates';

  @override
  String get commonAccept => 'Accept';

  @override
  String get commonDecline => 'Decline';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonManage => 'Manage';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonMembers => 'Members';

  @override
  String get commonOwner => 'Owner';

  @override
  String get commonMember => 'Member';

  @override
  String get commonNoDescriptionYet => 'No description yet.';

  @override
  String get commonCompleted => 'Completed';

  @override
  String get commonAll2 => 'All';

  @override
  String get commonNotSet => 'Not set';

  @override
  String get commonUpload => 'Upload';

  @override
  String get commonOverview => 'Overview';

  @override
  String get commonAnalytics => 'Analytics';

  @override
  String get commonType => 'Type';

  @override
  String get commonImage => 'Image';

  @override
  String get commonTitle => 'Title';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonDocument => 'Document';

  @override
  String commonPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count people', one: '1 person');
    return '$_temp0';
  }

  @override
  String get commonTrafficSources => 'Traffic sources';

  @override
  String get commonNewPort => 'New port';

  @override
  String get commonInReview => 'In review';

  @override
  String commonDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days', one: '1 day');
    return '$_temp0';
  }

  @override
  String get commonDueDate2 => 'Due date';

  @override
  String get commonNoDueDate => 'No due date';

  @override
  String get commonTeam => 'Team';

  @override
  String get commonProgress => 'Progress';

  @override
  String get commonYou => 'You';

  @override
  String get commonInviteMember => 'Invite member';

  @override
  String get commonStart => 'Start';

  @override
  String commonDeleteName(String name) {
    return 'Delete $name?';
  }

  @override
  String get commonCloseAndPayOut => 'Close and pay out';

  @override
  String get commonSignIn => 'Sign-in';

  @override
  String get commonNewTask => 'New task';

  @override
  String get commonBacklog => 'Backlog';

  @override
  String get lightTheme => 'Light theme';

  @override
  String get darkTheme => 'Dark theme';

  @override
  String get fullScreen => 'Full screen';

  @override
  String get exitFullScreen => 'Exit full screen';

  @override
  String get portfolioBadgeVerified => 'Verified with documents';

  @override
  String get portfolioBadgePremium => 'Premium member';

  @override
  String get homePlanPremium => 'Premium';

  @override
  String homePremiumUntil(String date) {
    return 'Active until $date';
  }

  @override
  String confirmSolve(String problem) {
    return 'Solve to confirm: $problem';
  }

  @override
  String get confirmAnswer => 'Answer';

  @override
  String get trayOpen => 'Open Portfly';

  @override
  String get trayQuit => 'Quit';

  @override
  String get desktopStillRunning => 'Portfly is still running';

  @override
  String get desktopStillRunningHint => 'New messages will show up here. To close it completely, use the icon near the clock.';

  @override
  String updateAvailable(String version) {
    return 'Portfly $version is available';
  }

  @override
  String updateInstall(String version) {
    return 'Install $version';
  }

  @override
  String updateDownloading(String percent) {
    return 'Downloading $percent%';
  }

  @override
  String get updateInstalling => 'Installing…';

  @override
  String get updateDownloadingPlain => 'Downloading…';

  @override
  String get updateFailed => 'Couldn\'t install the update. Try again or download it from portfly.me/download.';

  @override
  String get chatSearchHint => 'Search ports and members';

  @override
  String get chatNoConversations => 'No conversations yet.';

  @override
  String chatNoMatches(String query) {
    return 'No conversations match “$query”.';
  }

  @override
  String get chatNoConversationsTitle => 'No conversations yet';

  @override
  String get chatNoConversationsHint => 'Every port has a team chat. Create a port or join one to start talking with the team.';

  @override
  String get chatPickTitle => 'Choose a conversation';

  @override
  String get chatPickHint => 'Pick a port on the left to open its chat.';

  @override
  String get chatCompleted => 'Completed';

  @override
  String get chatNoMessagesYet => 'No messages yet';

  @override
  String get chatDeletedUser => 'Deleted user';

  @override
  String get chatPhoto => 'Photo';

  @override
  String chatPhotoFrom(String name) {
    return 'Photo from $name';
  }

  @override
  String get chatPhotoFromYou => 'Photo from you';

  @override
  String get chatImageFailed => 'The image could not be loaded.';

  @override
  String get chatEdited => 'edited';

  @override
  String get chatEditing => 'Editing message';

  @override
  String get chatReply => 'Reply';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatCancelReply => 'Cancel reply';

  @override
  String get chatWriteHint => 'Write a message…';

  @override
  String get chatSend => 'Send';

  @override
  String get chatAttachImage => 'Attach image';

  @override
  String get chatRemoveImage => 'Remove image';

  @override
  String get chatImages => 'Images';

  @override
  String get chatLoadOlder => 'Load older messages';

  @override
  String get chatNoMessages => 'No messages.';

  @override
  String get chatSayHello => 'No messages yet. Say hello!';

  @override
  String get chatClosedNote => 'This port is closed. The chat history is read-only.';

  @override
  String get chatDeleteTitle => 'Delete this message?';

  @override
  String get chatDeleteMessage => 'The message will be removed for everyone in the port.';

  @override
  String get chatMessageDeleted => 'Message deleted';

  @override
  String get chatTaskNoAccess => 'This task is not assigned to you. Only the port owner, admins and assignees can open it.';

  @override
  String chatMemberYou(String name) {
    return '$name (you)';
  }

  @override
  String chatPortDue(String date) {
    return 'Due $date';
  }

  @override
  String get chatOpenInPort => 'Open in port';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count unread messages', one: '1 unread message');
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
  String get chatAttach => 'Attach';

  @override
  String get chatAttachFile => 'Attach file';

  @override
  String get chatPaste => 'Paste from clipboard';

  @override
  String get chatCopied => 'Copied';

  @override
  String get chatCopyFailed => 'Could not copy';

  @override
  String get chatCopyText => 'Copy text';

  @override
  String get chatCopyImage => 'Copy image';

  @override
  String chatCopyFile(String name) {
    return 'Copy $name';
  }

  @override
  String get notifUnread => 'Unread';

  @override
  String get notifMarkAllRead => 'Mark all as read';

  @override
  String get notifShowOlder => 'Show older';

  @override
  String get notifCaughtUp => 'You\'re all caught up';

  @override
  String get notifCaughtUpHint => 'No unread notifications.';

  @override
  String get notifEmpty => 'No notifications yet';

  @override
  String get notifEmptyHint => 'Invitations, requests, offers and task updates will show up here.';

  @override
  String get portsSearchHint => 'Search ports';

  @override
  String get portsRoleOwner => 'Owned';

  @override
  String get portsRoleMember => 'Joined';

  @override
  String get portsEmptyTitle => 'No ports here';

  @override
  String get portsEmptyHint => 'Try another filter, or start a new port.';

  @override
  String get portStatusTrack => 'On track';

  @override
  String get portStatusRisk => 'At risk';

  @override
  String get portVisibilityPublic => 'Public';

  @override
  String get portVisibilityLink => 'Link';

  @override
  String get portVisibilityPrivate => 'Private';

  @override
  String get portVisibilityPublicHint => 'Listed in Explore, anyone can request to join';

  @override
  String get portVisibilityLinkHint => 'Not listed, anyone with the link can view and request';

  @override
  String get portVisibilityPrivateHint => 'Only your team';

  @override
  String get portRoleAdmin => 'Admin';

  @override
  String portOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count open tasks', one: '1 open task');
    return '$_temp0';
  }

  @override
  String get portNoOpenTasks => 'No open tasks';

  @override
  String get portCreateAction => 'Create port';

  @override
  String get portName => 'Name';

  @override
  String get portNameHint => 'e.g. Mobile app redesign';

  @override
  String portPriceLabel(String currency) {
    return 'Price, $currency';
  }

  @override
  String get portPriceHint => 'e.g. 1500';

  @override
  String get portOptional => 'Optional';

  @override
  String get portDescriptionHint => 'Goal, scope, links…';

  @override
  String get portVisibility => 'Visibility';

  @override
  String get portChat => 'Port chat';

  @override
  String get portTabTimers => 'Timers';

  @override
  String get portTabHiring => 'Hiring';

  @override
  String get portTabDocuments => 'Documents';

  @override
  String portOwnerLine(String name) {
    return 'Owner: $name';
  }

  @override
  String get portClosedNote => 'This port is closed. Its history stays read-only.';

  @override
  String get portAbout => 'About this port';

  @override
  String get portPrice => 'Price';

  @override
  String get portNoFixedPrice => 'No fixed price';

  @override
  String get portHiringOpen => 'Open';

  @override
  String get portHiringPaused => 'Paused';

  @override
  String get portHiringPausedButton => 'Hiring is paused';

  @override
  String get portOpenRoles => 'Open roles';

  @override
  String get portAnyRole => 'Any role. Tell the owner how you can help.';

  @override
  String get portMyStatusRequest => 'Request sent, waiting for the owner';

  @override
  String get portMyStatusCandidate => 'You are a candidate';

  @override
  String get portMyStatusRejected => 'Your request was declined';

  @override
  String get portMyStatusInvited => 'You are invited to this port';

  @override
  String get portInvitationAccepted => 'You joined the port';

  @override
  String get portViewOffer => 'View offer';

  @override
  String get portRequestSent => 'Request sent';

  @override
  String get portJoinTitle => 'Request to join';

  @override
  String portJoinHint(String name) {
    return 'The owner of $name reviews your request.';
  }

  @override
  String portJoinPrice(String currency) {
    return 'Your price, $currency';
  }

  @override
  String get portStatProgressHint => 'Weighted by task level';

  @override
  String get portStatOpen => 'Open tasks';

  @override
  String portStatOpenHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count in backlog', zero: 'None in backlog');
    return '$_temp0';
  }

  @override
  String get portStatReview => 'Waiting for review';

  @override
  String get portStatNothingWaiting => 'Nothing waiting';

  @override
  String get portPaid => 'Paid';

  @override
  String portPaidOf(String paid, String total) {
    return '$paid of $total';
  }

  @override
  String get portUpdated => 'Updated';

  @override
  String get portView => 'View';

  @override
  String get portOpenTasksAction => 'Open tasks';

  @override
  String get portOnlyOwnerManages => 'only the owner can add or remove members';

  @override
  String get portInviteHint => 'They get a notification and join after they accept.';

  @override
  String get portInviteSend => 'Send invitation';

  @override
  String portInviteSent(String name) {
    return 'Invitation sent to $name';
  }

  @override
  String get portUsernameHint => 'e.g. omar_haddad';

  @override
  String get portMemberTitle => 'Title';

  @override
  String portAgreed(String amount) {
    return 'agreed $amount';
  }

  @override
  String get portLockedUntilClose => 'locked until the port closes';

  @override
  String portAdminOn(String name) {
    return '$name is now an admin';
  }

  @override
  String portAdminOff(String name) {
    return '$name is no longer an admin';
  }

  @override
  String get portRemove => 'Remove';

  @override
  String portRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get portRemoveMessage => 'They will lose access to this port.';

  @override
  String portRemoved(String name) {
    return '$name removed';
  }

  @override
  String get portPendingInvites => 'Pending invitations';

  @override
  String portInvitedAgo(String time) {
    return 'invited $time';
  }

  @override
  String get portWaiting => 'Waiting';

  @override
  String get portKeep => 'Keep';

  @override
  String get portInviteCancel => 'Cancel invitation';

  @override
  String portInviteCancelTitle(String name) {
    return 'Cancel invitation for $name?';
  }

  @override
  String get portInviteCancelMessage => 'The invitation will stop working. You can invite them again later.';

  @override
  String get portInviteCancelled => 'Invitation cancelled';

  @override
  String get portStageRequested => 'Requested';

  @override
  String get portStageCandidates => 'Candidates';

  @override
  String get portStageAccepted => 'Accepted';

  @override
  String get portStageRejected => 'Rejected';

  @override
  String get portStageRequestedEmpty => 'No new requests.';

  @override
  String get portStageCandidatesEmpty => 'No candidates yet. Add people from Requested.';

  @override
  String get portStageAcceptedEmpty => 'Nobody accepted yet.';

  @override
  String get portStageRejectedEmpty => 'No rejected requests.';

  @override
  String get portHiringStateClosed => 'This port is closed, hiring is over';

  @override
  String get portHiringStateOpen => 'Hiring is open, people can request to join';

  @override
  String get portHiringStatePaused => 'Hiring is paused, no new requests';

  @override
  String get portPause => 'Pause';

  @override
  String get portPauseTitle => 'Pause hiring?';

  @override
  String get portPauseMessage => 'People will not be able to send new requests. Current requests stay here.';

  @override
  String get portPauseConfirm => 'Pause hiring';

  @override
  String get portHiringStartedToast => 'Hiring started';

  @override
  String get portHiringPausedToast => 'Hiring paused';

  @override
  String get portApplicant => 'Applicant';

  @override
  String portRequestedOn(String date) {
    return 'Requested $date';
  }

  @override
  String portAsked(String amount) {
    return 'Asked $amount';
  }

  @override
  String portOfferBadge(String amount) {
    return 'Offer $amount, waiting';
  }

  @override
  String get portReject => 'Reject';

  @override
  String portRejectTitle(String name) {
    return 'Reject $name?';
  }

  @override
  String get portRejectMessage => 'The request will move to Rejected.';

  @override
  String portRejected(String name) {
    return '$name rejected';
  }

  @override
  String get portReconsiderConfirm => 'Reconsider';

  @override
  String portReconsiderTitle(String name) {
    return 'Reconsider $name?';
  }

  @override
  String get portReconsiderMessage => 'The request will go back to Requested.';

  @override
  String portMovedToRequested(String name) {
    return '$name moved to Requested';
  }

  @override
  String portCandidateTitle(String name) {
    return 'Add $name to candidates?';
  }

  @override
  String portCandidateMessage(String role) {
    return 'Applied as $role.';
  }

  @override
  String portCandidateMessageOffer(String role) {
    return 'Applied as $role. You can then send an offer.';
  }

  @override
  String portAddedCandidate(String name) {
    return '$name added to candidates';
  }

  @override
  String portAcceptTitle(String name) {
    return 'Accept $name?';
  }

  @override
  String portAcceptMessage(String name, String port, String role) {
    return '$name will join $port as $role.';
  }

  @override
  String portJoinedPort(String name, String port) {
    return '$name joined $port';
  }

  @override
  String get portJoinedBadge => 'Joined the port';

  @override
  String get portOffer => 'Offer';

  @override
  String portOfferTitleOwner(String name) {
    return 'Offer for $name';
  }

  @override
  String portOfferTitleCandidate(String name) {
    return 'Offer from $name';
  }

  @override
  String portOfferForRole(String applicant, String port) {
    return '$applicant for $port';
  }

  @override
  String portOfferFrom(String name) {
    return 'From $name';
  }

  @override
  String get portOfferMake => 'Make offer';

  @override
  String get portOfferChange => 'Change offer';

  @override
  String get portOfferSend => 'Send offer';

  @override
  String get portOfferSent => 'Offer sent';

  @override
  String get portOfferAsked => 'Asked';

  @override
  String get portOfferYourBid => 'Your bid';

  @override
  String get portOfferAgreed => 'Agreed';

  @override
  String get portOfferPendingTitle => 'Pending offer';

  @override
  String get portOfferWaiting => 'Waiting for answer';

  @override
  String portOfferWaitingFor(String name) {
    return 'Waiting for $name to answer.';
  }

  @override
  String get portOfferClosedHint => 'This port is closed, so the offer can only be declined.';

  @override
  String portOfferAcceptHint(String port) {
    return 'Accept to join $port. The amount is paid out when the port is closed.';
  }

  @override
  String get portOfferAccept => 'Accept offer';

  @override
  String portOfferJoined(String port) {
    return 'You joined $port';
  }

  @override
  String get portOfferDeclinedToast => 'Offer declined';

  @override
  String get portOfferWithdraw => 'Withdraw';

  @override
  String get portOfferWithdrawnToast => 'Offer withdrawn';

  @override
  String get portOfferNone => 'No offer yet. The owner is reviewing candidates.';

  @override
  String get portOfferPayFirst => 'Pay the port price first. Offers can be sent once the payment is verified.';

  @override
  String portOfferAmount(String currency) {
    return 'Amount, $currency';
  }

  @override
  String portOfferAvailable(String amount) {
    return 'Up to $amount is left of the port price.';
  }

  @override
  String get portOfferNote => 'Note';

  @override
  String get portOfferNoteHint => 'Scope, timeline, milestones…';

  @override
  String get portOfferHistory => 'History';

  @override
  String get portOfferAccepted => 'Accepted';

  @override
  String get portOfferDeclined => 'Declined';

  @override
  String get portOfferWithdrawn => 'Withdrawn';

  @override
  String get portOfferPending => 'Pending';

  @override
  String portOfferAnswered(String created, String responded) {
    return '$created, answered $responded';
  }

  @override
  String get portDocSearch => 'Search by name or key';

  @override
  String portUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Uploading $count…');
    return '$_temp0';
  }

  @override
  String portUploaded(String file, String key) {
    return '$file uploaded as $key';
  }

  @override
  String portDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count files', one: '1 file');
    return '$_temp0';
  }

  @override
  String get portDocEmptyTitle => 'No documents yet';

  @override
  String get portDocEmptyHint => 'Upload specs, spreadsheets, PDFs or images once, then discuss them in chat with their key.';

  @override
  String get portDocEmptyClosed => 'This port is closed and has no documents.';

  @override
  String portDocNoMatch(String query) {
    return 'No documents match “$query”.';
  }

  @override
  String get portDocKindSheet => 'Spreadsheet';

  @override
  String get portDocKindPdf => 'PDF';

  @override
  String portCopyKey(String key) {
    return 'Copy $key';
  }

  @override
  String portKeyCopied(String key) {
    return '$key copied, paste it in chat';
  }

  @override
  String portDownload(String name) {
    return 'Download $name';
  }

  @override
  String get portDocOpenFailed => 'Could not open this file.';

  @override
  String get portDocDeleteMessage => 'Chat messages that mention this document will show it as removed.';

  @override
  String portDocDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get portSettingsGeneral => 'General';

  @override
  String get portSettingsJobPost => 'Job post';

  @override
  String get portSettingsSaved => 'Settings saved';

  @override
  String get portPriceVerifiedHint => 'Fixed price. The post gets Payment verified once it is paid.';

  @override
  String get portRolesHint => 'Comma separated. People pick one when they request to join.';

  @override
  String get portRolesPlaceholder => 'Frontend engineer, Designer';

  @override
  String get portPayment => 'Payment';

  @override
  String portPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get portPayStarting => 'Starting…';

  @override
  String portPayHintVerified(String amount) {
    return '$amount paid. The post shows Payment verified.';
  }

  @override
  String get portPayHintNothing => 'Nothing was paid for this port.';

  @override
  String get portPayHintNoPrice => 'Set a price first, then pay it to get Payment verified.';

  @override
  String get portPayHintSave => 'Save the new price before paying.';

  @override
  String portPayHintPay(String amount) {
    return 'Pay $amount to get Payment verified on the post.';
  }

  @override
  String portPaymentWaiting(String amount, String time) {
    return 'Payment of $amount started $time, waiting for confirmation from the payment system.';
  }

  @override
  String portPaymentPaidOn(String created, String paid) {
    return '$created, paid $paid';
  }

  @override
  String get portPaymentPending => 'Pending';

  @override
  String get portPaymentPaid => 'Paid';

  @override
  String get portPaymentCancelled => 'Cancelled';

  @override
  String get portPaymentRefunded => 'Refunded';

  @override
  String get portCloseHint =>
      'Marks the port Completed, pays every member the agreed amount and returns the unspent part of the price to you. This can\'t be undone.';

  @override
  String get portCloseReview => 'Review and close';

  @override
  String get portClosedPaid => 'The team was paid. The money is on their Earnings balance.';

  @override
  String get portTransferRefund => 'Unspent price';

  @override
  String portFeeLine(String amount, String fee) {
    return '$amount, fee $fee';
  }

  @override
  String portFee(String amount) {
    return 'fee $amount';
  }

  @override
  String portCloseModalTitle(String name) {
    return 'Close $name?';
  }

  @override
  String get portCloseModalHint => 'Everyone below gets paid from the port price. This can\'t be undone.';

  @override
  String get portCloseRefund => 'Unspent part of the price';

  @override
  String get portCloseNothing => 'Nothing was paid for this port, it is only marked Completed.';

  @override
  String portClosePaid(String amount) {
    return 'Paid $amount';
  }

  @override
  String portClosePaidFee(String paid, String percent, String total) {
    return 'Paid $paid, Portfly fee $percent% = $total';
  }

  @override
  String get portClosedToast => 'Port closed, the team was paid';

  @override
  String get portDangerZone => 'Danger zone';

  @override
  String get portDeleteHint => 'Removes all tasks, documents, chat, members and hiring data. A port that holds paid money has to be closed first.';

  @override
  String get portDeleteMessage => 'All tasks, documents, chat, members and hiring data will be removed. This cannot be undone.';

  @override
  String get portDeleteConfirm => 'Delete port';

  @override
  String get portUnsaved => 'You have unsaved changes';

  @override
  String get portDiscard => 'Discard';

  @override
  String get portAnalyticsCompleted => 'Completed';

  @override
  String portAnalyticsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tasks in total', one: '1 task in total');
    return '$_temp0';
  }

  @override
  String get portAnalyticsBugs => 'Open bugs';

  @override
  String get portAnalyticsNoBugs => 'No open bugs';

  @override
  String get portAnalyticsFixBugs => 'Fix before the next release';

  @override
  String get portNoPriceSet => 'No price set';

  @override
  String get portAnalyticsByStatus => 'Tasks by status';

  @override
  String get portAnalyticsByStatusHint => 'Board and backlog together';

  @override
  String get portAnalyticsWorkload => 'Workload';

  @override
  String get portAnalyticsWorkloadHint => 'Open tasks per member, weighted by level';

  @override
  String portAnalyticsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count open');
    return '$_temp0';
  }

  @override
  String get portAnalyticsByType => 'Tasks by type';

  @override
  String get portAnalyticsByTypeHint => 'Stories, tasks and bugs';

  @override
  String get portAnalyticsFunnel => 'Hiring funnel';

  @override
  String get portAnalyticsFunnelHint => 'Applicants by stage';

  @override
  String get portStatusReviewTask => 'Review';

  @override
  String get portTypeStories => 'Stories';

  @override
  String get portTypeBugs => 'Bugs';

  @override
  String get portCreateDiscardTitle => 'Discard this port?';

  @override
  String get portCreateDiscardHint => 'What you entered will not be saved.';

  @override
  String get portCreateDiscard => 'Discard';

  @override
  String get portStepBasicsTitle => 'What is the port about?';

  @override
  String get portStepBasicsHint => 'Give it a clear name and describe the goal.';

  @override
  String get portStepTermsTitle => 'Price and deadline';

  @override
  String get portStepTermsHint => 'You can change both later.';

  @override
  String get portStepTeamTitle => 'Who can see it?';

  @override
  String get portStepTeamHint => 'Choose the visibility and the roles you need.';

  @override
  String portStepOf(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String get portNext => 'Next';

  @override
  String get portPreview => 'Preview';

  @override
  String portInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'In $count days', one: 'In 1 day');
    return '$_temp0';
  }

  @override
  String get portRolesLabel => 'Roles you need';

  @override
  String get portRoleAdd => 'Add role';

  @override
  String get portRoleRemove => 'Remove role';

  @override
  String portInvitedTo(String port) {
    return 'You are invited to $port';
  }

  @override
  String get portsAssignedToMe => 'Assigned to me';

  @override
  String get portsDueSoon => 'Due soon';

  @override
  String get portsNoMyTasks => 'No open tasks assigned to you.';

  @override
  String get portsSelectHint => 'Select a port to see its summary and open it.';

  @override
  String get portYourRole => 'Your role';

  @override
  String get portProfessions => 'Professions';

  @override
  String get portSkills => 'Skills';

  @override
  String get portProfessionsSearch => 'Search professions…';

  @override
  String get portSkillsSearch => 'Search skills…';

  @override
  String get portTagsAddMore => 'Add more…';

  @override
  String portProfessionsLimit(String max) {
    return 'At most $max professions';
  }

  @override
  String portSkillsLimit(String max) {
    return 'At most $max skills';
  }

  @override
  String portProfessionsEmpty(String query) {
    return 'No professions match “$query”';
  }

  @override
  String portSkillsEmpty(String query) {
    return 'No skills match “$query”';
  }

  @override
  String portTagRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsProfileHint => 'Photo, name, bio and work preferences.';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsSecurityHint => 'Password, two-step sign-in, phone and devices.';

  @override
  String get settingsBilling => 'Plan and limits';

  @override
  String get settingsBillingHint => 'Your plan, what you have used and what Premium adds.';

  @override
  String get settingsPlanFree => 'Free';

  @override
  String get settingsPlanTitle => 'Your plan';

  @override
  String get settingsCurrentPlan => 'Current plan';

  @override
  String get settingsPlanFreeHint => 'Premium gives you more requests and ports a day, a bigger team and a top spot in search.';

  @override
  String get settingsPaymentSoon => 'Online payment is coming soon.';

  @override
  String get settingsCompare => 'Free vs Premium';

  @override
  String get settingsCompareHint =>
      'Daily limits count the last 24 hours. Nothing is deleted when Premium ends — you just can\'t add more over the free limits.';

  @override
  String get settingsUnlimited => 'Unlimited';

  @override
  String get settingsLimitActivePorts => 'Active ports';

  @override
  String get settingsStorageByPort => 'Storage by port';

  @override
  String get settingsStorageHint => 'How much space your ports take, port by port.';

  @override
  String settingsStorageOf(String size) {
    return 'of $size';
  }

  @override
  String get settingsStorageChatImagesTitle => 'Chat images';

  @override
  String settingsStorageUpsell(String size) {
    return 'Premium gives you $size.';
  }

  @override
  String get settingsStorageEmpty => 'No files yet';

  @override
  String get settingsStorageEmptyHint => 'Documents and chat images in your ports show up here, whoever uploaded them.';

  @override
  String get settingsSeePremium => 'See Premium';

  @override
  String get settingsStorageByPortHint =>
      'Files in all your ports count toward your storage, whoever uploaded them. Completed ports count too — delete files you no longer need.';

  @override
  String settingsStorageChatImages(String size) {
    return 'chat images $size';
  }

  @override
  String get settingsLimitDailyPorts => 'New ports per day';

  @override
  String get settingsLimitMembers => 'Members per port';

  @override
  String get settingsLimitStorage => 'Storage';

  @override
  String get settingsLimitInvites => 'Invitations per day';

  @override
  String get settingsLimitRequests => 'Requests per day';

  @override
  String get settingsLimitOpenRequests => 'Requests waiting at once';

  @override
  String get settingsLimitProjects => 'Showcase items';

  @override
  String get settingsLimitPhotos => 'Photos per item';

  @override
  String get settingsLimitFeatured => 'Featured items';

  @override
  String get settingsLimitSkills => 'Skills';

  @override
  String get settingsLimitAnalyticsDays => 'Profile analytics history';

  @override
  String get settingsPerkTop => 'Top of applicant lists';

  @override
  String get settingsPerkSearch => 'Higher in Specialists search';

  @override
  String get settingsUsagePorts => 'New ports, 24 h';

  @override
  String get settingsUsageRequests => 'Requests, 24 h';

  @override
  String get settingsUsageOpenRequests => 'Requests waiting';

  @override
  String get settingsUsageInvites => 'Invitations, 24 h';

  @override
  String get settingsUploadPhoto => 'Upload photo';

  @override
  String get settingsRemovePhoto => 'Remove';

  @override
  String get settingsRemovePhotoTitle => 'Remove profile photo?';

  @override
  String get settingsRemovePhotoMessage => 'Your initials will show instead.';

  @override
  String get settingsPhotoHint => 'Square crop, at least 400×400 px. JPEG, PNG or WebP.';

  @override
  String get settingsPhotoUpdated => 'Photo updated';

  @override
  String get settingsPhotoRemoved => 'Photo removed';

  @override
  String get settingsVerifiedName => 'Verified with your documents — contact support to change your name.';

  @override
  String get settingsBio => 'Bio';

  @override
  String get settingsBioHint => 'Skills, experience and education live in your portfolio.';

  @override
  String get settingsBirthday => 'Birthday';

  @override
  String get settingsTimezone => 'Timezone';

  @override
  String get settingsNothingFound => 'Nothing found';

  @override
  String get settingsOpenToWorkHint => 'Shown on your public profile — clients and port owners can see you take new work.';

  @override
  String get settingsPasswordHintNever => 'Use a strong password you don\'t use elsewhere.';

  @override
  String settingsPasswordChangedAgo(String ago) {
    return 'Last changed $ago.';
  }

  @override
  String get settingsCurrentPassword => 'Current password';

  @override
  String get settingsOtherDevicesSignedOut => 'Other devices will be signed out.';

  @override
  String get settingsPasswordChanged => 'Password changed. Other devices were signed out.';

  @override
  String get settingsEnabled => 'Enabled';

  @override
  String get settingsConnected => 'Connected';

  @override
  String get settingsSetUp => 'Set up';

  @override
  String get settingsDisable => 'Disable';

  @override
  String get settingsChange => 'Change';

  @override
  String get settingsConnect => 'Connect';

  @override
  String get settingsDisconnect => 'Disconnect';

  @override
  String get settingsConfirm => 'Confirm';

  @override
  String get settingsTotpOnHint => 'On — sign-in asks for a code from your app.';

  @override
  String get settingsTotpOffHint => 'Codes from Google Authenticator, 1Password, Aegis…';

  @override
  String get settingsTotpSetupTitle => 'Set up authenticator app';

  @override
  String get settingsTotpDisableTitle => 'Disable authenticator app?';

  @override
  String get settingsTotpScan => 'Scan the QR code with your authenticator app, then enter the 6-digit code it shows.';

  @override
  String get settingsOpenAuthenticator => 'Open authenticator app';

  @override
  String get settingsManualKey => 'Can\'t scan? Enter this key manually';

  @override
  String get settingsKeyCopied => 'Key copied';

  @override
  String get settingsAppCode => 'Code from the app';

  @override
  String get settingsConfirmPassword => 'Confirm your password';

  @override
  String get settingsTurnOn => 'Turn on';

  @override
  String get settingsTotpOff => 'Authenticator app is off.';

  @override
  String get settingsRecoveryTitle => 'Save your recovery codes';

  @override
  String get settingsRecoveryHint =>
      'Each code works once. Keep them somewhere safe: if you forget your password, one code resets it and turns the authenticator off.';

  @override
  String get settingsCodesCopied => 'Codes copied';

  @override
  String get settingsSavedThem => 'I saved them';

  @override
  String get settingsPhoneTelegram => 'Phone & Telegram';

  @override
  String settingsPhoneOnHint(String phone) {
    return '$phone — sign in with it; codes and password reset come to Telegram.';
  }

  @override
  String get settingsPhoneOffHint => 'Link your phone through our Telegram bot to sign in with it and reset your password.';

  @override
  String get settingsLinkPhoneTitle => 'Link phone number';

  @override
  String get settingsPhoneNumber => 'Phone number';

  @override
  String settingsPhoneCodeWaiting(String phone) {
    return 'If $phone is confirmed in our Telegram bot, the code is waiting in that Telegram.';
  }

  @override
  String get settingsBotStep => 'No code? Confirm your number in the bot: open it and tap “Send my number”, then resend the code.';

  @override
  String get settingsOpenBot => 'Open Telegram bot';

  @override
  String get settingsChangeNumber => 'Change number';

  @override
  String settingsResendIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(seconds, locale: localeName, other: 'Resend in $seconds seconds', one: 'Resend in 1 second');
    return '$_temp0';
  }

  @override
  String get settingsPhoneLinked => 'Phone and Telegram connected.';

  @override
  String get settingsPhoneUnlinked => 'Phone and Telegram disconnected.';

  @override
  String get settingsUnlinkPhoneTitle => 'Disconnect phone and Telegram?';

  @override
  String get settingsUnlinkPhoneHint => 'You won\'t be able to sign in with this number, and sign-in codes and password reset will no longer go to Telegram.';

  @override
  String get settingsProofConfirmWith => 'Confirm it\'s you with';

  @override
  String get settingsProofTelegramOption => 'Current Telegram';

  @override
  String get settingsProofTelegramLabel => 'Code from your current Telegram';

  @override
  String get settingsProofTelegramHint => 'We sent it to the Telegram linked to this account.';

  @override
  String get settingsProofTotpHint => 'Open your authenticator app and enter the 6-digit code.';

  @override
  String get settingsProofSessionOption => 'I lost my Telegram';

  @override
  String get settingsProofSessionHint => 'No code needed. This works only on a device that has been signed in for a while.';

  @override
  String get settingsSessions => 'Active sessions';

  @override
  String settingsSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Signed in on $count devices', one: 'Signed in on 1 device');
    return '$_temp0';
  }

  @override
  String settingsSessionTooNew(String date) {
    return 'For your safety, this device can sign out other devices from $date. You can always sign out of this one.';
  }

  @override
  String get settingsThisDevice => 'This device';

  @override
  String get settingsThisDeviceName => 'this device';

  @override
  String get settingsUnknownDevice => 'Unknown device';

  @override
  String get settingsUnknownLocation => 'Unknown location';

  @override
  String get settingsActiveNow => 'Active now';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String settingsSignOutDeviceTitle(String device) {
    return 'Sign out $device?';
  }

  @override
  String get settingsSignOutDeviceMessage => 'That device will need to sign in again.';

  @override
  String get settingsDeviceSignedOut => 'Device signed out.';

  @override
  String get settingsSignOutOthers => 'Sign out others';

  @override
  String get settingsSignOutOthersTitle => 'Sign out other devices?';

  @override
  String settingsSignOutOthersMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other devices will need to sign in again. You stay signed in here.',
      one: '1 other device will need to sign in again. You stay signed in here.',
    );
    return '$_temp0';
  }

  @override
  String get settingsOthersSignedOut => 'Other devices signed out.';

  @override
  String get settingsSignOutEverywhere => 'Sign out everywhere';

  @override
  String get settingsSignOutEverywhereTitle => 'Sign out everywhere?';

  @override
  String get settingsSignOutEverywhereMessage => 'All devices will be signed out, including this one. You will need to sign in again.';

  @override
  String get settingsActivity => 'Recent sign-in activity';

  @override
  String get settingsNoActivity => 'No activity yet';

  @override
  String get settingsEventReset => 'Password reset';

  @override
  String get settingsResultSuccess => 'Success';

  @override
  String get settingsResultFailed => 'Failed';

  @override
  String get settingsResultIncomplete => 'Not finished';

  @override
  String get settingsUsernameChange => 'Change username';

  @override
  String get settingsUsernameNew => 'New username';

  @override
  String get settingsUsernameRule => 'You can change it once a month.';

  @override
  String get settingsUsernameWarning => 'You can change it once a month. Links with your old username will stop working.';

  @override
  String settingsUsernameNext(String date) {
    return 'You can change it again on $date.';
  }

  @override
  String get settingsUsernameVerified => 'Verified accounts can\'t change their username.';

  @override
  String get settingsUsernameChanged => 'Username changed.';

  @override
  String settingsUsernameConfirmTitle(String username) {
    return 'Change username to @$username?';
  }

  @override
  String get settingsUsernameConfirmHint => 'You won\'t be able to change it again for 30 days.';

  @override
  String get settingsDesktop => 'On this computer';

  @override
  String get settingsDesktopAlerts => 'Show notifications on the screen';

  @override
  String get settingsDesktopAlertsHint => 'New messages, tasks and requests. The chat you have open stays quiet.';

  @override
  String get settingsDesktopTray => 'Keep running after closing';

  @override
  String get settingsDesktopTrayHint => 'The window closes, the icon near the clock stays.';

  @override
  String get settingsDesktopAutostart => 'Open when the computer starts';

  @override
  String settingsDesktopVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsDesktopTimer => 'Timer on top of other windows';

  @override
  String get settingsDesktopTimerHint => 'While your timer runs, a small clock stays on the screen. Move it anywhere, switch tasks from it.';

  @override
  String get taskScreenTitle => 'My tasks';

  @override
  String get taskScopeMine => 'Mine';

  @override
  String get taskEditTitle => 'Edit task';

  @override
  String get taskCreate => 'Create task';

  @override
  String get taskDone => 'Done';

  @override
  String taskProgressHint(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(total, locale: localeName, other: '$total tasks', one: '1 task');
    return '$done of $_temp0 completed';
  }

  @override
  String taskPriorityOf(String name) {
    return '$name priority';
  }

  @override
  String taskLevelOf(String name) {
    return '$name level';
  }

  @override
  String get taskTabActive => 'Active';

  @override
  String get taskTabDoing => 'In progress';

  @override
  String get taskTabDone => 'Completed';

  @override
  String get taskAllPorts => 'All ports';

  @override
  String taskFilterOverdue(String count) {
    return 'Overdue · $count';
  }

  @override
  String get taskFilterHigh => 'High priority';

  @override
  String get taskClearFilters => 'Clear filters';

  @override
  String get taskQuickAddHint => 'Add a task… press Enter';

  @override
  String taskAdded(String key) {
    return 'Added $key';
  }

  @override
  String taskDragToReorder(String key) {
    return 'Move $key: drag';
  }

  @override
  String get taskEmptyTitle => 'Nothing here';

  @override
  String get taskEmptyFiltered => 'No tasks match these filters.';

  @override
  String get taskEmptyCalm => 'No tasks in this view. Enjoy the calm.';

  @override
  String get taskEmptyTeam => 'Tasks of the ports you own or manage will show up here.';

  @override
  String get taskEmptyMine => 'Tasks assigned to you in your ports will show up here.';

  @override
  String get taskUpdated => 'Updated';

  @override
  String get taskUnassigned => 'Unassigned';

  @override
  String get taskFieldLevel => 'Level';

  @override
  String get taskFieldAssignees => 'Assignees';

  @override
  String get taskFieldPlace => 'Add to';

  @override
  String get taskTitleHint => 'e.g. Add retry button to failed payments';

  @override
  String get taskDescriptionHint => 'Details, links, acceptance criteria…';

  @override
  String get taskPlaceBoardHint => 'On the board right away';

  @override
  String get taskPlaceBacklogHint => 'Plan it for later';

  @override
  String get taskNoPorts => 'No ports yet';

  @override
  String get taskNoPortsHint => 'Tasks live in ports you own or manage. Create a port first.';

  @override
  String taskDeleteTitle(String key) {
    return 'Delete $key?';
  }

  @override
  String get taskDeleteMessage => 'The task will be removed from the port for the whole team. This cannot be undone.';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get taskPortClosedNote => 'This port is closed, so its tasks are read-only.';

  @override
  String get taskReadOnlyNote => 'Only the port owner, an admin or an assignee can change this task.';

  @override
  String get taskResume => 'Resume';

  @override
  String get taskPause => 'Pause';

  @override
  String get taskReopen => 'Reopen';

  @override
  String get taskYourTimer => 'Your timer';

  @override
  String get taskTimeSpent => 'Time spent';

  @override
  String taskTotalSpent(String time) {
    return '$time total';
  }

  @override
  String get taskNoTimeTracked => 'No time tracked yet.';

  @override
  String get taskTimerDoneHint => 'This task is done. Reopen it to track time.';

  @override
  String get taskTimerReviewHint => 'This task is in review. Time is tracked again once it is back in progress.';

  @override
  String taskSpentMinutes(String minutes) {
    return '${minutes}m';
  }

  @override
  String taskSpentHours(String hours) {
    return '${hours}h';
  }

  @override
  String taskBoardSummary(String done, String open) {
    return '$open open · $done done';
  }

  @override
  String taskBacklogSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count open tasks not in Tasks yet', one: '1 open task not in Tasks yet');
    return '$_temp0';
  }

  @override
  String get taskBacklogPlanHint => 'the port owner and admins plan what moves to Tasks';

  @override
  String get taskBacklogEmpty => 'The backlog is empty. Every task is in Tasks.';

  @override
  String get taskMoveTo => 'Move to…';

  @override
  String get taskMoveToBoard => 'Move to Tasks';

  @override
  String taskMovedToBoard(String key) {
    return '$key moved to Tasks';
  }

  @override
  String get taskEmptyTodo => 'Nothing to do. Move tasks from the backlog or add a new one.';

  @override
  String get taskEmptyProgress => 'Nothing in progress.';

  @override
  String get taskEmptyReview => 'Nothing waiting for review.';

  @override
  String get taskEmptyDone => 'Nothing done yet.';

  @override
  String get taskPeriodWeek => 'This week';

  @override
  String get taskPeriodMonth => 'This month';

  @override
  String get taskPeriodAll => 'All time';

  @override
  String get taskPeriodTodayHint => 'Since midnight';

  @override
  String get taskPeriodWeekHint => 'Since Monday';

  @override
  String get taskPeriodMonthHint => 'Since the 1st';

  @override
  String get taskPeriodAllHint => 'Since the port started';

  @override
  String get taskTimersMember => 'Member';

  @override
  String get taskTimersEveryone => 'Everyone';

  @override
  String get taskTimersOnlyYours => 'Only your own time is shown here';

  @override
  String get taskTimersTracked => 'Time tracked';

  @override
  String get taskTimersRunning => 'Running now';

  @override
  String taskTimersRunningHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'timers are running', one: 'timer is running');
    return '$_temp0';
  }

  @override
  String get taskTimersNobody => 'Nobody is tracking';

  @override
  String taskTimersTasksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'tasks with time', one: 'task with time');
    return '$_temp0';
  }

  @override
  String get taskTimersPeople => 'People';

  @override
  String get taskTimersPeopleHint => 'tracked time';

  @override
  String get taskTimersEntries => 'Entries';

  @override
  String get taskTimersEntriesHint => 'work sessions';

  @override
  String get taskTimersLive => 'Live, updates every second';

  @override
  String get taskTimersNoneRunning => 'No timers running. Open a task and press Start to track time.';

  @override
  String get taskTimersByMember => 'By member';

  @override
  String get taskTimersByTask => 'By task';

  @override
  String get taskTimersNothing => 'No time tracked in this period.';

  @override
  String get taskTimersLog => 'Time log';

  @override
  String get taskTimersLogHint => 'Every start and pause, newest first';

  @override
  String get taskTimersLogEmpty => 'No time tracked yet';

  @override
  String get taskTimersLogEmptyHint => 'Open a task on the board and press Start. Every work session shows up here.';

  @override
  String get taskTimersNow => 'now';

  @override
  String get commonHigh => 'High';

  @override
  String get commonMedium => 'Medium';

  @override
  String get commonLow => 'Low';

  @override
  String get taskLevelEasy => 'Easy';

  @override
  String get taskLevelNormal => 'Normal';

  @override
  String get taskLevelHard => 'Hard';

  @override
  String get taskTypeStory => 'Story';

  @override
  String get commonTask => 'Task';

  @override
  String get taskTypeBug => 'Bug';

  @override
  String get taskFilters => 'Filters';

  @override
  String get taskViewTable => 'Table';

  @override
  String get taskViewBoard => 'Board';

  @override
  String get taskTimerRunning => 'Your timer is running';

  @override
  String get taskTimerLong => 'Your timer is still running — pause it if you stopped working';

  @override
  String get taskTeamWorking => 'Team working now';

  @override
  String get taskSortByPriority => 'Sort by priority';

  @override
  String get taskSortConfirmTitle => 'Sort by priority?';

  @override
  String get taskSortConfirmText => 'Tasks in this list go High → Medium → Low. Your manual order is replaced — you can drag them again after.';

  @override
  String get taskSort => 'Sort';

  @override
  String get taskSorted => 'Sorted by priority';

  @override
  String taskSpentYears(String years) {
    return '${years}y';
  }

  @override
  String taskSpentMonths(String months) {
    return '${months}mo';
  }

  @override
  String taskSpentDays(String days) {
    return '${days}d';
  }

  @override
  String taskSpentSeconds(String seconds) {
    return '${seconds}s';
  }

  @override
  String get taskByStatus => 'By status';

  @override
  String get taskByPriority => 'By priority';

  @override
  String get taskByPort => 'By port';

  @override
  String get taskSelectHint => 'Select a task to see its details.';

  @override
  String get taskByPerson => 'By person';

  @override
  String taskPersonStat(String open, String percent) {
    return '$open open · $percent% done';
  }

  @override
  String get taskBoardNoPorts => 'Boards show the open ports where you are the owner or an admin.';

  @override
  String get taskAddImages => 'Add images';

  @override
  String taskImageNumber(String number) {
    return 'Image $number';
  }

  @override
  String taskImagesHint(String count) {
    return 'Up to $count images.';
  }

  @override
  String taskImagesLimit(String count) {
    return 'A task can have up to $count images.';
  }

  @override
  String taskCreatedImagesFailed(String key, String reason) {
    return '$key created, but some images were not uploaded: $reason';
  }

  @override
  String taskSavedImagesFailed(String reason) {
    return 'Saved, but some images were not updated: $reason';
  }

  @override
  String get taskImagesOnly => 'Only images can be attached — upload other files in Documents.';

  @override
  String get timerPanelPaused => 'Paused';

  @override
  String get timerPanelMyTasks => 'My tasks';

  @override
  String get timerPanelNoTasks => 'No other open tasks';

  @override
  String get timerPanelOpen => 'Open task';
}
