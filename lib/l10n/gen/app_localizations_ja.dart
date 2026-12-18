// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get signIn => 'サインイン';

  @override
  String get signUp => 'アカウント作成';

  @override
  String get logOut => 'ログアウト';

  @override
  String get logOutConfirm => 'このデバイスで Portfly からログアウトしますか？';

  @override
  String get loginWelcome => 'おかえりなさい';

  @override
  String get loginHint => 'ユーザー名または電話番号でサインインします';

  @override
  String get loginField => 'ユーザー名または電話番号';

  @override
  String get password => 'パスワード';

  @override
  String get passwordRepeat => 'パスワード（確認）';

  @override
  String get passwordsDiffer => 'パスワードが一致しません';

  @override
  String get forgotPassword => 'パスワードをお忘れですか？';

  @override
  String get noAccount => 'Portfly は初めてですか？';

  @override
  String get haveAccount => 'アカウントをお持ちですか？';

  @override
  String get verifyTitle => '本人確認';

  @override
  String get methodTelegram => 'Telegram';

  @override
  String get methodTotp => '認証アプリ';

  @override
  String get verifyTelegramHint => 'Telegram に送信したコードを入力してください';

  @override
  String get verifyTotpHint => '認証アプリのコードを入力してください';

  @override
  String get code => 'コード';

  @override
  String get resendCode => 'コードを再送信';

  @override
  String get codeSent => 'コードを送信しました';

  @override
  String get useAnotherLogin => '別のアカウントを使う';

  @override
  String get signupTitle => 'Portfly に参加';

  @override
  String get signupHint => '仕事を見つけ、チームを作り、ポートフォリオを公開しましょう';

  @override
  String get firstName => '名';

  @override
  String get lastName => '姓';

  @override
  String get resetTitle => 'パスワードの再設定';

  @override
  String get resetHint => 'アカウントに連携した Telegram にコードを送信します';

  @override
  String get resetCodeHint => 'Telegram に届いたコードを入力してください。認証アプリを使用している場合は、代わりにリカバリーコードを入力してください。認証アプリはオフになります。';

  @override
  String get sendCode => 'コードを送信';

  @override
  String get newPassword => '新しいパスワード';

  @override
  String get authenticatorCode => '認証アプリのコード';

  @override
  String get changePassword => 'パスワードを変更';

  @override
  String get passwordChanged => 'パスワードを変更しました。サインインできます。';

  @override
  String get errGeneric => '問題が発生しました。もう一度お試しください。';

  @override
  String get errNetwork => 'サーバーに接続できません。インターネット接続を確認してください。';

  @override
  String get errUnauthorized => 'セッションの有効期限が切れました。もう一度サインインしてください。';

  @override
  String get errForbidden => 'この操作を行う権限がありません。';

  @override
  String get errNotFound => '見つかりません。';

  @override
  String get errTooManyRequests => 'リクエストが多すぎます。しばらくお待ちください。';

  @override
  String get errServer => 'サーバーで問題が発生しています。しばらくしてからお試しください。';

  @override
  String get retry => '再試行';

  @override
  String get cancel => 'キャンセル';

  @override
  String get close => '閉じる';

  @override
  String get save => '保存';

  @override
  String get saved => '保存しました';

  @override
  String get delete => '削除';

  @override
  String get edit => '編集';

  @override
  String get back => '戻る';

  @override
  String get next => '次へ';

  @override
  String get search => '検索';

  @override
  String get loading => '読み込み中…';

  @override
  String get showMore => 'さらに表示';

  @override
  String get language => '言語';

  @override
  String get minimize => '最小化';

  @override
  String get maximize => '最大化';

  @override
  String get restoreDown => '元に戻す';

  @override
  String get navPorts => 'ポート';

  @override
  String get navTasks => 'タスク';

  @override
  String get navMessages => 'メッセージ';

  @override
  String get navNotifications => '通知';

  @override
  String get navSettings => '設定';

  @override
  String get navProfile => 'プロフィール';

  @override
  String get justNow => 'たった今';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count分前');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count時間前');
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count日前');
    return '$_temp0';
  }

  @override
  String get phoneRequiredTitle => '電話番号を認証してください';

  @override
  String get phoneRequiredAction => 'セキュリティ設定を開く';

  @override
  String get dateClear => 'クリア';

  @override
  String get dateToday => '今日';

  @override
  String get datePreviousMonth => '前の月';

  @override
  String get dateNextMonth => '次の月';

  @override
  String get commonUsername => 'ユーザー名';

  @override
  String get commonAgreedAmount => '合意額';

  @override
  String get commonPaymentVerified => '支払い確認済み';

  @override
  String commonMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'メンバー$count人');
    return '$_temp0';
  }

  @override
  String commonDueDate(String date) {
    return '期限 $date';
  }

  @override
  String get commonOpenPort => 'ポートを開く';

  @override
  String get commonRequestToJoin => '参加をリクエスト';

  @override
  String get commonRole => '役割';

  @override
  String get commonEGFrontendEngineer => '例：フロントエンドエンジニア';

  @override
  String get commonMessage => 'メッセージ';

  @override
  String get commonWhyYouAreA => '適任の理由：経験、稼働可能時期、リンクなど';

  @override
  String get commonNoPhoneEMail => '電話番号、メール、Telegram は記載できません。承認後はポートのチャットで話せます。';

  @override
  String commonPortPricePrice(String price) {
    return 'ポート価格：$price';
  }

  @override
  String get commonDeliveryTime => '納期';

  @override
  String get commonDaysEG14 => '日数（例：14）';

  @override
  String get commonSendRequest => 'リクエストを送信';

  @override
  String get commonAll => 'すべて';

  @override
  String get commonOpenToWork => '仕事を受付中';

  @override
  String get commonPort => 'ポート';

  @override
  String get commonPriority => '優先度';

  @override
  String get commonStatus => 'ステータス';

  @override
  String get commonToDo => '未着手';

  @override
  String get commonInProgress => '進行中';

  @override
  String get commonDone => '完了';

  @override
  String get commonAddToCandidates => '候補者に追加';

  @override
  String get commonAccept => '承諾';

  @override
  String get commonDecline => '辞退';

  @override
  String get commonCopy => 'コピー';

  @override
  String get commonManage => '管理';

  @override
  String get commonYesterday => '昨日';

  @override
  String get commonMembers => 'メンバー';

  @override
  String get commonOwner => 'オーナー';

  @override
  String get commonMember => 'メンバー';

  @override
  String get commonNoDescriptionYet => '説明はまだありません。';

  @override
  String get commonCompleted => '完了';

  @override
  String get commonAll2 => 'すべて';

  @override
  String get commonNotSet => '未設定';

  @override
  String get commonUpload => 'アップロード';

  @override
  String get commonOverview => '概要';

  @override
  String get commonAnalytics => '分析';

  @override
  String get commonType => '種類';

  @override
  String get commonImage => '画像';

  @override
  String get commonTitle => 'タイトル';

  @override
  String get commonDescription => '説明';

  @override
  String get commonDocument => 'ドキュメント';

  @override
  String commonPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count人');
    return '$_temp0';
  }

  @override
  String get commonTrafficSources => '流入元';

  @override
  String get commonNewPort => '新規ポート';

  @override
  String get commonInReview => 'レビュー中';

  @override
  String commonDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count日');
    return '$_temp0';
  }

  @override
  String get commonDueDate2 => '期限';

  @override
  String get commonNoDueDate => '期限なし';

  @override
  String get commonTeam => 'チーム';

  @override
  String get commonProgress => '進捗';

  @override
  String get commonYou => 'あなた';

  @override
  String get commonInviteMember => 'メンバーを招待';

  @override
  String get commonStart => '開始';

  @override
  String commonDeleteName(String name) {
    return '$name を削除しますか？';
  }

  @override
  String get commonCloseAndPayOut => 'クローズして支払う';

  @override
  String get commonSignIn => 'サインイン';

  @override
  String get commonNewTask => '新規タスク';

  @override
  String get commonBacklog => 'バックログ';

  @override
  String get lightTheme => 'ライトテーマ';

  @override
  String get darkTheme => 'ダークテーマ';

  @override
  String get fullScreen => '全画面';

  @override
  String get exitFullScreen => '全画面表示を終了';

  @override
  String get portfolioBadgeVerified => '書類で認証済み';

  @override
  String get portfolioBadgePremium => 'Premium メンバー';

  @override
  String get homePlanPremium => 'Premium';

  @override
  String homePremiumUntil(String date) {
    return '$date まで有効';
  }

  @override
  String confirmSolve(String problem) {
    return '確認のため解いてください：$problem';
  }

  @override
  String get confirmAnswer => '回答';

  @override
  String get trayOpen => 'Portfly を開く';

  @override
  String get trayQuit => '終了';

  @override
  String get desktopStillRunning => 'Portfly は実行中です';

  @override
  String get desktopStillRunningHint => '新しいメッセージはここに表示されます。完全に終了するには、時計の横のアイコンを使ってください。';

  @override
  String updateAvailable(String version) {
    return 'Portfly $version が利用できます';
  }

  @override
  String updateInstall(String version) {
    return '$version をインストール';
  }

  @override
  String updateDownloading(String percent) {
    return 'ダウンロード中 $percent%';
  }

  @override
  String get updateInstalling => 'インストール中…';

  @override
  String get updateDownloadingPlain => 'ダウンロード中…';

  @override
  String get updateFailed => 'アップデートをインストールできませんでした。もう一度試すか、portfly.me/download からダウンロードしてください。';

  @override
  String get chatSearchHint => 'ポートとメンバーを検索';

  @override
  String get chatNoConversations => '会話はまだありません。';

  @override
  String chatNoMatches(String query) {
    return '「$query」に一致する会話はありません。';
  }

  @override
  String get chatNoConversationsTitle => '会話はまだありません';

  @override
  String get chatNoConversationsHint => 'すべてのポートにチームチャットがあります。ポートを作成するか参加して、チームと話しましょう。';

  @override
  String get chatPickTitle => '会話を選択';

  @override
  String get chatPickHint => '左のポートを選ぶとチャットが開きます。';

  @override
  String get chatCompleted => '完了';

  @override
  String get chatNoMessagesYet => 'メッセージはまだありません';

  @override
  String get chatDeletedUser => '削除されたユーザー';

  @override
  String get chatPhoto => '写真';

  @override
  String chatPhotoFrom(String name) {
    return '$name からの写真';
  }

  @override
  String get chatPhotoFromYou => 'あなたからの写真';

  @override
  String get chatImageFailed => '画像を読み込めませんでした。';

  @override
  String get chatEdited => '編集済み';

  @override
  String get chatEditing => 'メッセージを編集中';

  @override
  String get chatReply => '返信';

  @override
  String chatReplyingTo(String name) {
    return '$name に返信';
  }

  @override
  String get chatCancelReply => '返信をキャンセル';

  @override
  String get chatWriteHint => 'メッセージを入力…';

  @override
  String get chatSend => '送信';

  @override
  String get chatAttachImage => '画像を添付';

  @override
  String get chatRemoveImage => '画像を削除';

  @override
  String get chatImages => '画像';

  @override
  String get chatLoadOlder => '以前のメッセージを読み込む';

  @override
  String get chatNoMessages => 'メッセージはありません。';

  @override
  String get chatSayHello => 'メッセージはまだありません。あいさつしましょう！';

  @override
  String get chatClosedNote => 'このポートはクローズされています。チャット履歴は閲覧のみです。';

  @override
  String get chatDeleteTitle => 'このメッセージを削除しますか？';

  @override
  String get chatDeleteMessage => 'ポートの全員からメッセージが削除されます。';

  @override
  String get chatMessageDeleted => 'メッセージは削除されました';

  @override
  String get chatTaskNoAccess => 'このタスクはあなたに割り当てられていません。開けるのはポートのオーナー、管理者、担当者のみです。';

  @override
  String chatMemberYou(String name) {
    return '$name（あなた）';
  }

  @override
  String chatPortDue(String date) {
    return '期限 $date';
  }

  @override
  String get chatOpenInPort => 'ポートで開く';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '未読メッセージ$count件');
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
  String get chatAttach => '添付';

  @override
  String get chatAttachFile => 'ファイルを添付';

  @override
  String get chatPaste => 'クリップボードから貼り付け';

  @override
  String get chatCopied => 'コピーしました';

  @override
  String get chatCopyFailed => 'コピーできませんでした';

  @override
  String get chatCopyText => 'テキストをコピー';

  @override
  String get chatCopyImage => '画像をコピー';

  @override
  String chatCopyFile(String name) {
    return '$name をコピー';
  }

  @override
  String get notifUnread => '未読';

  @override
  String get notifMarkAllRead => 'すべて既読にする';

  @override
  String get notifShowOlder => '以前の通知を表示';

  @override
  String get notifCaughtUp => 'すべて確認済みです';

  @override
  String get notifCaughtUpHint => '未読の通知はありません。';

  @override
  String get notifEmpty => '通知はまだありません';

  @override
  String get notifEmptyHint => '招待、リクエスト、オファー、タスクの更新がここに表示されます。';

  @override
  String get portsSearchHint => 'ポートを検索';

  @override
  String get portsRoleOwner => 'オーナー';

  @override
  String get portsRoleMember => '参加中';

  @override
  String get portsEmptyTitle => 'ポートがありません';

  @override
  String get portsEmptyHint => '別のフィルターを試すか、新しいポートを作成してください。';

  @override
  String get portStatusTrack => '順調';

  @override
  String get portStatusRisk => '要注意';

  @override
  String get portVisibilityPublic => '公開';

  @override
  String get portVisibilityLink => 'リンク';

  @override
  String get portVisibilityPrivate => '非公開';

  @override
  String get portVisibilityPublicHint => '「探す」に掲載され、誰でも参加をリクエストできます';

  @override
  String get portVisibilityLinkHint => '掲載なし。リンクを知っている人は閲覧とリクエストが可能です';

  @override
  String get portVisibilityPrivateHint => 'チームのみ';

  @override
  String get portRoleAdmin => '管理者';

  @override
  String portOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '未完了タスク$count件');
    return '$_temp0';
  }

  @override
  String get portNoOpenTasks => '未完了のタスクはありません';

  @override
  String get portCreateAction => 'ポートを作成';

  @override
  String get portName => '名前';

  @override
  String get portNameHint => '例：モバイルアプリのリデザイン';

  @override
  String portPriceLabel(String currency) {
    return '価格（$currency）';
  }

  @override
  String get portPriceHint => '例：1500';

  @override
  String get portOptional => '任意';

  @override
  String get portDescriptionHint => '目標、範囲、リンクなど…';

  @override
  String get portVisibility => '公開範囲';

  @override
  String get portChat => 'ポートチャット';

  @override
  String get portTabTimers => 'タイマー';

  @override
  String get portTabHiring => '募集';

  @override
  String get portTabDocuments => 'ドキュメント';

  @override
  String portOwnerLine(String name) {
    return 'オーナー：$name';
  }

  @override
  String get portClosedNote => 'このポートはクローズされています。履歴は閲覧のみです。';

  @override
  String get portAbout => 'このポートについて';

  @override
  String get portPrice => '価格';

  @override
  String get portNoFixedPrice => '固定価格なし';

  @override
  String get portHiringOpen => '募集中';

  @override
  String get portHiringPaused => '一時停止中';

  @override
  String get portHiringPausedButton => '募集は一時停止中です';

  @override
  String get portOpenRoles => '募集中の役割';

  @override
  String get portAnyRole => 'どの役割でも可。どのように貢献できるかをオーナーに伝えてください。';

  @override
  String get portMyStatusRequest => 'リクエスト送信済み、オーナーの確認待ち';

  @override
  String get portMyStatusCandidate => 'あなたは候補者です';

  @override
  String get portMyStatusRejected => 'リクエストは承認されませんでした';

  @override
  String get portMyStatusInvited => 'このポートに招待されています';

  @override
  String get portInvitationAccepted => 'ポートに参加しました';

  @override
  String get portViewOffer => 'オファーを見る';

  @override
  String get portRequestSent => 'リクエスト送信済み';

  @override
  String get portJoinTitle => '参加をリクエスト';

  @override
  String portJoinHint(String name) {
    return '$name のオーナーがリクエストを確認します。';
  }

  @override
  String portJoinPrice(String currency) {
    return '希望金額（$currency）';
  }

  @override
  String get portStatProgressHint => 'タスクの難易度で加重';

  @override
  String get portStatOpen => '未完了タスク';

  @override
  String portStatOpenHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'バックログ $count 件', zero: 'バックログ 0 件');
    return '$_temp0';
  }

  @override
  String get portStatReview => 'レビュー待ち';

  @override
  String get portStatNothingWaiting => '待機中なし';

  @override
  String get portPaid => '支払い済み';

  @override
  String portPaidOf(String paid, String total) {
    return '$total 中 $paid';
  }

  @override
  String get portUpdated => '更新';

  @override
  String get portView => '表示';

  @override
  String get portOpenTasksAction => 'タスクを開く';

  @override
  String get portOnlyOwnerManages => 'メンバーの追加・削除はオーナーのみ可能です';

  @override
  String get portInviteHint => '相手に通知が届き、承諾すると参加します。';

  @override
  String get portInviteSend => '招待を送信';

  @override
  String portInviteSent(String name) {
    return '$name さんに招待を送信しました';
  }

  @override
  String get portUsernameHint => '例：omar_haddad';

  @override
  String get portMemberTitle => '肩書き';

  @override
  String portAgreed(String amount) {
    return '合意額 $amount';
  }

  @override
  String get portLockedUntilClose => 'ポートのクローズまでロック';

  @override
  String portAdminOn(String name) {
    return '$name さんを管理者にしました';
  }

  @override
  String portAdminOff(String name) {
    return '$name さんは管理者ではなくなりました';
  }

  @override
  String get portRemove => '削除';

  @override
  String portRemoveTitle(String name) {
    return '$name さんを削除しますか？';
  }

  @override
  String get portRemoveMessage => 'このポートにアクセスできなくなります。';

  @override
  String portRemoved(String name) {
    return '$name さんを削除しました';
  }

  @override
  String get portPendingInvites => '保留中の招待';

  @override
  String portInvitedAgo(String time) {
    return '$timeに招待';
  }

  @override
  String get portWaiting => '待機中';

  @override
  String get portKeep => '残す';

  @override
  String get portInviteCancel => '招待を取り消す';

  @override
  String portInviteCancelTitle(String name) {
    return '$name さんの招待を取り消しますか？';
  }

  @override
  String get portInviteCancelMessage => '招待は無効になります。後でもう一度招待できます。';

  @override
  String get portInviteCancelled => '招待を取り消しました';

  @override
  String get portStageRequested => 'リクエスト';

  @override
  String get portStageCandidates => '候補者';

  @override
  String get portStageAccepted => '承認済み';

  @override
  String get portStageRejected => '不承認';

  @override
  String get portStageRequestedEmpty => '新しいリクエストはありません。';

  @override
  String get portStageCandidatesEmpty => '候補者はまだいません。「リクエスト」から追加してください。';

  @override
  String get portStageAcceptedEmpty => '承認された人はまだいません。';

  @override
  String get portStageRejectedEmpty => '不承認のリクエストはありません。';

  @override
  String get portHiringStateClosed => 'このポートはクローズされ、募集は終了しました';

  @override
  String get portHiringStateOpen => '募集中です。誰でも参加をリクエストできます';

  @override
  String get portHiringStatePaused => '募集は一時停止中です。新しいリクエストは受け付けません';

  @override
  String get portPause => '一時停止';

  @override
  String get portPauseTitle => '募集を一時停止しますか？';

  @override
  String get portPauseMessage => '新しいリクエストを送信できなくなります。現在のリクエストはそのまま残ります。';

  @override
  String get portPauseConfirm => '募集を一時停止';

  @override
  String get portHiringStartedToast => '募集を開始しました';

  @override
  String get portHiringPausedToast => '募集を一時停止しました';

  @override
  String get portApplicant => '応募者';

  @override
  String portRequestedOn(String date) {
    return '$date にリクエスト';
  }

  @override
  String portAsked(String amount) {
    return '希望額 $amount';
  }

  @override
  String portOfferBadge(String amount) {
    return 'オファー $amount・回答待ち';
  }

  @override
  String get portReject => '不承認';

  @override
  String portRejectTitle(String name) {
    return '$name さんを不承認にしますか？';
  }

  @override
  String get portRejectMessage => 'リクエストは「不承認」に移動します。';

  @override
  String portRejected(String name) {
    return '$name さんを不承認にしました';
  }

  @override
  String get portReconsiderConfirm => '再検討';

  @override
  String portReconsiderTitle(String name) {
    return '$name さんを再検討しますか？';
  }

  @override
  String get portReconsiderMessage => 'リクエストは「リクエスト」に戻ります。';

  @override
  String portMovedToRequested(String name) {
    return '$name さんを「リクエスト」に戻しました';
  }

  @override
  String portCandidateTitle(String name) {
    return '$name さんを候補者に追加しますか？';
  }

  @override
  String portCandidateMessage(String role) {
    return '応募した役割：$role';
  }

  @override
  String portCandidateMessageOffer(String role) {
    return '応募した役割：$role。この後オファーを送信できます。';
  }

  @override
  String portAddedCandidate(String name) {
    return '$name さんを候補者に追加しました';
  }

  @override
  String portAcceptTitle(String name) {
    return '$name さんを承認しますか？';
  }

  @override
  String portAcceptMessage(String name, String port, String role) {
    return '$name さんが $role として $port に参加します。';
  }

  @override
  String portJoinedPort(String name, String port) {
    return '$name さんが $port に参加しました';
  }

  @override
  String get portJoinedBadge => 'ポートに参加済み';

  @override
  String get portOffer => 'オファー';

  @override
  String portOfferTitleOwner(String name) {
    return '$name さんへのオファー';
  }

  @override
  String portOfferTitleCandidate(String name) {
    return '$name さんからのオファー';
  }

  @override
  String portOfferForRole(String applicant, String port) {
    return '$applicant · $port';
  }

  @override
  String portOfferFrom(String name) {
    return '送信者：$name';
  }

  @override
  String get portOfferMake => 'オファーを作成';

  @override
  String get portOfferChange => 'オファーを変更';

  @override
  String get portOfferSend => 'オファーを送信';

  @override
  String get portOfferSent => 'オファーを送信しました';

  @override
  String get portOfferAsked => '希望額';

  @override
  String get portOfferYourBid => 'あなたの希望額';

  @override
  String get portOfferAgreed => '合意額';

  @override
  String get portOfferPendingTitle => '保留中のオファー';

  @override
  String get portOfferWaiting => '回答待ち';

  @override
  String portOfferWaitingFor(String name) {
    return '$name さんの回答を待っています。';
  }

  @override
  String get portOfferClosedHint => 'このポートはクローズされているため、オファーは辞退のみ可能です。';

  @override
  String portOfferAcceptHint(String port) {
    return '承諾すると $port に参加します。金額はポートのクローズ時に支払われます。';
  }

  @override
  String get portOfferAccept => 'オファーを承諾';

  @override
  String portOfferJoined(String port) {
    return '$port に参加しました';
  }

  @override
  String get portOfferDeclinedToast => 'オファーを辞退しました';

  @override
  String get portOfferWithdraw => '取り下げ';

  @override
  String get portOfferWithdrawnToast => 'オファーを取り下げました';

  @override
  String get portOfferNone => 'オファーはまだありません。オーナーが候補者を確認中です。';

  @override
  String get portOfferPayFirst => '先にポート価格をお支払いください。支払いの確認後にオファーを送信できます。';

  @override
  String portOfferAmount(String currency) {
    return '金額（$currency）';
  }

  @override
  String portOfferAvailable(String amount) {
    return 'ポート価格の残りは最大 $amount です。';
  }

  @override
  String get portOfferNote => 'メモ';

  @override
  String get portOfferNoteHint => '範囲、スケジュール、マイルストーンなど…';

  @override
  String get portOfferHistory => '履歴';

  @override
  String get portOfferAccepted => '承諾済み';

  @override
  String get portOfferDeclined => '辞退済み';

  @override
  String get portOfferWithdrawn => '取り下げ済み';

  @override
  String get portOfferPending => '保留中';

  @override
  String portOfferAnswered(String created, String responded) {
    return '$created、回答 $responded';
  }

  @override
  String get portDocSearch => '名前またはキーで検索';

  @override
  String portUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count件をアップロード中…');
    return '$_temp0';
  }

  @override
  String portUploaded(String file, String key) {
    return '$file を $key としてアップロードしました';
  }

  @override
  String portDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'ファイル$count件');
    return '$_temp0';
  }

  @override
  String get portDocEmptyTitle => 'ドキュメントはまだありません';

  @override
  String get portDocEmptyHint => '仕様書、スプレッドシート、PDF、画像を一度アップロードすれば、キーを使ってチャットで話し合えます。';

  @override
  String get portDocEmptyClosed => 'このポートはクローズされており、ドキュメントはありません。';

  @override
  String portDocNoMatch(String query) {
    return '「$query」に一致するドキュメントはありません。';
  }

  @override
  String get portDocKindSheet => 'スプレッドシート';

  @override
  String get portDocKindPdf => 'PDF';

  @override
  String portCopyKey(String key) {
    return '$key をコピー';
  }

  @override
  String portKeyCopied(String key) {
    return '$key をコピーしました。チャットに貼り付けてください';
  }

  @override
  String portDownload(String name) {
    return '$name をダウンロード';
  }

  @override
  String get portDocOpenFailed => 'このファイルを開けませんでした。';

  @override
  String get portDocDeleteMessage => 'このドキュメントに言及したチャットメッセージには「削除済み」と表示されます。';

  @override
  String portDocDeleted(String name) {
    return '$name を削除しました';
  }

  @override
  String get portSettingsGeneral => '一般';

  @override
  String get portSettingsJobPost => '求人投稿';

  @override
  String get portSettingsSaved => '設定を保存しました';

  @override
  String get portPriceVerifiedHint => '固定価格です。支払いが完了すると、投稿に「支払い確認済み」が表示されます。';

  @override
  String get portRolesHint => 'カンマ区切り。参加リクエスト時に1つ選択されます。';

  @override
  String get portRolesPlaceholder => 'フロントエンドエンジニア、デザイナー';

  @override
  String get portPayment => '支払い';

  @override
  String portPay(String amount) {
    return '$amount を支払う';
  }

  @override
  String get portPayStarting => '開始中…';

  @override
  String portPayHintVerified(String amount) {
    return '$amount 支払い済み。投稿に「支払い確認済み」が表示されます。';
  }

  @override
  String get portPayHintNothing => 'このポートでは支払いが行われていません。';

  @override
  String get portPayHintNoPrice => '先に価格を設定し、支払うと「支払い確認済み」が表示されます。';

  @override
  String get portPayHintSave => '支払う前に新しい価格を保存してください。';

  @override
  String portPayHintPay(String amount) {
    return '$amount を支払うと、投稿に「支払い確認済み」が表示されます。';
  }

  @override
  String portPaymentWaiting(String amount, String time) {
    return '$timeに $amount の支払いを開始しました。決済システムからの確認を待っています。';
  }

  @override
  String portPaymentPaidOn(String created, String paid) {
    return '$created、支払い $paid';
  }

  @override
  String get portPaymentPending => '保留中';

  @override
  String get portPaymentPaid => '支払い済み';

  @override
  String get portPaymentCancelled => 'キャンセル済み';

  @override
  String get portPaymentRefunded => '返金済み';

  @override
  String get portCloseHint => 'ポートを「完了」にし、各メンバーに合意額を支払い、価格の未使用分をあなたに返金します。この操作は元に戻せません。';

  @override
  String get portCloseReview => '確認してクローズ';

  @override
  String get portClosedPaid => 'チームに支払いました。金額は各自の収益残高に入ります。';

  @override
  String get portTransferRefund => '未使用の価格';

  @override
  String portFeeLine(String amount, String fee) {
    return '$amount、手数料 $fee';
  }

  @override
  String portFee(String amount) {
    return '手数料 $amount';
  }

  @override
  String portCloseModalTitle(String name) {
    return '$name をクローズしますか？';
  }

  @override
  String get portCloseModalHint => '以下の全員にポート価格から支払われます。この操作は元に戻せません。';

  @override
  String get portCloseRefund => '価格の未使用分';

  @override
  String get portCloseNothing => 'このポートでは支払いが行われていないため、「完了」にするだけです。';

  @override
  String portClosePaid(String amount) {
    return '$amount 支払い済み';
  }

  @override
  String portClosePaidFee(String paid, String percent, String total) {
    return '$paid 支払い済み、Portfly 手数料 $percent% = $total';
  }

  @override
  String get portClosedToast => 'ポートをクローズし、チームに支払いました';

  @override
  String get portDangerZone => '危険な操作';

  @override
  String get portDeleteHint => 'すべてのタスク、ドキュメント、チャット、メンバー、募集データを削除します。支払い済みの金額があるポートは、先にクローズする必要があります。';

  @override
  String get portDeleteMessage => 'すべてのタスク、ドキュメント、チャット、メンバー、募集データが削除されます。この操作は元に戻せません。';

  @override
  String get portDeleteConfirm => 'ポートを削除';

  @override
  String get portUnsaved => '保存されていない変更があります';

  @override
  String get portDiscard => '破棄';

  @override
  String get portAnalyticsCompleted => '完了';

  @override
  String portAnalyticsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '合計$count件のタスク');
    return '$_temp0';
  }

  @override
  String get portAnalyticsBugs => '未解決のバグ';

  @override
  String get portAnalyticsNoBugs => '未解決のバグはありません';

  @override
  String get portAnalyticsFixBugs => '次のリリース前に修正してください';

  @override
  String get portNoPriceSet => '価格未設定';

  @override
  String get portAnalyticsByStatus => 'ステータス別タスク';

  @override
  String get portAnalyticsByStatusHint => 'ボードとバックログの合計';

  @override
  String get portAnalyticsWorkload => '作業量';

  @override
  String get portAnalyticsWorkloadHint => 'メンバーごとの未完了タスク（難易度で加重）';

  @override
  String portAnalyticsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '未完了 $count');
    return '$_temp0';
  }

  @override
  String get portAnalyticsByType => '種類別タスク';

  @override
  String get portAnalyticsByTypeHint => 'ストーリー、タスク、バグ';

  @override
  String get portAnalyticsFunnel => '募集ファネル';

  @override
  String get portAnalyticsFunnelHint => '段階別の応募者';

  @override
  String get portStatusReviewTask => 'レビュー';

  @override
  String get portTypeStories => 'ストーリー';

  @override
  String get portTypeBugs => 'バグ';

  @override
  String get portCreateDiscardTitle => 'このポートを破棄しますか？';

  @override
  String get portCreateDiscardHint => '入力した内容は保存されません。';

  @override
  String get portCreateDiscard => '破棄';

  @override
  String get portStepBasicsTitle => 'どんなポートですか？';

  @override
  String get portStepBasicsHint => 'わかりやすい名前を付け、目的を説明してください。';

  @override
  String get portStepTermsTitle => '価格と期限';

  @override
  String get portStepTermsHint => 'どちらも後から変更できます。';

  @override
  String get portStepTeamTitle => '誰が閲覧できますか？';

  @override
  String get portStepTeamHint => '公開範囲と必要な役割を選択してください。';

  @override
  String portStepOf(String step, String total) {
    return 'ステップ $step/$total';
  }

  @override
  String get portNext => '次へ';

  @override
  String get portPreview => 'プレビュー';

  @override
  String portInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 日後');
    return '$_temp0';
  }

  @override
  String get portRolesLabel => '必要な役割';

  @override
  String get portRoleAdd => '役割を追加';

  @override
  String get portRoleRemove => '役割を削除';

  @override
  String portInvitedTo(String port) {
    return '$port に招待されました';
  }

  @override
  String get portsAssignedToMe => '自分に割り当て';

  @override
  String get portsDueSoon => 'まもなく期限';

  @override
  String get portsNoMyTasks => 'あなたに割り当てられた未完了のタスクはありません。';

  @override
  String get portsSelectHint => 'ポートを選択すると、概要が表示され、開くことができます。';

  @override
  String get portYourRole => 'あなたの役割';

  @override
  String get portProfessions => '職種';

  @override
  String get portSkills => 'スキル';

  @override
  String get portProfessionsSearch => '職種を検索…';

  @override
  String get portSkillsSearch => 'スキルを検索…';

  @override
  String get portTagsAddMore => 'さらに追加…';

  @override
  String portProfessionsLimit(String max) {
    return '職種は最大 $max 件';
  }

  @override
  String portSkillsLimit(String max) {
    return 'スキルは最大 $max 件';
  }

  @override
  String portProfessionsEmpty(String query) {
    return '「$query」に一致する職種はありません';
  }

  @override
  String portSkillsEmpty(String query) {
    return '「$query」に一致するスキルはありません';
  }

  @override
  String portTagRemove(String name) {
    return '$name を削除';
  }

  @override
  String get settingsAppearance => '外観';

  @override
  String get theme => 'テーマ';

  @override
  String get themeSystem => 'システム';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get settingsProfileHint => '写真、名前、自己紹介、仕事の希望。';

  @override
  String get settingsSecurity => 'セキュリティ';

  @override
  String get settingsSecurityHint => 'パスワード、2段階認証、電話番号、デバイス。';

  @override
  String get settingsBilling => 'プランと上限';

  @override
  String get settingsBillingHint => 'ご利用のプラン、使用状況、Premium の特典。';

  @override
  String get settingsPlanFree => '無料';

  @override
  String get settingsPlanTitle => 'ご利用のプラン';

  @override
  String get settingsCurrentPlan => '現在のプラン';

  @override
  String get settingsPlanFreeHint => 'Premium では、1日のリクエスト数とポート数の上限が増え、チームを大きくでき、検索の上位に表示されます。';

  @override
  String get settingsPaymentSoon => 'オンライン決済は近日対応予定です。';

  @override
  String get settingsCompare => '無料と Premium の比較';

  @override
  String get settingsCompareHint => '1日の上限は直近24時間で集計されます。Premium が終了しても何も削除されませんが、無料プランの上限を超えて追加することはできません。';

  @override
  String get settingsUnlimited => '無制限';

  @override
  String get settingsLimitActivePorts => 'アクティブなポート';

  @override
  String get settingsStorageByPort => 'ポート別のストレージ';

  @override
  String get settingsStorageHint => '各ポートが使っている容量をポートごとに確認できます。';

  @override
  String settingsStorageOf(String size) {
    return '/ $size';
  }

  @override
  String get settingsStorageChatImagesTitle => 'チャット画像';

  @override
  String settingsStorageUpsell(String size) {
    return 'Premium なら $size 使えます。';
  }

  @override
  String get settingsStorageEmpty => 'まだファイルはありません';

  @override
  String get settingsStorageEmptyHint => 'ポート内のドキュメントとチャット画像が、誰がアップロードしたかに関係なくここに表示されます。';

  @override
  String get settingsSeePremium => 'Premium を見る';

  @override
  String get settingsStorageByPortHint => 'すべてのポートのファイルは、誰がアップロードしたかに関係なく、あなたのストレージに含まれます。完了したポートも含まれます。不要になったファイルは削除してください。';

  @override
  String settingsStorageChatImages(String size) {
    return 'チャット画像 $size';
  }

  @override
  String get settingsLimitDailyPorts => '1日の新規ポート数';

  @override
  String get settingsLimitMembers => 'ポートあたりのメンバー数';

  @override
  String get settingsLimitStorage => 'ストレージ';

  @override
  String get settingsLimitInvites => '1日の招待数';

  @override
  String get settingsLimitRequests => '1日のリクエスト数';

  @override
  String get settingsLimitOpenRequests => '同時に保留できるリクエスト数';

  @override
  String get settingsLimitProjects => 'ショーケース項目数';

  @override
  String get settingsLimitPhotos => '項目あたりの写真数';

  @override
  String get settingsLimitFeatured => 'おすすめ項目数';

  @override
  String get settingsLimitSkills => 'スキル数';

  @override
  String get settingsLimitAnalyticsDays => 'プロフィール分析の履歴';

  @override
  String get settingsPerkTop => '応募者リストの上位表示';

  @override
  String get settingsPerkSearch => '専門家検索で上位表示';

  @override
  String get settingsUsagePorts => '新規ポート（24時間）';

  @override
  String get settingsUsageRequests => 'リクエスト（24時間）';

  @override
  String get settingsUsageOpenRequests => '保留中のリクエスト';

  @override
  String get settingsUsageInvites => '招待（24時間）';

  @override
  String get settingsUploadPhoto => '写真をアップロード';

  @override
  String get settingsRemovePhoto => '削除';

  @override
  String get settingsRemovePhotoTitle => 'プロフィール写真を削除しますか？';

  @override
  String get settingsRemovePhotoMessage => '代わりにイニシャルが表示されます。';

  @override
  String get settingsPhotoHint => '正方形にトリミング、400×400 px 以上。JPEG、PNG、WebP 形式。';

  @override
  String get settingsPhotoUpdated => '写真を更新しました';

  @override
  String get settingsPhotoRemoved => '写真を削除しました';

  @override
  String get settingsVerifiedName => '書類で認証済みです。名前を変更するにはサポートにお問い合わせください。';

  @override
  String get settingsBio => '自己紹介';

  @override
  String get settingsBioHint => 'スキル、経験、学歴はポートフォリオに表示されます。';

  @override
  String get settingsBirthday => '誕生日';

  @override
  String get settingsTimezone => 'タイムゾーン';

  @override
  String get settingsNothingFound => '見つかりません';

  @override
  String get settingsOpenToWorkHint => '公開プロフィールに表示され、クライアントやポートのオーナーが新しい仕事を受けられることを確認できます。';

  @override
  String get settingsPasswordHintNever => '他で使っていない強力なパスワードを設定してください。';

  @override
  String settingsPasswordChangedAgo(String ago) {
    return '最終変更：$ago';
  }

  @override
  String get settingsCurrentPassword => '現在のパスワード';

  @override
  String get settingsOtherDevicesSignedOut => '他のデバイスはサインアウトされます。';

  @override
  String get settingsPasswordChanged => 'パスワードを変更しました。他のデバイスはサインアウトされました。';

  @override
  String get settingsEnabled => '有効';

  @override
  String get settingsConnected => '連携済み';

  @override
  String get settingsSetUp => '設定';

  @override
  String get settingsDisable => '無効にする';

  @override
  String get settingsChange => '変更';

  @override
  String get settingsConnect => '連携';

  @override
  String get settingsDisconnect => '連携解除';

  @override
  String get settingsConfirm => '確認';

  @override
  String get settingsTotpOnHint => 'オン — サインイン時にアプリのコードが必要です。';

  @override
  String get settingsTotpOffHint => 'Google Authenticator、1Password、Aegis などのコード…';

  @override
  String get settingsTotpSetupTitle => '認証アプリを設定';

  @override
  String get settingsTotpDisableTitle => '認証アプリを無効にしますか？';

  @override
  String get settingsTotpScan => '認証アプリで QR コードをスキャンし、表示される6桁のコードを入力してください。';

  @override
  String get settingsOpenAuthenticator => '認証アプリを開く';

  @override
  String get settingsManualKey => 'スキャンできない場合は、このキーを手動で入力';

  @override
  String get settingsKeyCopied => 'キーをコピーしました';

  @override
  String get settingsAppCode => 'アプリのコード';

  @override
  String get settingsConfirmPassword => 'パスワードを確認';

  @override
  String get settingsTurnOn => 'オンにする';

  @override
  String get settingsTotpOff => '認証アプリはオフです。';

  @override
  String get settingsRecoveryTitle => 'リカバリーコードを保存';

  @override
  String get settingsRecoveryHint => '各コードは 1 回のみ使用できます。安全な場所に保管してください。パスワードを忘れた場合、1 つのコードでリセットでき、認証アプリはオフになります。';

  @override
  String get settingsCodesCopied => 'コードをコピーしました';

  @override
  String get settingsSavedThem => '保存しました';

  @override
  String get settingsPhoneTelegram => '電話番号と Telegram';

  @override
  String settingsPhoneOnHint(String phone) {
    return '$phone — サインインに使用できます。コードとパスワード再設定は Telegram に届きます。';
  }

  @override
  String get settingsPhoneOffHint => 'Telegram ボットで電話番号を連携すると、サインインとパスワード再設定に使えます。';

  @override
  String get settingsLinkPhoneTitle => '電話番号を連携';

  @override
  String get settingsPhoneNumber => '電話番号';

  @override
  String settingsPhoneCodeWaiting(String phone) {
    return '$phone が Telegram ボットで確認済みの場合、コードはその Telegram に届いています。';
  }

  @override
  String get settingsBotStep => 'コードが届かない場合は、ボットで番号を確認してください。ボットを開いて「番号を送信」をタップし、コードを再送信します。';

  @override
  String get settingsOpenBot => 'Telegram ボットを開く';

  @override
  String get settingsChangeNumber => '番号を変更';

  @override
  String settingsResendIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(seconds, locale: localeName, other: '$seconds秒後に再送信');
    return '$_temp0';
  }

  @override
  String get settingsPhoneLinked => '電話番号と Telegram を連携しました。';

  @override
  String get settingsPhoneUnlinked => '電話番号と Telegram の連携を解除しました。';

  @override
  String get settingsUnlinkPhoneTitle => '電話番号と Telegram の連携を解除しますか？';

  @override
  String get settingsUnlinkPhoneHint => 'この番号でサインインできなくなり、サインインコードやパスワード再設定も Telegram に届かなくなります。';

  @override
  String get settingsProofConfirmWith => '本人確認の方法';

  @override
  String get settingsProofTelegramOption => '現在の Telegram';

  @override
  String get settingsProofTelegramLabel => '現在の Telegram のコード';

  @override
  String get settingsProofTelegramHint => 'このアカウントに連携した Telegram に送信しました。';

  @override
  String get settingsProofTotpHint => '認証アプリを開き、6桁のコードを入力してください。';

  @override
  String get settingsProofSessionOption => 'Telegram を紛失しました';

  @override
  String get settingsProofSessionHint => 'コードは不要です。しばらくサインインしているデバイスでのみ利用できます。';

  @override
  String get settingsSessions => 'アクティブなセッション';

  @override
  String settingsSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count台のデバイスでサインイン中');
    return '$_temp0';
  }

  @override
  String settingsSessionTooNew(String date) {
    return '安全のため、このデバイスから他のデバイスをサインアウトできるのは $date 以降です。このデバイス自体はいつでもサインアウトできます。';
  }

  @override
  String get settingsThisDevice => 'このデバイス';

  @override
  String get settingsThisDeviceName => 'このデバイス';

  @override
  String get settingsUnknownDevice => '不明なデバイス';

  @override
  String get settingsUnknownLocation => '不明な場所';

  @override
  String get settingsActiveNow => '現在アクティブ';

  @override
  String get settingsSignOut => 'サインアウト';

  @override
  String settingsSignOutDeviceTitle(String device) {
    return '$device をサインアウトしますか？';
  }

  @override
  String get settingsSignOutDeviceMessage => 'そのデバイスでは再度サインインが必要になります。';

  @override
  String get settingsDeviceSignedOut => 'デバイスをサインアウトしました。';

  @override
  String get settingsSignOutOthers => '他をサインアウト';

  @override
  String get settingsSignOutOthersTitle => '他のデバイスをサインアウトしますか？';

  @override
  String settingsSignOutOthersMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '他の$count台のデバイスで再度サインインが必要になります。このデバイスはサインインしたままです。');
    return '$_temp0';
  }

  @override
  String get settingsOthersSignedOut => '他のデバイスをサインアウトしました。';

  @override
  String get settingsSignOutEverywhere => 'すべてサインアウト';

  @override
  String get settingsSignOutEverywhereTitle => 'すべてサインアウトしますか？';

  @override
  String get settingsSignOutEverywhereMessage => 'このデバイスを含むすべてのデバイスがサインアウトされます。再度サインインが必要です。';

  @override
  String get settingsActivity => '最近のサインイン履歴';

  @override
  String get settingsNoActivity => '履歴はまだありません';

  @override
  String get settingsEventReset => 'パスワード再設定';

  @override
  String get settingsResultSuccess => '成功';

  @override
  String get settingsResultFailed => '失敗';

  @override
  String get settingsResultIncomplete => '未完了';

  @override
  String get settingsUsernameChange => 'ユーザー名を変更';

  @override
  String get settingsUsernameNew => '新しいユーザー名';

  @override
  String get settingsUsernameRule => '月に 1 回変更できます。';

  @override
  String get settingsUsernameWarning => '月に 1 回変更できます。古いユーザー名のリンクは使えなくなります。';

  @override
  String settingsUsernameNext(String date) {
    return '$date に再度変更できます。';
  }

  @override
  String get settingsUsernameVerified => '認証済みアカウントはユーザー名を変更できません。';

  @override
  String get settingsUsernameChanged => 'ユーザー名を変更しました。';

  @override
  String settingsUsernameConfirmTitle(String username) {
    return 'ユーザー名を @$username に変更しますか？';
  }

  @override
  String get settingsUsernameConfirmHint => '30 日間は再度変更できません。';

  @override
  String get settingsDesktop => 'このパソコン';

  @override
  String get settingsDesktopAlerts => '通知を画面に表示する';

  @override
  String get settingsDesktopAlertsHint => '新しいメッセージ、タスク、リクエスト。開いているチャットは通知しません。';

  @override
  String get settingsDesktopTray => '閉じても実行を続ける';

  @override
  String get settingsDesktopTrayHint => 'ウィンドウは閉じ、時計の横のアイコンは残ります。';

  @override
  String get settingsDesktopAutostart => 'パソコンの起動時に開く';

  @override
  String settingsDesktopVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get settingsDesktopTimer => 'タイマーを他のウィンドウの上に表示';

  @override
  String get settingsDesktopTimerHint => 'タイマーの作動中は小さな時計が画面に残ります。好きな場所に動かし、そこからタスクを切り替えられます。';

  @override
  String get taskScreenTitle => 'マイタスク';

  @override
  String get taskScopeMine => '自分';

  @override
  String get taskEditTitle => 'タスクを編集';

  @override
  String get taskCreate => 'タスクを作成';

  @override
  String get taskDone => '完了';

  @override
  String taskProgressHint(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(total, locale: localeName, other: '$total件のタスク');
    return '$_temp0のうち $done 件完了';
  }

  @override
  String taskPriorityOf(String name) {
    return '優先度：$name';
  }

  @override
  String taskLevelOf(String name) {
    return '難易度：$name';
  }

  @override
  String get taskTabActive => 'アクティブ';

  @override
  String get taskTabDoing => '進行中';

  @override
  String get taskTabDone => '完了済み';

  @override
  String get taskAllPorts => 'すべてのポート';

  @override
  String taskFilterOverdue(String count) {
    return '期限超過 · $count';
  }

  @override
  String get taskFilterHigh => '優先度：高';

  @override
  String get taskClearFilters => 'フィルターをクリア';

  @override
  String get taskQuickAddHint => 'タスクを追加… Enter キーで確定';

  @override
  String taskAdded(String key) {
    return '$key を追加しました';
  }

  @override
  String taskDragToReorder(String key) {
    return '$key を移動：ドラッグ';
  }

  @override
  String get taskEmptyTitle => '何もありません';

  @override
  String get taskEmptyFiltered => '条件に一致するタスクはありません。';

  @override
  String get taskEmptyCalm => 'この表示にタスクはありません。ゆっくりお過ごしください。';

  @override
  String get taskEmptyTeam => 'あなたがオーナーまたは管理者のポートのタスクがここに表示されます。';

  @override
  String get taskEmptyMine => 'ポートであなたに割り当てられたタスクがここに表示されます。';

  @override
  String get taskUpdated => '更新';

  @override
  String get taskUnassigned => '未割り当て';

  @override
  String get taskFieldLevel => '難易度';

  @override
  String get taskFieldAssignees => '担当者';

  @override
  String get taskFieldPlace => '追加先';

  @override
  String get taskTitleHint => '例：失敗した支払いに再試行ボタンを追加';

  @override
  String get taskDescriptionHint => '詳細、リンク、受け入れ基準…';

  @override
  String get taskPlaceBoardHint => 'すぐにボードに追加';

  @override
  String get taskPlaceBacklogHint => '後で計画する';

  @override
  String get taskNoPorts => 'ポートがありません';

  @override
  String get taskNoPortsHint => 'タスクは、あなたがオーナーまたは管理者のポートに作成されます。まずポートを作成してください。';

  @override
  String taskDeleteTitle(String key) {
    return '$key を削除しますか？';
  }

  @override
  String get taskDeleteMessage => 'タスクはチーム全員のポートから削除されます。この操作は元に戻せません。';

  @override
  String get taskDeleted => 'タスクを削除しました';

  @override
  String get taskPortClosedNote => 'このポートはクローズされているため、タスクは閲覧のみです。';

  @override
  String get taskReadOnlyNote => 'このタスクを変更できるのはポートのオーナー、管理者、担当者のみです。';

  @override
  String get taskResume => '再開';

  @override
  String get taskPause => '一時停止';

  @override
  String get taskReopen => '再オープン';

  @override
  String get taskYourTimer => 'あなたのタイマー';

  @override
  String get taskTimeSpent => '作業時間';

  @override
  String taskTotalSpent(String time) {
    return '合計 $time';
  }

  @override
  String get taskNoTimeTracked => '記録された時間はまだありません。';

  @override
  String get taskTimerDoneHint => 'このタスクは完了しています。時間を記録するには再オープンしてください。';

  @override
  String get taskTimerReviewHint => 'このタスクはレビュー中です。「進行中」に戻ると、再び時間を記録できます。';

  @override
  String taskSpentMinutes(String minutes) {
    return '$minutes分';
  }

  @override
  String taskSpentHours(String hours) {
    return '$hours時間';
  }

  @override
  String taskBoardSummary(String done, String open) {
    return '未完了 $open · 完了 $done';
  }

  @override
  String taskBacklogSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'タスクに未追加の未完了タスク$count件');
    return '$_temp0';
  }

  @override
  String get taskBacklogPlanHint => 'タスクに移す内容はポートのオーナーと管理者が計画します';

  @override
  String get taskBacklogEmpty => 'バックログは空です。すべてのタスクがタスクにあります。';

  @override
  String get taskMoveTo => '移動先…';

  @override
  String get taskMoveToBoard => 'タスクに移動';

  @override
  String taskMovedToBoard(String key) {
    return '$key をタスクに移動しました';
  }

  @override
  String get taskEmptyTodo => '未着手のものはありません。バックログからタスクを移すか、新しく追加してください。';

  @override
  String get taskEmptyProgress => '進行中のものはありません。';

  @override
  String get taskEmptyReview => 'レビュー待ちのものはありません。';

  @override
  String get taskEmptyDone => '完了したものはまだありません。';

  @override
  String get taskPeriodWeek => '今週';

  @override
  String get taskPeriodMonth => '今月';

  @override
  String get taskPeriodAll => '全期間';

  @override
  String get taskPeriodTodayHint => '0時から';

  @override
  String get taskPeriodWeekHint => '月曜日から';

  @override
  String get taskPeriodMonthHint => '1日から';

  @override
  String get taskPeriodAllHint => 'ポート開始から';

  @override
  String get taskTimersMember => 'メンバー';

  @override
  String get taskTimersEveryone => '全員';

  @override
  String get taskTimersOnlyYours => 'ここにはご自身の時間のみ表示されます';

  @override
  String get taskTimersTracked => '記録時間';

  @override
  String get taskTimersRunning => '実行中';

  @override
  String taskTimersRunningHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '実行中のタイマー');
    return '$_temp0';
  }

  @override
  String get taskTimersNobody => '記録中の人はいません';

  @override
  String taskTimersTasksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '時間記録のあるタスク');
    return '$_temp0';
  }

  @override
  String get taskTimersPeople => '人数';

  @override
  String get taskTimersPeopleHint => '時間を記録';

  @override
  String get taskTimersEntries => '記録数';

  @override
  String get taskTimersEntriesHint => '作業セッション';

  @override
  String get taskTimersLive => 'ライブ表示、1秒ごとに更新';

  @override
  String get taskTimersNoneRunning => '実行中のタイマーはありません。タスクを開いて「開始」を押すと時間を記録できます。';

  @override
  String get taskTimersByMember => 'メンバー別';

  @override
  String get taskTimersByTask => 'タスク別';

  @override
  String get taskTimersNothing => 'この期間に記録された時間はありません。';

  @override
  String get taskTimersLog => '時間ログ';

  @override
  String get taskTimersLogHint => '開始と一時停止をすべて新しい順に表示';

  @override
  String get taskTimersLogEmpty => '記録された時間はまだありません';

  @override
  String get taskTimersLogEmptyHint => 'ボードのタスクを開いて「開始」を押してください。すべての作業セッションがここに表示されます。';

  @override
  String get taskTimersNow => '現在';

  @override
  String get commonHigh => '高';

  @override
  String get commonMedium => '中';

  @override
  String get commonLow => '低';

  @override
  String get taskLevelEasy => '易しい';

  @override
  String get taskLevelNormal => '標準';

  @override
  String get taskLevelHard => '難しい';

  @override
  String get taskTypeStory => 'ストーリー';

  @override
  String get commonTask => 'タスク';

  @override
  String get taskTypeBug => 'バグ';

  @override
  String get taskFilters => 'フィルター';

  @override
  String get taskViewTable => 'テーブル';

  @override
  String get taskViewBoard => 'ボード';

  @override
  String get taskTimerRunning => 'タイマー作動中';

  @override
  String get taskTimerLong => 'タイマーがまだ動いています — 作業をやめたら一時停止してください';

  @override
  String get taskTeamWorking => 'チームが作業中';

  @override
  String get taskSortByPriority => '優先度で並べ替え';

  @override
  String get taskSortConfirmTitle => '優先度で並べ替えますか？';

  @override
  String get taskSortConfirmText => 'このリストのタスクは 高 → 中 → 低 の順に並びます。手動で決めた順序は置き換えられます。あとで再びドラッグできます。';

  @override
  String get taskSort => '並べ替え';

  @override
  String get taskSorted => '優先度で並べ替えました';

  @override
  String taskSpentYears(String years) {
    return '$years年';
  }

  @override
  String taskSpentMonths(String months) {
    return '$monthsか月';
  }

  @override
  String taskSpentDays(String days) {
    return '$days日';
  }

  @override
  String taskSpentSeconds(String seconds) {
    return '$seconds秒';
  }

  @override
  String get taskByStatus => 'ステータス別';

  @override
  String get taskByPriority => '優先度別';

  @override
  String get taskByPort => 'ポート別';

  @override
  String get taskSelectHint => 'タスクを選択すると詳細が表示されます。';

  @override
  String get taskByPerson => 'メンバー別';

  @override
  String taskPersonStat(String open, String percent) {
    return '未完了 $open · $percent% 完了';
  }

  @override
  String get taskBoardNoPorts => 'ボードには、あなたがオーナーまたは管理者である進行中のポートが表示されます。';

  @override
  String get taskAddImages => '画像を追加';

  @override
  String taskImageNumber(String number) {
    return '画像 $number';
  }

  @override
  String taskImagesHint(String count) {
    return '最大 $count 枚。';
  }

  @override
  String taskImagesLimit(String count) {
    return 'タスクに追加できる画像は最大 $count 枚です。';
  }

  @override
  String taskCreatedImagesFailed(String key, String reason) {
    return '$key を作成しましたが、一部の画像はアップロードされませんでした：$reason';
  }

  @override
  String taskSavedImagesFailed(String reason) {
    return '保存しましたが、一部の画像は更新されませんでした：$reason';
  }

  @override
  String get taskImagesOnly => '添付できるのは画像のみです。その他のファイルは「ドキュメント」にアップロードしてください。';

  @override
  String get timerPanelPaused => '一時停止中';

  @override
  String get timerPanelMyTasks => '自分のタスク';

  @override
  String get timerPanelNoTasks => 'ほかに未完了のタスクはありません';

  @override
  String get timerPanelOpen => 'タスクを開く';
}
