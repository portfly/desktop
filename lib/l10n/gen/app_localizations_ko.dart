// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get signIn => '로그인';

  @override
  String get signUp => '계정 만들기';

  @override
  String get logOut => '로그아웃';

  @override
  String get logOutConfirm => '이 기기에서 Portfly 로그아웃할까요?';

  @override
  String get loginWelcome => '다시 오신 것을 환영해요';

  @override
  String get loginHint => '사용자 이름 또는 전화번호로 로그인하세요';

  @override
  String get loginField => '사용자 이름 또는 전화번호';

  @override
  String get password => '비밀번호';

  @override
  String get passwordRepeat => '비밀번호 확인';

  @override
  String get passwordsDiffer => '비밀번호가 일치하지 않아요';

  @override
  String get forgotPassword => '비밀번호를 잊으셨나요?';

  @override
  String get noAccount => 'Portfly가 처음이세요?';

  @override
  String get haveAccount => '이미 계정이 있으세요?';

  @override
  String get verifyTitle => '본인 확인';

  @override
  String get methodTelegram => 'Telegram';

  @override
  String get methodTotp => '인증 앱';

  @override
  String get verifyTelegramHint => 'Telegram으로 보내드린 코드를 입력해 주세요';

  @override
  String get verifyTotpHint => '인증 앱의 코드를 입력해 주세요';

  @override
  String get code => '코드';

  @override
  String get resendCode => '코드 다시 받기';

  @override
  String get codeSent => '코드를 보냈어요';

  @override
  String get useAnotherLogin => '다른 계정 사용';

  @override
  String get signupTitle => 'Portfly 시작하기';

  @override
  String get signupHint => '일을 찾고, 팀을 꾸리고, 포트폴리오를 보여 주세요';

  @override
  String get firstName => '이름';

  @override
  String get lastName => '성';

  @override
  String get resetTitle => '비밀번호 재설정';

  @override
  String get resetHint => '계정에 연결된 Telegram으로 코드를 보내드려요';

  @override
  String get resetCodeHint => 'Telegram으로 받은 코드를 입력하세요. 인증 앱을 사용하는 경우 대신 복구 코드를 입력하세요. 인증 앱이 해제됩니다.';

  @override
  String get sendCode => '코드 보내기';

  @override
  String get newPassword => '새 비밀번호';

  @override
  String get authenticatorCode => '인증 앱 코드';

  @override
  String get changePassword => '비밀번호 변경';

  @override
  String get passwordChanged => '비밀번호가 변경되었어요. 이제 로그인할 수 있어요.';

  @override
  String get errGeneric => '문제가 발생했어요. 다시 시도해 주세요.';

  @override
  String get errNetwork => '서버에 연결할 수 없어요. 인터넷 연결을 확인해 주세요.';

  @override
  String get errUnauthorized => '세션이 만료되었어요. 다시 로그인해 주세요.';

  @override
  String get errForbidden => '접근 권한이 없어요.';

  @override
  String get errNotFound => '찾을 수 없어요.';

  @override
  String get errTooManyRequests => '요청이 너무 많아요. 잠시 기다려 주세요.';

  @override
  String get errServer => '서버에 문제가 있어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get retry => '다시 시도';

  @override
  String get cancel => '취소';

  @override
  String get close => '닫기';

  @override
  String get save => '저장';

  @override
  String get saved => '저장됨';

  @override
  String get delete => '삭제';

  @override
  String get edit => '수정';

  @override
  String get back => '뒤로';

  @override
  String get next => '다음';

  @override
  String get search => '검색';

  @override
  String get loading => '불러오는 중…';

  @override
  String get showMore => '더 보기';

  @override
  String get language => '언어';

  @override
  String get minimize => '최소화';

  @override
  String get maximize => '최대화';

  @override
  String get restoreDown => '이전 크기로';

  @override
  String get navPorts => '포트';

  @override
  String get navTasks => '작업';

  @override
  String get navMessages => '메시지';

  @override
  String get navNotifications => '알림';

  @override
  String get navSettings => '설정';

  @override
  String get navProfile => '프로필';

  @override
  String get justNow => '방금';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count분 전');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count시간 전');
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count일 전');
    return '$_temp0';
  }

  @override
  String get phoneRequiredTitle => '전화번호를 인증해 주세요';

  @override
  String get phoneRequiredAction => '보안 설정 열기';

  @override
  String get dateClear => '지우기';

  @override
  String get dateToday => '오늘';

  @override
  String get datePreviousMonth => '이전 달';

  @override
  String get dateNextMonth => '다음 달';

  @override
  String get commonUsername => '사용자 이름';

  @override
  String get commonAgreedAmount => '합의 금액';

  @override
  String get commonPaymentVerified => '결제 확인됨';

  @override
  String commonMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '멤버 $count명');
    return '$_temp0';
  }

  @override
  String commonDueDate(String date) {
    return '마감 $date';
  }

  @override
  String get commonOpenPort => '포트 열기';

  @override
  String get commonRequestToJoin => '참여 요청';

  @override
  String get commonRole => '역할';

  @override
  String get commonEGFrontendEngineer => '예: 프런트엔드 엔지니어';

  @override
  String get commonMessage => '메시지';

  @override
  String get commonWhyYouAreA => '적합한 이유: 경력, 가능한 일정, 링크';

  @override
  String get commonNoPhoneEMail => '전화번호, 이메일, Telegram은 쓸 수 없어요. 수락되면 포트 채팅에서 대화해요.';

  @override
  String commonPortPricePrice(String price) {
    return '포트 금액: $price';
  }

  @override
  String get commonDeliveryTime => '작업 기간';

  @override
  String get commonDaysEG14 => '일 단위, 예: 14';

  @override
  String get commonSendRequest => '요청 보내기';

  @override
  String get commonAll => '전체';

  @override
  String get commonOpenToWork => '구직 중';

  @override
  String get commonPort => '포트';

  @override
  String get commonPriority => '우선순위';

  @override
  String get commonStatus => '상태';

  @override
  String get commonToDo => '할 일';

  @override
  String get commonInProgress => '진행 중';

  @override
  String get commonDone => '완료';

  @override
  String get commonAddToCandidates => '후보자에 추가';

  @override
  String get commonAccept => '수락';

  @override
  String get commonDecline => '거절';

  @override
  String get commonCopy => '복사';

  @override
  String get commonManage => '관리';

  @override
  String get commonYesterday => '어제';

  @override
  String get commonMembers => '멤버';

  @override
  String get commonOwner => '소유자';

  @override
  String get commonMember => '멤버';

  @override
  String get commonNoDescriptionYet => '설명이 아직 없어요.';

  @override
  String get commonCompleted => '완료됨';

  @override
  String get commonAll2 => '전체';

  @override
  String get commonNotSet => '설정 안 됨';

  @override
  String get commonUpload => '업로드';

  @override
  String get commonOverview => '개요';

  @override
  String get commonAnalytics => '분석';

  @override
  String get commonType => '유형';

  @override
  String get commonImage => '이미지';

  @override
  String get commonTitle => '제목';

  @override
  String get commonDescription => '설명';

  @override
  String get commonDocument => '문서';

  @override
  String commonPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count명');
    return '$_temp0';
  }

  @override
  String get commonTrafficSources => '유입 경로';

  @override
  String get commonNewPort => '새 포트';

  @override
  String get commonInReview => '검토 중';

  @override
  String commonDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count일');
    return '$_temp0';
  }

  @override
  String get commonDueDate2 => '마감일';

  @override
  String get commonNoDueDate => '마감일 없음';

  @override
  String get commonTeam => '팀';

  @override
  String get commonProgress => '진행률';

  @override
  String get commonYou => '나';

  @override
  String get commonInviteMember => '멤버 초대';

  @override
  String get commonStart => '시작';

  @override
  String commonDeleteName(String name) {
    return '$name 삭제할까요?';
  }

  @override
  String get commonCloseAndPayOut => '닫고 지급';

  @override
  String get commonSignIn => '로그인';

  @override
  String get commonNewTask => '새 작업';

  @override
  String get commonBacklog => '백로그';

  @override
  String get lightTheme => '라이트 테마';

  @override
  String get darkTheme => '다크 테마';

  @override
  String get fullScreen => '전체 화면';

  @override
  String get exitFullScreen => '전체 화면 종료';

  @override
  String get portfolioBadgeVerified => '서류로 인증됨';

  @override
  String get portfolioBadgePremium => 'Premium 멤버';

  @override
  String get homePlanPremium => 'Premium';

  @override
  String homePremiumUntil(String date) {
    return '$date까지 사용 가능';
  }

  @override
  String confirmSolve(String problem) {
    return '확인을 위해 풀어 주세요: $problem';
  }

  @override
  String get confirmAnswer => '답변';

  @override
  String get trayOpen => 'Portfly 열기';

  @override
  String get trayQuit => '종료';

  @override
  String get desktopStillRunning => 'Portfly가 계속 실행 중입니다';

  @override
  String get desktopStillRunningHint => '새 메시지가 여기에 표시됩니다. 완전히 종료하려면 시계 옆 아이콘을 사용하세요.';

  @override
  String updateAvailable(String version) {
    return 'Portfly $version 버전이 나왔습니다';
  }

  @override
  String updateInstall(String version) {
    return '$version 설치';
  }

  @override
  String updateDownloading(String percent) {
    return '다운로드 중 $percent%';
  }

  @override
  String get updateInstalling => '설치 중…';

  @override
  String get updateDownloadingPlain => '다운로드 중…';

  @override
  String get updateFailed => '업데이트를 설치하지 못했습니다. 다시 시도하거나 portfly.me/download에서 다운로드하세요.';

  @override
  String get chatSearchHint => '포트와 멤버 검색';

  @override
  String get chatNoConversations => '아직 대화가 없어요.';

  @override
  String chatNoMatches(String query) {
    return '“$query”와 일치하는 대화가 없어요.';
  }

  @override
  String get chatNoConversationsTitle => '아직 대화가 없어요';

  @override
  String get chatNoConversationsHint => '모든 포트에는 팀 채팅이 있어요. 포트를 만들거나 참여해서 팀과 대화를 시작하세요.';

  @override
  String get chatPickTitle => '대화 선택';

  @override
  String get chatPickHint => '왼쪽에서 포트를 선택하면 채팅이 열려요.';

  @override
  String get chatCompleted => '완료됨';

  @override
  String get chatNoMessagesYet => '아직 메시지가 없어요';

  @override
  String get chatDeletedUser => '삭제된 사용자';

  @override
  String get chatPhoto => '사진';

  @override
  String chatPhotoFrom(String name) {
    return '$name님의 사진';
  }

  @override
  String get chatPhotoFromYou => '내가 보낸 사진';

  @override
  String get chatImageFailed => '이미지를 불러오지 못했어요.';

  @override
  String get chatEdited => '수정됨';

  @override
  String get chatEditing => '메시지 수정 중';

  @override
  String get chatReply => '답장';

  @override
  String chatReplyingTo(String name) {
    return '$name님에게 답장';
  }

  @override
  String get chatCancelReply => '답장 취소';

  @override
  String get chatWriteHint => '메시지 입력…';

  @override
  String get chatSend => '보내기';

  @override
  String get chatAttachImage => '이미지 첨부';

  @override
  String get chatRemoveImage => '이미지 삭제';

  @override
  String get chatImages => '이미지';

  @override
  String get chatLoadOlder => '이전 메시지 불러오기';

  @override
  String get chatNoMessages => '메시지가 없어요.';

  @override
  String get chatSayHello => '아직 메시지가 없어요. 인사를 건네 보세요!';

  @override
  String get chatClosedNote => '닫힌 포트예요. 채팅 기록은 읽기 전용이에요.';

  @override
  String get chatDeleteTitle => '이 메시지를 삭제할까요?';

  @override
  String get chatDeleteMessage => '포트의 모든 사람에게서 메시지가 삭제돼요.';

  @override
  String get chatMessageDeleted => '메시지가 삭제됐어요';

  @override
  String get chatTaskNoAccess => '나에게 배정된 작업이 아니에요. 포트 소유자, 관리자, 담당자만 열 수 있어요.';

  @override
  String chatMemberYou(String name) {
    return '$name(나)';
  }

  @override
  String chatPortDue(String date) {
    return '마감 $date';
  }

  @override
  String get chatOpenInPort => '포트에서 열기';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '읽지 않은 메시지 $count개');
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
  String get chatAttach => '첨부';

  @override
  String get chatAttachFile => '파일 첨부';

  @override
  String get chatPaste => '클립보드에서 붙여넣기';

  @override
  String get chatCopied => '복사됨';

  @override
  String get chatCopyFailed => '복사할 수 없습니다';

  @override
  String get chatCopyText => '텍스트 복사';

  @override
  String get chatCopyImage => '이미지 복사';

  @override
  String chatCopyFile(String name) {
    return '$name 복사';
  }

  @override
  String get notifUnread => '읽지 않음';

  @override
  String get notifMarkAllRead => '모두 읽음으로 표시';

  @override
  String get notifShowOlder => '이전 알림 보기';

  @override
  String get notifCaughtUp => '모두 확인했어요';

  @override
  String get notifCaughtUpHint => '읽지 않은 알림이 없어요.';

  @override
  String get notifEmpty => '아직 알림이 없어요';

  @override
  String get notifEmptyHint => '초대, 요청, 제안, 작업 업데이트가 여기에 표시돼요.';

  @override
  String get portsSearchHint => '포트 검색';

  @override
  String get portsRoleOwner => '소유';

  @override
  String get portsRoleMember => '참여';

  @override
  String get portsEmptyTitle => '포트가 없어요';

  @override
  String get portsEmptyHint => '다른 필터를 선택하거나 새 포트를 시작해 보세요.';

  @override
  String get portStatusTrack => '순조로움';

  @override
  String get portStatusRisk => '위험';

  @override
  String get portVisibilityPublic => '공개';

  @override
  String get portVisibilityLink => '링크';

  @override
  String get portVisibilityPrivate => '비공개';

  @override
  String get portVisibilityPublicHint => '탐색에 표시되며 누구나 참여를 요청할 수 있어요';

  @override
  String get portVisibilityLinkHint => '목록에는 없고, 링크가 있으면 누구나 보고 요청할 수 있어요';

  @override
  String get portVisibilityPrivateHint => '팀원만 볼 수 있어요';

  @override
  String get portRoleAdmin => '관리자';

  @override
  String portOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '진행 중인 작업 $count개');
    return '$_temp0';
  }

  @override
  String get portNoOpenTasks => '진행 중인 작업 없음';

  @override
  String get portCreateAction => '포트 만들기';

  @override
  String get portName => '이름';

  @override
  String get portNameHint => '예: 모바일 앱 리디자인';

  @override
  String portPriceLabel(String currency) {
    return '금액, $currency';
  }

  @override
  String get portPriceHint => '예: 1500';

  @override
  String get portOptional => '선택';

  @override
  String get portDescriptionHint => '목표, 범위, 링크…';

  @override
  String get portVisibility => '공개 범위';

  @override
  String get portChat => '포트 채팅';

  @override
  String get portTabTimers => '타이머';

  @override
  String get portTabHiring => '채용';

  @override
  String get portTabDocuments => '문서';

  @override
  String portOwnerLine(String name) {
    return '소유자: $name';
  }

  @override
  String get portClosedNote => '닫힌 포트예요. 기록은 읽기 전용으로 남아요.';

  @override
  String get portAbout => '포트 소개';

  @override
  String get portPrice => '금액';

  @override
  String get portNoFixedPrice => '고정 금액 없음';

  @override
  String get portHiringOpen => '모집 중';

  @override
  String get portHiringPaused => '일시중지';

  @override
  String get portHiringPausedButton => '채용이 일시중지되었어요';

  @override
  String get portOpenRoles => '모집 역할';

  @override
  String get portAnyRole => '모든 역할. 어떻게 도울 수 있는지 소유자에게 알려 주세요.';

  @override
  String get portMyStatusRequest => '요청을 보냈어요. 소유자의 응답을 기다리는 중';

  @override
  String get portMyStatusCandidate => '후보자예요';

  @override
  String get portMyStatusRejected => '요청이 거절되었어요';

  @override
  String get portMyStatusInvited => '이 포트에 초대받았어요';

  @override
  String get portInvitationAccepted => '포트에 참여했어요';

  @override
  String get portViewOffer => '제안 보기';

  @override
  String get portRequestSent => '요청을 보냈어요';

  @override
  String get portJoinTitle => '참여 요청';

  @override
  String portJoinHint(String name) {
    return '$name의 소유자가 요청을 검토해요.';
  }

  @override
  String portJoinPrice(String currency) {
    return '희망 금액, $currency';
  }

  @override
  String get portStatProgressHint => '작업 난이도 반영';

  @override
  String get portStatOpen => '진행 중인 작업';

  @override
  String portStatOpenHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '백로그 $count개', zero: '백로그 없음');
    return '$_temp0';
  }

  @override
  String get portStatReview => '검토 대기';

  @override
  String get portStatNothingWaiting => '대기 중인 항목 없음';

  @override
  String get portPaid => '지급됨';

  @override
  String portPaidOf(String paid, String total) {
    return '$total 중 $paid';
  }

  @override
  String get portUpdated => '업데이트';

  @override
  String get portView => '보기';

  @override
  String get portOpenTasksAction => '작업 열기';

  @override
  String get portOnlyOwnerManages => '소유자만 멤버를 추가하거나 제거할 수 있어요';

  @override
  String get portInviteHint => '상대에게 알림이 가고 수락하면 참여해요.';

  @override
  String get portInviteSend => '초대 보내기';

  @override
  String portInviteSent(String name) {
    return '$name님에게 초대를 보냈어요';
  }

  @override
  String get portUsernameHint => '예: omar_haddad';

  @override
  String get portMemberTitle => '직함';

  @override
  String portAgreed(String amount) {
    return '합의 $amount';
  }

  @override
  String get portLockedUntilClose => '포트가 닫힐 때까지 잠김';

  @override
  String portAdminOn(String name) {
    return '$name님이 관리자가 되었어요';
  }

  @override
  String portAdminOff(String name) {
    return '$name님은 더 이상 관리자가 아니에요';
  }

  @override
  String get portRemove => '제거';

  @override
  String portRemoveTitle(String name) {
    return '$name님을 제거할까요?';
  }

  @override
  String get portRemoveMessage => '이 포트에 접근할 수 없게 돼요.';

  @override
  String portRemoved(String name) {
    return '$name님을 제거했어요';
  }

  @override
  String get portPendingInvites => '대기 중인 초대';

  @override
  String portInvitedAgo(String time) {
    return '$time 초대함';
  }

  @override
  String get portWaiting => '대기 중';

  @override
  String get portKeep => '유지';

  @override
  String get portInviteCancel => '초대 취소';

  @override
  String portInviteCancelTitle(String name) {
    return '$name님의 초대를 취소할까요?';
  }

  @override
  String get portInviteCancelMessage => '초대가 더 이상 유효하지 않게 돼요. 나중에 다시 초대할 수 있어요.';

  @override
  String get portInviteCancelled => '초대를 취소했어요';

  @override
  String get portStageRequested => '요청함';

  @override
  String get portStageCandidates => '후보자';

  @override
  String get portStageAccepted => '수락됨';

  @override
  String get portStageRejected => '거절됨';

  @override
  String get portStageRequestedEmpty => '새 요청이 없어요.';

  @override
  String get portStageCandidatesEmpty => '아직 후보자가 없어요. 요청함에서 추가하세요.';

  @override
  String get portStageAcceptedEmpty => '수락된 사람이 아직 없어요.';

  @override
  String get portStageRejectedEmpty => '거절된 요청이 없어요.';

  @override
  String get portHiringStateClosed => '닫힌 포트라 채용이 끝났어요';

  @override
  String get portHiringStateOpen => '채용 중이에요. 누구나 참여를 요청할 수 있어요';

  @override
  String get portHiringStatePaused => '채용이 일시중지되어 새 요청을 받지 않아요';

  @override
  String get portPause => '일시중지';

  @override
  String get portPauseTitle => '채용을 일시중지할까요?';

  @override
  String get portPauseMessage => '새 요청을 보낼 수 없게 돼요. 기존 요청은 그대로 유지돼요.';

  @override
  String get portPauseConfirm => '채용 일시중지';

  @override
  String get portHiringStartedToast => '채용을 시작했어요';

  @override
  String get portHiringPausedToast => '채용을 일시중지했어요';

  @override
  String get portApplicant => '지원자';

  @override
  String portRequestedOn(String date) {
    return '$date 요청';
  }

  @override
  String portAsked(String amount) {
    return '희망 $amount';
  }

  @override
  String portOfferBadge(String amount) {
    return '제안 $amount, 대기 중';
  }

  @override
  String get portReject => '거절';

  @override
  String portRejectTitle(String name) {
    return '$name님을 거절할까요?';
  }

  @override
  String get portRejectMessage => '요청이 거절됨으로 이동해요.';

  @override
  String portRejected(String name) {
    return '$name님을 거절했어요';
  }

  @override
  String get portReconsiderConfirm => '다시 검토';

  @override
  String portReconsiderTitle(String name) {
    return '$name님을 다시 검토할까요?';
  }

  @override
  String get portReconsiderMessage => '요청이 요청함으로 돌아가요.';

  @override
  String portMovedToRequested(String name) {
    return '$name님을 요청함으로 옮겼어요';
  }

  @override
  String portCandidateTitle(String name) {
    return '$name님을 후보자에 추가할까요?';
  }

  @override
  String portCandidateMessage(String role) {
    return '$role 역할로 지원했어요.';
  }

  @override
  String portCandidateMessageOffer(String role) {
    return '$role 역할로 지원했어요. 추가한 뒤 제안을 보낼 수 있어요.';
  }

  @override
  String portAddedCandidate(String name) {
    return '$name님을 후보자에 추가했어요';
  }

  @override
  String portAcceptTitle(String name) {
    return '$name님을 수락할까요?';
  }

  @override
  String portAcceptMessage(String name, String port, String role) {
    return '$name님이 $port에 $role 역할로 참여해요.';
  }

  @override
  String portJoinedPort(String name, String port) {
    return '$name님이 $port에 참여했어요';
  }

  @override
  String get portJoinedBadge => '포트에 참여함';

  @override
  String get portOffer => '제안';

  @override
  String portOfferTitleOwner(String name) {
    return '$name님에게 보낼 제안';
  }

  @override
  String portOfferTitleCandidate(String name) {
    return '$name님의 제안';
  }

  @override
  String portOfferForRole(String applicant, String port) {
    return '$applicant님 · $port';
  }

  @override
  String portOfferFrom(String name) {
    return '보낸 사람: $name';
  }

  @override
  String get portOfferMake => '제안하기';

  @override
  String get portOfferChange => '제안 수정';

  @override
  String get portOfferSend => '제안 보내기';

  @override
  String get portOfferSent => '제안을 보냈어요';

  @override
  String get portOfferAsked => '희망 금액';

  @override
  String get portOfferYourBid => '내 희망 금액';

  @override
  String get portOfferAgreed => '합의 금액';

  @override
  String get portOfferPendingTitle => '대기 중인 제안';

  @override
  String get portOfferWaiting => '응답 대기 중';

  @override
  String portOfferWaitingFor(String name) {
    return '$name님의 응답을 기다리고 있어요.';
  }

  @override
  String get portOfferClosedHint => '닫힌 포트라 제안은 거절만 할 수 있어요.';

  @override
  String portOfferAcceptHint(String port) {
    return '수락하면 $port에 참여해요. 금액은 포트가 닫힐 때 지급돼요.';
  }

  @override
  String get portOfferAccept => '제안 수락';

  @override
  String portOfferJoined(String port) {
    return '$port에 참여했어요';
  }

  @override
  String get portOfferDeclinedToast => '제안을 거절했어요';

  @override
  String get portOfferWithdraw => '철회';

  @override
  String get portOfferWithdrawnToast => '제안을 철회했어요';

  @override
  String get portOfferNone => '아직 제안이 없어요. 소유자가 후보자를 검토 중이에요.';

  @override
  String get portOfferPayFirst => '먼저 포트 금액을 결제해 주세요. 결제가 확인되면 제안을 보낼 수 있어요.';

  @override
  String portOfferAmount(String currency) {
    return '금액, $currency';
  }

  @override
  String portOfferAvailable(String amount) {
    return '포트 금액 중 최대 $amount까지 남았어요.';
  }

  @override
  String get portOfferNote => '메모';

  @override
  String get portOfferNoteHint => '범위, 일정, 마일스톤…';

  @override
  String get portOfferHistory => '내역';

  @override
  String get portOfferAccepted => '수락됨';

  @override
  String get portOfferDeclined => '거절됨';

  @override
  String get portOfferWithdrawn => '철회됨';

  @override
  String get portOfferPending => '대기 중';

  @override
  String portOfferAnswered(String created, String responded) {
    return '$created, 응답 $responded';
  }

  @override
  String get portDocSearch => '이름 또는 키로 검색';

  @override
  String portUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count개 업로드 중…');
    return '$_temp0';
  }

  @override
  String portUploaded(String file, String key) {
    return '$file 업로드됨 ($key)';
  }

  @override
  String portDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '파일 $count개');
    return '$_temp0';
  }

  @override
  String get portDocEmptyTitle => '문서가 아직 없어요';

  @override
  String get portDocEmptyHint => '명세서, 스프레드시트, PDF, 이미지를 한 번 업로드하면 채팅에서 키로 언급해 대화할 수 있어요.';

  @override
  String get portDocEmptyClosed => '닫힌 포트이며 문서가 없어요.';

  @override
  String portDocNoMatch(String query) {
    return '“$query”와 일치하는 문서가 없어요.';
  }

  @override
  String get portDocKindSheet => '스프레드시트';

  @override
  String get portDocKindPdf => 'PDF';

  @override
  String portCopyKey(String key) {
    return '$key 복사';
  }

  @override
  String portKeyCopied(String key) {
    return '$key 복사됨. 채팅에 붙여넣으세요';
  }

  @override
  String portDownload(String name) {
    return '$name 다운로드';
  }

  @override
  String get portDocOpenFailed => '이 파일을 열 수 없어요.';

  @override
  String get portDocDeleteMessage => '이 문서를 언급한 채팅 메시지에는 삭제된 문서로 표시돼요.';

  @override
  String portDocDeleted(String name) {
    return '$name 삭제됨';
  }

  @override
  String get portSettingsGeneral => '일반';

  @override
  String get portSettingsJobPost => '채용 공고';

  @override
  String get portSettingsSaved => '설정을 저장했어요';

  @override
  String get portPriceVerifiedHint => '고정 금액이에요. 결제가 완료되면 공고에 결제 확인됨이 표시돼요.';

  @override
  String get portRolesHint => '쉼표로 구분해요. 참여를 요청할 때 하나를 선택해요.';

  @override
  String get portRolesPlaceholder => '프런트엔드 엔지니어, 디자이너';

  @override
  String get portPayment => '결제';

  @override
  String portPay(String amount) {
    return '$amount 결제';
  }

  @override
  String get portPayStarting => '시작하는 중…';

  @override
  String portPayHintVerified(String amount) {
    return '$amount 결제 완료. 공고에 결제 확인됨이 표시돼요.';
  }

  @override
  String get portPayHintNothing => '이 포트에 결제한 금액이 없어요.';

  @override
  String get portPayHintNoPrice => '먼저 금액을 설정한 뒤 결제하면 결제 확인됨이 표시돼요.';

  @override
  String get portPayHintSave => '결제하기 전에 새 금액을 저장하세요.';

  @override
  String portPayHintPay(String amount) {
    return '$amount 결제 시 공고에 결제 확인됨이 표시돼요.';
  }

  @override
  String portPaymentWaiting(String amount, String time) {
    return '$time에 시작한 $amount 결제가 결제 시스템의 확인을 기다리고 있어요.';
  }

  @override
  String portPaymentPaidOn(String created, String paid) {
    return '$created, 결제 $paid';
  }

  @override
  String get portPaymentPending => '대기 중';

  @override
  String get portPaymentPaid => '결제됨';

  @override
  String get portPaymentCancelled => '취소됨';

  @override
  String get portPaymentRefunded => '환불됨';

  @override
  String get portCloseHint => '포트를 완료 처리하고, 모든 멤버에게 합의된 금액을 지급하며, 사용하지 않은 금액을 돌려받아요. 되돌릴 수 없어요.';

  @override
  String get portCloseReview => '검토 후 닫기';

  @override
  String get portClosedPaid => '팀에 지급했어요. 금액은 각자의 수익 잔액에 들어가요.';

  @override
  String get portTransferRefund => '미사용 금액';

  @override
  String portFeeLine(String amount, String fee) {
    return '$amount, 수수료 $fee';
  }

  @override
  String portFee(String amount) {
    return '수수료 $amount';
  }

  @override
  String portCloseModalTitle(String name) {
    return '$name 닫을까요?';
  }

  @override
  String get portCloseModalHint => '아래 모든 사람에게 포트 금액에서 지급돼요. 되돌릴 수 없어요.';

  @override
  String get portCloseRefund => '금액 중 미사용분';

  @override
  String get portCloseNothing => '이 포트에 결제한 금액이 없어서 완료 처리만 돼요.';

  @override
  String portClosePaid(String amount) {
    return '$amount 지급';
  }

  @override
  String portClosePaidFee(String paid, String percent, String total) {
    return '$paid 지급, Portfly 수수료 $percent% = $total';
  }

  @override
  String get portClosedToast => '포트를 닫고 팀에 지급했어요';

  @override
  String get portDangerZone => '위험 영역';

  @override
  String get portDeleteHint => '모든 작업, 문서, 채팅, 멤버, 채용 데이터가 삭제돼요. 결제 금액이 있는 포트는 먼저 닫아야 해요.';

  @override
  String get portDeleteMessage => '모든 작업, 문서, 채팅, 멤버, 채용 데이터가 삭제돼요. 되돌릴 수 없어요.';

  @override
  String get portDeleteConfirm => '포트 삭제';

  @override
  String get portUnsaved => '저장하지 않은 변경 사항이 있어요';

  @override
  String get portDiscard => '버리기';

  @override
  String get portAnalyticsCompleted => '완료됨';

  @override
  String portAnalyticsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '전체 작업 $count개');
    return '$_temp0';
  }

  @override
  String get portAnalyticsBugs => '열린 버그';

  @override
  String get portAnalyticsNoBugs => '열린 버그 없음';

  @override
  String get portAnalyticsFixBugs => '다음 릴리스 전에 수정하세요';

  @override
  String get portNoPriceSet => '금액 미설정';

  @override
  String get portAnalyticsByStatus => '상태별 작업';

  @override
  String get portAnalyticsByStatusHint => '보드와 백로그 합계';

  @override
  String get portAnalyticsWorkload => '업무량';

  @override
  String get portAnalyticsWorkloadHint => '멤버별 진행 중인 작업(난이도 반영)';

  @override
  String portAnalyticsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count개 진행 중');
    return '$_temp0';
  }

  @override
  String get portAnalyticsByType => '유형별 작업';

  @override
  String get portAnalyticsByTypeHint => '스토리, 작업, 버그';

  @override
  String get portAnalyticsFunnel => '채용 현황';

  @override
  String get portAnalyticsFunnelHint => '단계별 지원자';

  @override
  String get portStatusReviewTask => '검토';

  @override
  String get portTypeStories => '스토리';

  @override
  String get portTypeBugs => '버그';

  @override
  String get portCreateDiscardTitle => '이 포트를 삭제할까요?';

  @override
  String get portCreateDiscardHint => '입력한 내용은 저장되지 않습니다.';

  @override
  String get portCreateDiscard => '삭제';

  @override
  String get portStepBasicsTitle => '어떤 포트인가요?';

  @override
  String get portStepBasicsHint => '명확한 이름을 정하고 목표를 설명하세요.';

  @override
  String get portStepTermsTitle => '가격과 마감일';

  @override
  String get portStepTermsHint => '둘 다 나중에 변경할 수 있습니다.';

  @override
  String get portStepTeamTitle => '누가 볼 수 있나요?';

  @override
  String get portStepTeamHint => '공개 범위와 필요한 역할을 선택하세요.';

  @override
  String portStepOf(String step, String total) {
    return '$step/$total단계';
  }

  @override
  String get portNext => '다음';

  @override
  String get portPreview => '미리 보기';

  @override
  String portInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count일 후');
    return '$_temp0';
  }

  @override
  String get portRolesLabel => '필요한 역할';

  @override
  String get portRoleAdd => '역할 추가';

  @override
  String get portRoleRemove => '역할 제거';

  @override
  String portInvitedTo(String port) {
    return '$port에 초대되었습니다';
  }

  @override
  String get portsAssignedToMe => '내게 배정됨';

  @override
  String get portsDueSoon => '곧 마감';

  @override
  String get portsNoMyTasks => '내게 배정된 진행 중인 작업이 없어요.';

  @override
  String get portsSelectHint => '포트를 선택하면 요약을 보고 열 수 있어요.';

  @override
  String get portYourRole => '내 역할';

  @override
  String get portProfessions => '직업';

  @override
  String get portSkills => '기술';

  @override
  String get portProfessionsSearch => '직업 검색…';

  @override
  String get portSkillsSearch => '기술 검색…';

  @override
  String get portTagsAddMore => '더 추가…';

  @override
  String portProfessionsLimit(String max) {
    return '직업 최대 $max개';
  }

  @override
  String portSkillsLimit(String max) {
    return '기술은 최대 $max개';
  }

  @override
  String portProfessionsEmpty(String query) {
    return '“$query”와 일치하는 직업이 없습니다';
  }

  @override
  String portSkillsEmpty(String query) {
    return '“$query”와 일치하는 기술이 없어요';
  }

  @override
  String portTagRemove(String name) {
    return '$name 삭제';
  }

  @override
  String get settingsAppearance => '화면';

  @override
  String get theme => '테마';

  @override
  String get themeSystem => '시스템';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get settingsProfileHint => '사진, 이름, 소개, 업무 설정.';

  @override
  String get settingsSecurity => '보안';

  @override
  String get settingsSecurityHint => '비밀번호, 2단계 로그인, 전화번호, 기기.';

  @override
  String get settingsBilling => '요금제와 한도';

  @override
  String get settingsBillingHint => '내 요금제, 사용량, Premium 혜택.';

  @override
  String get settingsPlanFree => '무료';

  @override
  String get settingsPlanTitle => '내 요금제';

  @override
  String get settingsCurrentPlan => '현재 요금제';

  @override
  String get settingsPlanFreeHint => 'Premium을 사용하면 하루 요청과 포트를 더 만들고, 더 큰 팀을 꾸리고, 검색 상단에 노출돼요.';

  @override
  String get settingsPaymentSoon => '온라인 결제는 곧 지원돼요.';

  @override
  String get settingsCompare => '무료 vs Premium';

  @override
  String get settingsCompareHint => '일일 한도는 최근 24시간 기준이에요. Premium이 끝나도 삭제되는 건 없지만, 무료 한도를 넘어 추가할 수는 없어요.';

  @override
  String get settingsUnlimited => '무제한';

  @override
  String get settingsLimitActivePorts => '활성 포트';

  @override
  String get settingsStorageByPort => '포트별 저장 공간';

  @override
  String get settingsStorageHint => '포트별로 차지하는 공간을 확인해요.';

  @override
  String settingsStorageOf(String size) {
    return '/ $size';
  }

  @override
  String get settingsStorageChatImagesTitle => '채팅 이미지';

  @override
  String settingsStorageUpsell(String size) {
    return 'Premium에서는 $size를 쓸 수 있어요.';
  }

  @override
  String get settingsStorageEmpty => '아직 파일이 없어요';

  @override
  String get settingsStorageEmptyHint => '포트의 문서와 채팅 이미지가 누가 올렸든 여기에 표시돼요.';

  @override
  String get settingsSeePremium => 'Premium 보기';

  @override
  String get settingsStorageByPortHint => '모든 포트의 파일은 누가 올렸든 내 저장 공간에 포함돼요. 완료된 포트도 포함되니 필요 없는 파일은 삭제해 주세요.';

  @override
  String settingsStorageChatImages(String size) {
    return '채팅 이미지 $size';
  }

  @override
  String get settingsLimitDailyPorts => '하루 새 포트';

  @override
  String get settingsLimitMembers => '포트당 멤버';

  @override
  String get settingsLimitStorage => '저장 공간';

  @override
  String get settingsLimitInvites => '하루 초대';

  @override
  String get settingsLimitRequests => '하루 요청';

  @override
  String get settingsLimitOpenRequests => '동시 대기 요청';

  @override
  String get settingsLimitProjects => '쇼케이스 항목';

  @override
  String get settingsLimitPhotos => '항목당 사진';

  @override
  String get settingsLimitFeatured => '대표 항목';

  @override
  String get settingsLimitSkills => '기술';

  @override
  String get settingsLimitAnalyticsDays => '프로필 분석 기록';

  @override
  String get settingsPerkTop => '지원자 목록 상단 노출';

  @override
  String get settingsPerkSearch => '전문가 검색 상위 노출';

  @override
  String get settingsUsagePorts => '새 포트, 24시간';

  @override
  String get settingsUsageRequests => '요청, 24시간';

  @override
  String get settingsUsageOpenRequests => '대기 중인 요청';

  @override
  String get settingsUsageInvites => '초대, 24시간';

  @override
  String get settingsUploadPhoto => '사진 업로드';

  @override
  String get settingsRemovePhoto => '삭제';

  @override
  String get settingsRemovePhotoTitle => '프로필 사진을 삭제할까요?';

  @override
  String get settingsRemovePhotoMessage => '대신 이름 이니셜이 표시돼요.';

  @override
  String get settingsPhotoHint => '정사각형으로 잘리며 400×400px 이상이어야 해요. JPEG, PNG, WebP.';

  @override
  String get settingsPhotoUpdated => '사진을 변경했어요';

  @override
  String get settingsPhotoRemoved => '사진을 삭제했어요';

  @override
  String get settingsVerifiedName => '서류로 인증되었어요. 이름을 바꾸려면 고객지원팀에 문의해 주세요.';

  @override
  String get settingsBio => '소개';

  @override
  String get settingsBioHint => '기술, 경력, 학력은 포트폴리오에 있어요.';

  @override
  String get settingsBirthday => '생일';

  @override
  String get settingsTimezone => '시간대';

  @override
  String get settingsNothingFound => '결과가 없어요';

  @override
  String get settingsOpenToWorkHint => '공개 프로필에 표시되어 클라이언트와 포트 소유자가 새 일을 받는다는 걸 알 수 있어요.';

  @override
  String get settingsPasswordHintNever => '다른 곳에서 쓰지 않는 강력한 비밀번호를 사용하세요.';

  @override
  String settingsPasswordChangedAgo(String ago) {
    return '마지막 변경: $ago';
  }

  @override
  String get settingsCurrentPassword => '현재 비밀번호';

  @override
  String get settingsOtherDevicesSignedOut => '다른 기기는 로그아웃돼요.';

  @override
  String get settingsPasswordChanged => '비밀번호가 변경되었고 다른 기기는 로그아웃되었어요.';

  @override
  String get settingsEnabled => '사용 중';

  @override
  String get settingsConnected => '연결됨';

  @override
  String get settingsSetUp => '설정';

  @override
  String get settingsDisable => '끄기';

  @override
  String get settingsChange => '변경';

  @override
  String get settingsConnect => '연결';

  @override
  String get settingsDisconnect => '연결 해제';

  @override
  String get settingsConfirm => '확인';

  @override
  String get settingsTotpOnHint => '켜짐 — 로그인할 때 앱의 코드를 입력해요.';

  @override
  String get settingsTotpOffHint => 'Google Authenticator, 1Password, Aegis 등의 코드를 사용해요.';

  @override
  String get settingsTotpSetupTitle => '인증 앱 설정';

  @override
  String get settingsTotpDisableTitle => '인증 앱을 끌까요?';

  @override
  String get settingsTotpScan => '인증 앱으로 QR 코드를 스캔한 다음 표시되는 6자리 코드를 입력해 주세요.';

  @override
  String get settingsOpenAuthenticator => '인증 앱 열기';

  @override
  String get settingsManualKey => '스캔할 수 없나요? 이 키를 직접 입력하세요';

  @override
  String get settingsKeyCopied => '키를 복사했어요';

  @override
  String get settingsAppCode => '앱의 코드';

  @override
  String get settingsConfirmPassword => '비밀번호 확인';

  @override
  String get settingsTurnOn => '켜기';

  @override
  String get settingsTotpOff => '인증 앱이 꺼져 있어요.';

  @override
  String get settingsRecoveryTitle => '복구 코드를 저장하세요';

  @override
  String get settingsRecoveryHint => '각 코드는 한 번만 사용할 수 있습니다. 안전한 곳에 보관하세요. 비밀번호를 잊으면 코드 하나로 재설정되며 인증 앱이 해제됩니다.';

  @override
  String get settingsCodesCopied => '코드를 복사했어요';

  @override
  String get settingsSavedThem => '저장했어요';

  @override
  String get settingsPhoneTelegram => '전화번호 및 Telegram';

  @override
  String settingsPhoneOnHint(String phone) {
    return '$phone — 이 번호로 로그인하고, 코드와 비밀번호 재설정은 Telegram으로 받아요.';
  }

  @override
  String get settingsPhoneOffHint => 'Telegram 봇으로 전화번호를 연결하면 번호로 로그인하고 비밀번호를 재설정할 수 있어요.';

  @override
  String get settingsLinkPhoneTitle => '전화번호 연결';

  @override
  String get settingsPhoneNumber => '전화번호';

  @override
  String settingsPhoneCodeWaiting(String phone) {
    return '$phone 번호가 Telegram 봇에서 확인되었다면 코드가 해당 Telegram에 도착해 있어요.';
  }

  @override
  String get settingsBotStep => '코드가 없나요? 봇을 열어 “내 번호 보내기”를 눌러 번호를 확인한 다음 코드를 다시 받으세요.';

  @override
  String get settingsOpenBot => 'Telegram 봇 열기';

  @override
  String get settingsChangeNumber => '번호 변경';

  @override
  String settingsResendIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(seconds, locale: localeName, other: '$seconds초 후 다시 보내기');
    return '$_temp0';
  }

  @override
  String get settingsPhoneLinked => '전화번호와 Telegram이 연결되었어요.';

  @override
  String get settingsPhoneUnlinked => '전화번호와 Telegram 연결이 해제되었어요.';

  @override
  String get settingsUnlinkPhoneTitle => '전화번호와 Telegram 연결을 해제할까요?';

  @override
  String get settingsUnlinkPhoneHint => '이 번호로 로그인할 수 없고, 로그인 코드와 비밀번호 재설정이 더 이상 Telegram으로 전송되지 않아요.';

  @override
  String get settingsProofConfirmWith => '본인 확인 방법';

  @override
  String get settingsProofTelegramOption => '현재 Telegram';

  @override
  String get settingsProofTelegramLabel => '현재 Telegram으로 받은 코드';

  @override
  String get settingsProofTelegramHint => '이 계정에 연결된 Telegram으로 보냈어요.';

  @override
  String get settingsProofTotpHint => '인증 앱을 열고 6자리 코드를 입력해 주세요.';

  @override
  String get settingsProofSessionOption => 'Telegram을 잃어버렸어요';

  @override
  String get settingsProofSessionHint => '코드가 필요 없어요. 로그인한 지 어느 정도 지난 기기에서만 가능해요.';

  @override
  String get settingsSessions => '활성 세션';

  @override
  String settingsSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count대 기기에서 로그인 중');
    return '$_temp0';
  }

  @override
  String settingsSessionTooNew(String date) {
    return '안전을 위해 이 기기는 $date부터 다른 기기를 로그아웃할 수 있어요. 이 기기는 언제든 로그아웃할 수 있어요.';
  }

  @override
  String get settingsThisDevice => '이 기기';

  @override
  String get settingsThisDeviceName => '이 기기';

  @override
  String get settingsUnknownDevice => '알 수 없는 기기';

  @override
  String get settingsUnknownLocation => '알 수 없는 위치';

  @override
  String get settingsActiveNow => '지금 사용 중';

  @override
  String get settingsSignOut => '로그아웃';

  @override
  String settingsSignOutDeviceTitle(String device) {
    return '$device에서 로그아웃할까요?';
  }

  @override
  String get settingsSignOutDeviceMessage => '해당 기기는 다시 로그인해야 해요.';

  @override
  String get settingsDeviceSignedOut => '기기를 로그아웃했어요.';

  @override
  String get settingsSignOutOthers => '다른 기기 로그아웃';

  @override
  String get settingsSignOutOthersTitle => '다른 기기를 로그아웃할까요?';

  @override
  String settingsSignOutOthersMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '다른 기기 $count대는 다시 로그인해야 해요. 이 기기는 로그인 상태로 유지돼요.');
    return '$_temp0';
  }

  @override
  String get settingsOthersSignedOut => '다른 기기를 로그아웃했어요.';

  @override
  String get settingsSignOutEverywhere => '모든 기기 로그아웃';

  @override
  String get settingsSignOutEverywhereTitle => '모든 기기에서 로그아웃할까요?';

  @override
  String get settingsSignOutEverywhereMessage => '이 기기를 포함한 모든 기기가 로그아웃돼요. 다시 로그인해야 해요.';

  @override
  String get settingsActivity => '최근 로그인 활동';

  @override
  String get settingsNoActivity => '아직 활동이 없어요';

  @override
  String get settingsEventReset => '비밀번호 재설정';

  @override
  String get settingsResultSuccess => '성공';

  @override
  String get settingsResultFailed => '실패';

  @override
  String get settingsResultIncomplete => '완료되지 않음';

  @override
  String get settingsUsernameChange => '사용자 이름 변경';

  @override
  String get settingsUsernameNew => '새 사용자 이름';

  @override
  String get settingsUsernameRule => '한 달에 한 번 변경할 수 있습니다.';

  @override
  String get settingsUsernameWarning => '한 달에 한 번 변경할 수 있습니다. 이전 사용자 이름의 링크는 더 이상 작동하지 않습니다.';

  @override
  String settingsUsernameNext(String date) {
    return '$date에 다시 변경할 수 있습니다.';
  }

  @override
  String get settingsUsernameVerified => '인증된 계정은 사용자 이름을 변경할 수 없습니다.';

  @override
  String get settingsUsernameChanged => '사용자 이름이 변경되었습니다.';

  @override
  String settingsUsernameConfirmTitle(String username) {
    return '사용자 이름을 @$username(으)로 변경할까요?';
  }

  @override
  String get settingsUsernameConfirmHint => '30일 동안 다시 변경할 수 없습니다.';

  @override
  String get settingsDesktop => '이 컴퓨터';

  @override
  String get settingsDesktopAlerts => '화면에 알림 표시';

  @override
  String get settingsDesktopAlertsHint => '새 메시지, 작업, 요청. 열려 있는 채팅은 알리지 않습니다.';

  @override
  String get settingsDesktopTray => '닫아도 계속 실행';

  @override
  String get settingsDesktopTrayHint => '창은 닫히고 시계 옆 아이콘은 남습니다.';

  @override
  String get settingsDesktopAutostart => '컴퓨터가 켜질 때 열기';

  @override
  String settingsDesktopVersion(String version) {
    return '버전 $version';
  }

  @override
  String get settingsDesktopTimer => '다른 창 위에 타이머 표시';

  @override
  String get settingsDesktopTimerHint => '타이머가 실행되는 동안 작은 시계가 화면에 남습니다. 원하는 곳으로 옮기고 여기서 작업을 전환할 수 있습니다.';

  @override
  String get taskScreenTitle => '내 작업';

  @override
  String get taskScopeMine => '내 것';

  @override
  String get taskEditTitle => '작업 수정';

  @override
  String get taskCreate => '작업 만들기';

  @override
  String get taskDone => '완료';

  @override
  String taskProgressHint(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(total, locale: localeName, other: '작업 $total개 중 $done개 완료');
    return '$_temp0';
  }

  @override
  String taskPriorityOf(String name) {
    return '우선순위 $name';
  }

  @override
  String taskLevelOf(String name) {
    return '난이도 $name';
  }

  @override
  String get taskTabActive => '활성';

  @override
  String get taskTabDoing => '진행 중';

  @override
  String get taskTabDone => '완료됨';

  @override
  String get taskAllPorts => '모든 포트';

  @override
  String taskFilterOverdue(String count) {
    return '기한 지남 · $count';
  }

  @override
  String get taskFilterHigh => '높은 우선순위';

  @override
  String get taskClearFilters => '필터 지우기';

  @override
  String get taskQuickAddHint => '작업 추가… Enter 키';

  @override
  String taskAdded(String key) {
    return '$key 추가됨';
  }

  @override
  String taskDragToReorder(String key) {
    return '$key 이동: 드래그';
  }

  @override
  String get taskEmptyTitle => '아무것도 없어요';

  @override
  String get taskEmptyFiltered => '필터와 일치하는 작업이 없어요.';

  @override
  String get taskEmptyCalm => '이 보기에는 작업이 없어요. 여유를 즐기세요.';

  @override
  String get taskEmptyTeam => '내가 소유하거나 관리하는 포트의 작업이 여기에 표시돼요.';

  @override
  String get taskEmptyMine => '내 포트에서 나에게 배정된 작업이 여기에 표시돼요.';

  @override
  String get taskUpdated => '업데이트';

  @override
  String get taskUnassigned => '담당자 없음';

  @override
  String get taskFieldLevel => '난이도';

  @override
  String get taskFieldAssignees => '담당자';

  @override
  String get taskFieldPlace => '추가 위치';

  @override
  String get taskTitleHint => '예: 실패한 결제에 재시도 버튼 추가';

  @override
  String get taskDescriptionHint => '상세 내용, 링크, 완료 조건…';

  @override
  String get taskPlaceBoardHint => '바로 보드에 추가';

  @override
  String get taskPlaceBacklogHint => '나중을 위해 계획';

  @override
  String get taskNoPorts => '아직 포트가 없어요';

  @override
  String get taskNoPortsHint => '작업은 내가 소유하거나 관리하는 포트에 있어요. 먼저 포트를 만들어 주세요.';

  @override
  String taskDeleteTitle(String key) {
    return '$key 삭제할까요?';
  }

  @override
  String get taskDeleteMessage => '팀 전체의 포트에서 이 작업이 삭제돼요. 되돌릴 수 없어요.';

  @override
  String get taskDeleted => '작업을 삭제했어요';

  @override
  String get taskPortClosedNote => '닫힌 포트라 작업은 읽기 전용이에요.';

  @override
  String get taskReadOnlyNote => '포트 소유자, 관리자, 담당자만 이 작업을 변경할 수 있어요.';

  @override
  String get taskResume => '재개';

  @override
  String get taskPause => '일시정지';

  @override
  String get taskReopen => '다시 열기';

  @override
  String get taskYourTimer => '내 타이머';

  @override
  String get taskTimeSpent => '소요 시간';

  @override
  String taskTotalSpent(String time) {
    return '총 $time';
  }

  @override
  String get taskNoTimeTracked => '기록된 시간이 아직 없어요.';

  @override
  String get taskTimerDoneHint => '완료된 작업이에요. 시간을 기록하려면 다시 여세요.';

  @override
  String get taskTimerReviewHint => '검토 중인 작업이에요. 진행 중으로 돌아오면 다시 시간을 기록할 수 있어요.';

  @override
  String taskSpentMinutes(String minutes) {
    return '$minutes분';
  }

  @override
  String taskSpentHours(String hours) {
    return '$hours시간';
  }

  @override
  String taskBoardSummary(String done, String open) {
    return '열림 $open · 완료 $done';
  }

  @override
  String taskBacklogSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '아직 작업 탭에 없는 열린 작업 $count개');
    return '$_temp0';
  }

  @override
  String get taskBacklogPlanHint => '작업으로 옮길 항목은 포트 소유자와 관리자가 계획해요';

  @override
  String get taskBacklogEmpty => '백로그가 비어 있어요. 모든 작업이 작업 탭에 있어요.';

  @override
  String get taskMoveTo => '이동…';

  @override
  String get taskMoveToBoard => '작업으로 이동';

  @override
  String taskMovedToBoard(String key) {
    return '$key: 작업으로 이동했어요';
  }

  @override
  String get taskEmptyTodo => '할 일이 없어요. 백로그에서 작업을 옮기거나 새로 추가하세요.';

  @override
  String get taskEmptyProgress => '진행 중인 작업이 없어요.';

  @override
  String get taskEmptyReview => '검토 대기 중인 작업이 없어요.';

  @override
  String get taskEmptyDone => '완료된 작업이 아직 없어요.';

  @override
  String get taskPeriodWeek => '이번 주';

  @override
  String get taskPeriodMonth => '이번 달';

  @override
  String get taskPeriodAll => '전체 기간';

  @override
  String get taskPeriodTodayHint => '자정부터';

  @override
  String get taskPeriodWeekHint => '월요일부터';

  @override
  String get taskPeriodMonthHint => '1일부터';

  @override
  String get taskPeriodAllHint => '포트 시작부터';

  @override
  String get taskTimersMember => '멤버';

  @override
  String get taskTimersEveryone => '모두';

  @override
  String get taskTimersOnlyYours => '내 시간만 표시돼요';

  @override
  String get taskTimersTracked => '기록된 시간';

  @override
  String get taskTimersRunning => '실행 중';

  @override
  String taskTimersRunningHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '타이머 실행 중');
    return '$_temp0';
  }

  @override
  String get taskTimersNobody => '기록 중인 사람이 없어요';

  @override
  String taskTimersTasksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '시간이 기록된 작업');
    return '$_temp0';
  }

  @override
  String get taskTimersPeople => '인원';

  @override
  String get taskTimersPeopleHint => '시간을 기록한 사람';

  @override
  String get taskTimersEntries => '기록';

  @override
  String get taskTimersEntriesHint => '작업 세션';

  @override
  String get taskTimersLive => '실시간, 1초마다 갱신';

  @override
  String get taskTimersNoneRunning => '실행 중인 타이머가 없어요. 작업을 열고 시작을 눌러 시간을 기록하세요.';

  @override
  String get taskTimersByMember => '멤버별';

  @override
  String get taskTimersByTask => '작업별';

  @override
  String get taskTimersNothing => '이 기간에 기록된 시간이 없어요.';

  @override
  String get taskTimersLog => '시간 기록';

  @override
  String get taskTimersLogHint => '시작과 일시정지 내역, 최신순';

  @override
  String get taskTimersLogEmpty => '기록된 시간이 아직 없어요';

  @override
  String get taskTimersLogEmptyHint => '보드에서 작업을 열고 시작을 누르세요. 모든 작업 세션이 여기에 표시돼요.';

  @override
  String get taskTimersNow => '지금';

  @override
  String get commonHigh => '높음';

  @override
  String get commonMedium => '보통';

  @override
  String get commonLow => '낮음';

  @override
  String get taskLevelEasy => '쉬움';

  @override
  String get taskLevelNormal => '보통';

  @override
  String get taskLevelHard => '어려움';

  @override
  String get taskTypeStory => '스토리';

  @override
  String get commonTask => '작업';

  @override
  String get taskTypeBug => '버그';

  @override
  String get taskFilters => '필터';

  @override
  String get taskViewTable => '표';

  @override
  String get taskViewBoard => '보드';

  @override
  String get taskTimerRunning => '타이머 실행 중';

  @override
  String get taskTimerLong => '타이머가 아직 실행 중입니다 — 작업을 멈췄다면 일시정지하세요';

  @override
  String get taskTeamWorking => '지금 작업 중인 팀원';

  @override
  String get taskSortByPriority => '우선순위로 정렬';

  @override
  String get taskSortConfirmTitle => '우선순위로 정렬할까요?';

  @override
  String get taskSortConfirmText => '이 목록의 작업이 높음 → 보통 → 낮음 순서로 정렬됩니다. 직접 정한 순서는 바뀌며, 이후 다시 드래그할 수 있습니다.';

  @override
  String get taskSort => '정렬';

  @override
  String get taskSorted => '우선순위로 정렬했습니다';

  @override
  String taskSpentYears(String years) {
    return '$years년';
  }

  @override
  String taskSpentMonths(String months) {
    return '$months개월';
  }

  @override
  String taskSpentDays(String days) {
    return '$days일';
  }

  @override
  String taskSpentSeconds(String seconds) {
    return '$seconds초';
  }

  @override
  String get taskByStatus => '상태별';

  @override
  String get taskByPriority => '우선순위별';

  @override
  String get taskByPort => '포트별';

  @override
  String get taskSelectHint => '작업을 선택하면 상세 내용을 볼 수 있어요.';

  @override
  String get taskByPerson => '사람별';

  @override
  String taskPersonStat(String open, String percent) {
    return '열림 $open개 · $percent% 완료';
  }

  @override
  String get taskBoardNoPorts => '보드에는 내가 소유자이거나 관리자인 진행 중인 포트가 표시됩니다.';

  @override
  String get taskAddImages => '이미지 추가';

  @override
  String taskImageNumber(String number) {
    return '이미지 $number';
  }

  @override
  String taskImagesHint(String count) {
    return '최대 $count개.';
  }

  @override
  String taskImagesLimit(String count) {
    return '작업에는 이미지를 최대 $count개까지 첨부할 수 있어요.';
  }

  @override
  String taskCreatedImagesFailed(String key, String reason) {
    return '$key 작업을 만들었지만 일부 이미지는 업로드되지 않았어요: $reason';
  }

  @override
  String taskSavedImagesFailed(String reason) {
    return '저장했지만 일부 이미지는 업데이트되지 않았어요: $reason';
  }

  @override
  String get taskImagesOnly => '이미지만 첨부할 수 있어요. 다른 파일은 문서에 업로드하세요.';

  @override
  String get timerPanelPaused => '일시 정지됨';

  @override
  String get timerPanelMyTasks => '내 작업';

  @override
  String get timerPanelNoTasks => '다른 진행 중인 작업이 없습니다';

  @override
  String get timerPanelOpen => '작업 열기';
}
