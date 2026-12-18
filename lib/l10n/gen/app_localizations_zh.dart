// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get signIn => '登录';

  @override
  String get signUp => '创建账户';

  @override
  String get logOut => '退出登录';

  @override
  String get logOutConfirm => '要在此设备上退出 Portfly 吗？';

  @override
  String get loginWelcome => '欢迎回来';

  @override
  String get loginHint => '使用用户名或手机号登录';

  @override
  String get loginField => '用户名或手机号';

  @override
  String get password => '密码';

  @override
  String get passwordRepeat => '重复密码';

  @override
  String get passwordsDiffer => '两次输入的密码不一致';

  @override
  String get forgotPassword => '忘记密码？';

  @override
  String get noAccount => '初次使用 Portfly？';

  @override
  String get haveAccount => '已有账户？';

  @override
  String get verifyTitle => '确认是您本人';

  @override
  String get methodTelegram => 'Telegram';

  @override
  String get methodTotp => '身份验证器应用';

  @override
  String get verifyTelegramHint => '请输入发送到您 Telegram 的验证码';

  @override
  String get verifyTotpHint => '请输入身份验证器应用中的验证码';

  @override
  String get code => '验证码';

  @override
  String get resendCode => '重新发送验证码';

  @override
  String get codeSent => '验证码已发送';

  @override
  String get useAnotherLogin => '使用其他账户';

  @override
  String get signupTitle => '加入 Portfly';

  @override
  String get signupHint => '找工作、组建团队、展示您的作品集';

  @override
  String get firstName => '名';

  @override
  String get lastName => '姓';

  @override
  String get resetTitle => '重置密码';

  @override
  String get resetHint => '我们会将验证码发送到您账户绑定的 Telegram';

  @override
  String get resetCodeHint => '请输入 Telegram 收到的验证码。如果你使用身份验证器应用，请改为输入恢复码：该应用将被关闭。';

  @override
  String get sendCode => '发送验证码';

  @override
  String get newPassword => '新密码';

  @override
  String get authenticatorCode => '验证器验证码';

  @override
  String get changePassword => '修改密码';

  @override
  String get passwordChanged => '密码已修改，现在可以登录了。';

  @override
  String get errGeneric => '出了点问题，请重试。';

  @override
  String get errNetwork => '无法连接服务器，请检查网络。';

  @override
  String get errUnauthorized => '登录已过期，请重新登录。';

  @override
  String get errForbidden => '您无权访问此内容。';

  @override
  String get errNotFound => '未找到内容。';

  @override
  String get errTooManyRequests => '请求过于频繁，请稍候。';

  @override
  String get errServer => '服务器出现问题，请稍后重试。';

  @override
  String get retry => '重试';

  @override
  String get cancel => '取消';

  @override
  String get close => '关闭';

  @override
  String get save => '保存';

  @override
  String get saved => '已保存';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get back => '返回';

  @override
  String get next => '下一步';

  @override
  String get search => '搜索';

  @override
  String get loading => '加载中…';

  @override
  String get showMore => '显示更多';

  @override
  String get language => '语言';

  @override
  String get minimize => '最小化';

  @override
  String get maximize => '最大化';

  @override
  String get restoreDown => '还原';

  @override
  String get navPorts => 'Port';

  @override
  String get navTasks => '任务';

  @override
  String get navMessages => '消息';

  @override
  String get navNotifications => '通知';

  @override
  String get navSettings => '设置';

  @override
  String get navProfile => '个人资料';

  @override
  String get justNow => '刚刚';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 分钟前');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 小时前');
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 天前');
    return '$_temp0';
  }

  @override
  String get phoneRequiredTitle => '验证您的手机号';

  @override
  String get phoneRequiredAction => '打开安全设置';

  @override
  String get dateClear => '清除';

  @override
  String get dateToday => '今天';

  @override
  String get datePreviousMonth => '上个月';

  @override
  String get dateNextMonth => '下个月';

  @override
  String get commonUsername => '用户名';

  @override
  String get commonAgreedAmount => '约定金额';

  @override
  String get commonPaymentVerified => '付款已验证';

  @override
  String commonMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 名成员');
    return '$_temp0';
  }

  @override
  String commonDueDate(String date) {
    return '截止 $date';
  }

  @override
  String get commonOpenPort => '打开 Port';

  @override
  String get commonRequestToJoin => '申请加入';

  @override
  String get commonRole => '角色';

  @override
  String get commonEGFrontendEngineer => '例如：前端工程师';

  @override
  String get commonMessage => '留言';

  @override
  String get commonWhyYouAreA => '说明您为何合适：经验、可用时间、链接';

  @override
  String get commonNoPhoneEMail => '请勿填写手机号、邮箱或 Telegram。被接受后可在 Port 聊天中沟通。';

  @override
  String commonPortPricePrice(String price) {
    return 'Port 价格：$price';
  }

  @override
  String get commonDeliveryTime => '交付时间';

  @override
  String get commonDaysEG14 => '天数，例如 14';

  @override
  String get commonSendRequest => '发送申请';

  @override
  String get commonAll => '全部';

  @override
  String get commonOpenToWork => '接受工作';

  @override
  String get commonPort => 'Port';

  @override
  String get commonPriority => '优先级';

  @override
  String get commonStatus => '状态';

  @override
  String get commonToDo => '待办';

  @override
  String get commonInProgress => '进行中';

  @override
  String get commonDone => '已完成';

  @override
  String get commonAddToCandidates => '加入候选人';

  @override
  String get commonAccept => '接受';

  @override
  String get commonDecline => '拒绝';

  @override
  String get commonCopy => '复制';

  @override
  String get commonManage => '管理';

  @override
  String get commonYesterday => '昨天';

  @override
  String get commonMembers => '成员';

  @override
  String get commonOwner => '所有者';

  @override
  String get commonMember => '成员';

  @override
  String get commonNoDescriptionYet => '暂无描述。';

  @override
  String get commonCompleted => '已完成';

  @override
  String get commonAll2 => '全部';

  @override
  String get commonNotSet => '未设置';

  @override
  String get commonUpload => '上传';

  @override
  String get commonOverview => '概览';

  @override
  String get commonAnalytics => '数据分析';

  @override
  String get commonType => '类型';

  @override
  String get commonImage => '图片';

  @override
  String get commonTitle => '标题';

  @override
  String get commonDescription => '描述';

  @override
  String get commonDocument => '文档';

  @override
  String commonPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 人');
    return '$_temp0';
  }

  @override
  String get commonTrafficSources => '流量来源';

  @override
  String get commonNewPort => '新建 Port';

  @override
  String get commonInReview => '审核中';

  @override
  String commonDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 天');
    return '$_temp0';
  }

  @override
  String get commonDueDate2 => '截止日期';

  @override
  String get commonNoDueDate => '无截止日期';

  @override
  String get commonTeam => '团队';

  @override
  String get commonProgress => '进度';

  @override
  String get commonYou => '您';

  @override
  String get commonInviteMember => '邀请成员';

  @override
  String get commonStart => '开始';

  @override
  String commonDeleteName(String name) {
    return '删除 $name？';
  }

  @override
  String get commonCloseAndPayOut => '关闭并发放报酬';

  @override
  String get commonSignIn => '登录';

  @override
  String get commonNewTask => '新建任务';

  @override
  String get commonBacklog => '待规划';

  @override
  String get lightTheme => '浅色主题';

  @override
  String get darkTheme => '深色主题';

  @override
  String get fullScreen => '全屏';

  @override
  String get exitFullScreen => '退出全屏';

  @override
  String get portfolioBadgeVerified => '已通过证件验证';

  @override
  String get portfolioBadgePremium => 'Premium 会员';

  @override
  String get homePlanPremium => 'Premium';

  @override
  String homePremiumUntil(String date) {
    return '有效期至 $date';
  }

  @override
  String confirmSolve(String problem) {
    return '请计算以确认：$problem';
  }

  @override
  String get confirmAnswer => '答复';

  @override
  String get trayOpen => '打开 Portfly';

  @override
  String get trayQuit => '退出';

  @override
  String get desktopStillRunning => 'Portfly 仍在运行';

  @override
  String get desktopStillRunningHint => '新消息会显示在这里。要完全关闭，请使用时钟旁边的图标。';

  @override
  String updateAvailable(String version) {
    return 'Portfly $version 已发布';
  }

  @override
  String updateInstall(String version) {
    return '安装 $version';
  }

  @override
  String updateDownloading(String percent) {
    return '正在下载 $percent%';
  }

  @override
  String get updateInstalling => '正在安装…';

  @override
  String get updateDownloadingPlain => '正在下载…';

  @override
  String get updateFailed => '无法安装更新。请重试，或从 portfly.me/download 下载。';

  @override
  String get chatSearchHint => '搜索 Port 和成员';

  @override
  String get chatNoConversations => '暂无会话。';

  @override
  String chatNoMatches(String query) {
    return '没有匹配“$query”的会话。';
  }

  @override
  String get chatNoConversationsTitle => '暂无会话';

  @override
  String get chatNoConversationsHint => '每个 Port 都有团队聊天。创建或加入 Port，即可与团队交流。';

  @override
  String get chatPickTitle => '选择会话';

  @override
  String get chatPickHint => '在左侧选择一个 Port 以打开其聊天。';

  @override
  String get chatCompleted => '已完成';

  @override
  String get chatNoMessagesYet => '暂无消息';

  @override
  String get chatDeletedUser => '已删除的用户';

  @override
  String get chatPhoto => '照片';

  @override
  String chatPhotoFrom(String name) {
    return '来自 $name 的照片';
  }

  @override
  String get chatPhotoFromYou => '您发送的照片';

  @override
  String get chatImageFailed => '无法加载图片。';

  @override
  String get chatEdited => '已编辑';

  @override
  String get chatEditing => '正在编辑消息';

  @override
  String get chatReply => '回复';

  @override
  String chatReplyingTo(String name) {
    return '回复 $name';
  }

  @override
  String get chatCancelReply => '取消回复';

  @override
  String get chatWriteHint => '输入消息…';

  @override
  String get chatSend => '发送';

  @override
  String get chatAttachImage => '添加图片';

  @override
  String get chatRemoveImage => '移除图片';

  @override
  String get chatImages => '图片';

  @override
  String get chatLoadOlder => '加载更早的消息';

  @override
  String get chatNoMessages => '暂无消息。';

  @override
  String get chatSayHello => '暂无消息，打个招呼吧！';

  @override
  String get chatClosedNote => '此 Port 已关闭，聊天记录为只读。';

  @override
  String get chatDeleteTitle => '删除这条消息？';

  @override
  String get chatDeleteMessage => '该消息将对 Port 中的所有人移除。';

  @override
  String get chatMessageDeleted => '消息已删除';

  @override
  String get chatTaskNoAccess => '此任务未分配给您。只有 Port 所有者、管理员和任务负责人可以打开。';

  @override
  String chatMemberYou(String name) {
    return '$name（您）';
  }

  @override
  String chatPortDue(String date) {
    return '截止 $date';
  }

  @override
  String get chatOpenInPort => '在 Port 中打开';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 条未读消息');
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
  String get chatAttach => '附加';

  @override
  String get chatAttachFile => '附加文件';

  @override
  String get chatPaste => '从剪贴板粘贴';

  @override
  String get chatCopied => '已复制';

  @override
  String get chatCopyFailed => '无法复制';

  @override
  String get chatCopyText => '复制文本';

  @override
  String get chatCopyImage => '复制图片';

  @override
  String chatCopyFile(String name) {
    return '复制 $name';
  }

  @override
  String get notifUnread => '未读';

  @override
  String get notifMarkAllRead => '全部标为已读';

  @override
  String get notifShowOlder => '显示更早的';

  @override
  String get notifCaughtUp => '已全部查看';

  @override
  String get notifCaughtUpHint => '没有未读通知。';

  @override
  String get notifEmpty => '暂无通知';

  @override
  String get notifEmptyHint => '邀请、申请、录用邀约和任务动态会显示在这里。';

  @override
  String get portsSearchHint => '搜索 Port';

  @override
  String get portsRoleOwner => '我创建的';

  @override
  String get portsRoleMember => '我加入的';

  @override
  String get portsEmptyTitle => '这里没有 Port';

  @override
  String get portsEmptyHint => '换个筛选条件，或新建一个 Port。';

  @override
  String get portStatusTrack => '进展顺利';

  @override
  String get portStatusRisk => '有风险';

  @override
  String get portVisibilityPublic => '公开';

  @override
  String get portVisibilityLink => '链接';

  @override
  String get portVisibilityPrivate => '私密';

  @override
  String get portVisibilityPublicHint => '显示在“发现”中，任何人都可申请加入';

  @override
  String get portVisibilityLinkHint => '不公开列出，持链接者可查看并申请';

  @override
  String get portVisibilityPrivateHint => '仅限您的团队';

  @override
  String get portRoleAdmin => '管理员';

  @override
  String portOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 个未完成任务');
    return '$_temp0';
  }

  @override
  String get portNoOpenTasks => '没有未完成任务';

  @override
  String get portCreateAction => '创建 Port';

  @override
  String get portName => '名称';

  @override
  String get portNameHint => '例如：移动应用改版';

  @override
  String portPriceLabel(String currency) {
    return '价格，$currency';
  }

  @override
  String get portPriceHint => '例如：1500';

  @override
  String get portOptional => '选填';

  @override
  String get portDescriptionHint => '目标、范围、链接…';

  @override
  String get portVisibility => '可见性';

  @override
  String get portChat => 'Port 聊天';

  @override
  String get portTabTimers => '计时';

  @override
  String get portTabHiring => '招募';

  @override
  String get portTabDocuments => '文档';

  @override
  String portOwnerLine(String name) {
    return '所有者：$name';
  }

  @override
  String get portClosedNote => '此 Port 已关闭，历史记录为只读。';

  @override
  String get portAbout => '关于此 Port';

  @override
  String get portPrice => '价格';

  @override
  String get portNoFixedPrice => '无固定价格';

  @override
  String get portHiringOpen => '招募中';

  @override
  String get portHiringPaused => '已暂停';

  @override
  String get portHiringPausedButton => '招募已暂停';

  @override
  String get portOpenRoles => '开放角色';

  @override
  String get portAnyRole => '任意角色。请告诉所有者您能提供什么帮助。';

  @override
  String get portMyStatusRequest => '申请已发送，等待所有者处理';

  @override
  String get portMyStatusCandidate => '您是候选人';

  @override
  String get portMyStatusRejected => '您的申请已被拒绝';

  @override
  String get portMyStatusInvited => '您已被邀请加入此 Port';

  @override
  String get portInvitationAccepted => '您已加入 Port';

  @override
  String get portViewOffer => '查看录用邀约';

  @override
  String get portRequestSent => '申请已发送';

  @override
  String get portJoinTitle => '申请加入';

  @override
  String portJoinHint(String name) {
    return '$name 的所有者将审核您的申请。';
  }

  @override
  String portJoinPrice(String currency) {
    return '您的报价，$currency';
  }

  @override
  String get portStatProgressHint => '按任务难度加权';

  @override
  String get portStatOpen => '未完成任务';

  @override
  String portStatOpenHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '待规划中 $count 个', zero: '待规划中暂无');
    return '$_temp0';
  }

  @override
  String get portStatReview => '等待审核';

  @override
  String get portStatNothingWaiting => '无等待项';

  @override
  String get portPaid => '已支付';

  @override
  String portPaidOf(String paid, String total) {
    return '$paid / $total';
  }

  @override
  String get portUpdated => '更新于';

  @override
  String get portView => '查看';

  @override
  String get portOpenTasksAction => '打开任务';

  @override
  String get portOnlyOwnerManages => '只有所有者可以添加或移除成员';

  @override
  String get portInviteHint => '对方会收到通知，接受后即可加入。';

  @override
  String get portInviteSend => '发送邀请';

  @override
  String portInviteSent(String name) {
    return '邀请已发送给 $name';
  }

  @override
  String get portUsernameHint => '例如：omar_haddad';

  @override
  String get portMemberTitle => '职位';

  @override
  String portAgreed(String amount) {
    return '约定 $amount';
  }

  @override
  String get portLockedUntilClose => 'Port 关闭前锁定';

  @override
  String portAdminOn(String name) {
    return '$name 已成为管理员';
  }

  @override
  String portAdminOff(String name) {
    return '$name 不再是管理员';
  }

  @override
  String get portRemove => '移除';

  @override
  String portRemoveTitle(String name) {
    return '移除 $name？';
  }

  @override
  String get portRemoveMessage => '对方将无法再访问此 Port。';

  @override
  String portRemoved(String name) {
    return '已移除 $name';
  }

  @override
  String get portPendingInvites => '待处理的邀请';

  @override
  String portInvitedAgo(String time) {
    return '$time邀请';
  }

  @override
  String get portWaiting => '等待中';

  @override
  String get portKeep => '保留';

  @override
  String get portInviteCancel => '取消邀请';

  @override
  String portInviteCancelTitle(String name) {
    return '取消对 $name 的邀请？';
  }

  @override
  String get portInviteCancelMessage => '该邀请将失效，您之后可以再次邀请。';

  @override
  String get portInviteCancelled => '邀请已取消';

  @override
  String get portStageRequested => '已申请';

  @override
  String get portStageCandidates => '候选人';

  @override
  String get portStageAccepted => '已接受';

  @override
  String get portStageRejected => '已拒绝';

  @override
  String get portStageRequestedEmpty => '没有新申请。';

  @override
  String get portStageCandidatesEmpty => '还没有候选人。请从“已申请”中添加。';

  @override
  String get portStageAcceptedEmpty => '还没有人被接受。';

  @override
  String get portStageRejectedEmpty => '没有已拒绝的申请。';

  @override
  String get portHiringStateClosed => '此 Port 已关闭，招募已结束';

  @override
  String get portHiringStateOpen => '招募中，任何人都可申请加入';

  @override
  String get portHiringStatePaused => '招募已暂停，不再接收新申请';

  @override
  String get portPause => '暂停';

  @override
  String get portPauseTitle => '暂停招募？';

  @override
  String get portPauseMessage => '对方将无法再发送新申请，现有申请会保留在这里。';

  @override
  String get portPauseConfirm => '暂停招募';

  @override
  String get portHiringStartedToast => '招募已开始';

  @override
  String get portHiringPausedToast => '招募已暂停';

  @override
  String get portApplicant => '申请者';

  @override
  String portRequestedOn(String date) {
    return '申请于 $date';
  }

  @override
  String portAsked(String amount) {
    return '报价 $amount';
  }

  @override
  String portOfferBadge(String amount) {
    return '录用邀约 $amount，等待回复';
  }

  @override
  String get portReject => '拒绝';

  @override
  String portRejectTitle(String name) {
    return '拒绝 $name？';
  }

  @override
  String get portRejectMessage => '该申请将移至“已拒绝”。';

  @override
  String portRejected(String name) {
    return '已拒绝 $name';
  }

  @override
  String get portReconsiderConfirm => '重新考虑';

  @override
  String portReconsiderTitle(String name) {
    return '重新考虑 $name？';
  }

  @override
  String get portReconsiderMessage => '该申请将回到“已申请”。';

  @override
  String portMovedToRequested(String name) {
    return '$name 已移至“已申请”';
  }

  @override
  String portCandidateTitle(String name) {
    return '将 $name 加入候选人？';
  }

  @override
  String portCandidateMessage(String role) {
    return '应聘角色：$role。';
  }

  @override
  String portCandidateMessageOffer(String role) {
    return '应聘角色：$role。之后即可发送录用邀约。';
  }

  @override
  String portAddedCandidate(String name) {
    return '$name 已加入候选人';
  }

  @override
  String portAcceptTitle(String name) {
    return '接受 $name？';
  }

  @override
  String portAcceptMessage(String name, String port, String role) {
    return '$name 将以 $role 身份加入 $port。';
  }

  @override
  String portJoinedPort(String name, String port) {
    return '$name 已加入 $port';
  }

  @override
  String get portJoinedBadge => '已加入 Port';

  @override
  String get portOffer => '录用邀约';

  @override
  String portOfferTitleOwner(String name) {
    return '给 $name 的录用邀约';
  }

  @override
  String portOfferTitleCandidate(String name) {
    return '来自 $name 的录用邀约';
  }

  @override
  String portOfferForRole(String applicant, String port) {
    return '$applicant，$port';
  }

  @override
  String portOfferFrom(String name) {
    return '来自 $name';
  }

  @override
  String get portOfferMake => '发出录用邀约';

  @override
  String get portOfferChange => '修改录用邀约';

  @override
  String get portOfferSend => '发送录用邀约';

  @override
  String get portOfferSent => '录用邀约已发送';

  @override
  String get portOfferAsked => '对方报价';

  @override
  String get portOfferYourBid => '您的报价';

  @override
  String get portOfferAgreed => '约定金额';

  @override
  String get portOfferPendingTitle => '待回复的录用邀约';

  @override
  String get portOfferWaiting => '等待回复';

  @override
  String portOfferWaitingFor(String name) {
    return '等待 $name 回复。';
  }

  @override
  String get portOfferClosedHint => '此 Port 已关闭，只能拒绝该录用邀约。';

  @override
  String portOfferAcceptHint(String port) {
    return '接受后即可加入 $port。金额将在 Port 关闭时发放。';
  }

  @override
  String get portOfferAccept => '接受录用邀约';

  @override
  String portOfferJoined(String port) {
    return '您已加入 $port';
  }

  @override
  String get portOfferDeclinedToast => '录用邀约已拒绝';

  @override
  String get portOfferWithdraw => '撤回';

  @override
  String get portOfferWithdrawnToast => '录用邀约已撤回';

  @override
  String get portOfferNone => '暂无录用邀约，所有者正在审核候选人。';

  @override
  String get portOfferPayFirst => '请先支付 Port 价格。付款验证通过后才能发送录用邀约。';

  @override
  String portOfferAmount(String currency) {
    return '金额，$currency';
  }

  @override
  String portOfferAvailable(String amount) {
    return 'Port 价格中最多还剩 $amount。';
  }

  @override
  String get portOfferNote => '备注';

  @override
  String get portOfferNoteHint => '范围、时间线、里程碑…';

  @override
  String get portOfferHistory => '历史';

  @override
  String get portOfferAccepted => '已接受';

  @override
  String get portOfferDeclined => '已拒绝';

  @override
  String get portOfferWithdrawn => '已撤回';

  @override
  String get portOfferPending => '待回复';

  @override
  String portOfferAnswered(String created, String responded) {
    return '$created，$responded回复';
  }

  @override
  String get portDocSearch => '按名称或编号搜索';

  @override
  String portUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '正在上传 $count 个…');
    return '$_temp0';
  }

  @override
  String portUploaded(String file, String key) {
    return '$file 已上传，编号 $key';
  }

  @override
  String portDocCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 个文件');
    return '$_temp0';
  }

  @override
  String get portDocEmptyTitle => '暂无文档';

  @override
  String get portDocEmptyHint => '上传规格说明、表格、PDF 或图片一次，之后即可在聊天中通过编号讨论。';

  @override
  String get portDocEmptyClosed => '此 Port 已关闭，且没有文档。';

  @override
  String portDocNoMatch(String query) {
    return '没有匹配“$query”的文档。';
  }

  @override
  String get portDocKindSheet => '表格';

  @override
  String get portDocKindPdf => 'PDF';

  @override
  String portCopyKey(String key) {
    return '复制 $key';
  }

  @override
  String portKeyCopied(String key) {
    return '$key 已复制，可粘贴到聊天中';
  }

  @override
  String portDownload(String name) {
    return '下载 $name';
  }

  @override
  String get portDocOpenFailed => '无法打开此文件。';

  @override
  String get portDocDeleteMessage => '提到该文档的聊天消息将显示为已移除。';

  @override
  String portDocDeleted(String name) {
    return '$name 已删除';
  }

  @override
  String get portSettingsGeneral => '常规';

  @override
  String get portSettingsJobPost => '招聘信息';

  @override
  String get portSettingsSaved => '设置已保存';

  @override
  String get portPriceVerifiedHint => '固定价格。支付后，信息将显示“付款已验证”。';

  @override
  String get portRolesHint => '用逗号分隔。申请加入时，对方从中选择一个。';

  @override
  String get portRolesPlaceholder => '前端工程师, 设计师';

  @override
  String get portPayment => '付款';

  @override
  String portPay(String amount) {
    return '支付 $amount';
  }

  @override
  String get portPayStarting => '正在发起…';

  @override
  String portPayHintVerified(String amount) {
    return '已支付 $amount。信息显示“付款已验证”。';
  }

  @override
  String get portPayHintNothing => '此 Port 尚未支付任何款项。';

  @override
  String get portPayHintNoPrice => '请先设置价格并支付，即可获得“付款已验证”。';

  @override
  String get portPayHintSave => '支付前请先保存新价格。';

  @override
  String portPayHintPay(String amount) {
    return '支付 $amount，让信息显示“付款已验证”。';
  }

  @override
  String portPaymentWaiting(String amount, String time) {
    return '$time发起了 $amount 的付款，正在等待支付系统确认。';
  }

  @override
  String portPaymentPaidOn(String created, String paid) {
    return '$created，$paid支付';
  }

  @override
  String get portPaymentPending => '待处理';

  @override
  String get portPaymentPaid => '已支付';

  @override
  String get portPaymentCancelled => '已取消';

  @override
  String get portPaymentRefunded => '已退款';

  @override
  String get portCloseHint => '将 Port 标记为已完成，向每位成员发放约定金额，并把价格中未使用的部分退还给您。此操作无法撤销。';

  @override
  String get portCloseReview => '查看并关闭';

  @override
  String get portClosedPaid => '团队已获得报酬，款项已进入他们的收入余额。';

  @override
  String get portTransferRefund => '未使用的价格';

  @override
  String portFeeLine(String amount, String fee) {
    return '$amount，手续费 $fee';
  }

  @override
  String portFee(String amount) {
    return '手续费 $amount';
  }

  @override
  String portCloseModalTitle(String name) {
    return '关闭 $name？';
  }

  @override
  String get portCloseModalHint => '下列所有人将从 Port 价格中获得报酬。此操作无法撤销。';

  @override
  String get portCloseRefund => '价格中未使用的部分';

  @override
  String get portCloseNothing => '此 Port 尚未支付任何款项，仅标记为已完成。';

  @override
  String portClosePaid(String amount) {
    return '已发放 $amount';
  }

  @override
  String portClosePaidFee(String paid, String percent, String total) {
    return '已发放 $paid，Portfly 手续费 $percent% = $total';
  }

  @override
  String get portClosedToast => 'Port 已关闭，团队已获得报酬';

  @override
  String get portDangerZone => '危险操作';

  @override
  String get portDeleteHint => '将删除所有任务、文档、聊天、成员和招募数据。已存入款项的 Port 须先关闭。';

  @override
  String get portDeleteMessage => '所有任务、文档、聊天、成员和招募数据都将被删除，且无法撤销。';

  @override
  String get portDeleteConfirm => '删除 Port';

  @override
  String get portUnsaved => '您有未保存的更改';

  @override
  String get portDiscard => '放弃';

  @override
  String get portAnalyticsCompleted => '已完成';

  @override
  String portAnalyticsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '共 $count 个任务');
    return '$_temp0';
  }

  @override
  String get portAnalyticsBugs => '未修复缺陷';

  @override
  String get portAnalyticsNoBugs => '没有未修复缺陷';

  @override
  String get portAnalyticsFixBugs => '请在下次发布前修复';

  @override
  String get portNoPriceSet => '未设置价格';

  @override
  String get portAnalyticsByStatus => '按状态统计任务';

  @override
  String get portAnalyticsByStatusHint => '看板与待规划合计';

  @override
  String get portAnalyticsWorkload => '工作量';

  @override
  String get portAnalyticsWorkloadHint => '每位成员的未完成任务，按难度加权';

  @override
  String portAnalyticsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '未完成 $count');
    return '$_temp0';
  }

  @override
  String get portAnalyticsByType => '按类型统计任务';

  @override
  String get portAnalyticsByTypeHint => '需求、任务和缺陷';

  @override
  String get portAnalyticsFunnel => '招募漏斗';

  @override
  String get portAnalyticsFunnelHint => '各阶段的申请者';

  @override
  String get portStatusReviewTask => '审核中';

  @override
  String get portTypeStories => '需求';

  @override
  String get portTypeBugs => '缺陷';

  @override
  String get portCreateDiscardTitle => '要放弃这个端口吗？';

  @override
  String get portCreateDiscardHint => '你输入的内容不会保存。';

  @override
  String get portCreateDiscard => '放弃';

  @override
  String get portStepBasicsTitle => '这个端口是做什么的？';

  @override
  String get portStepBasicsHint => '起一个清晰的名称并描述目标。';

  @override
  String get portStepTermsTitle => '价格和截止日期';

  @override
  String get portStepTermsHint => '两者都可以稍后修改。';

  @override
  String get portStepTeamTitle => '谁可以看到？';

  @override
  String get portStepTeamHint => '选择可见范围和所需角色。';

  @override
  String portStepOf(String step, String total) {
    return '第 $step 步，共 $total 步';
  }

  @override
  String get portNext => '下一步';

  @override
  String get portPreview => '预览';

  @override
  String portInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 天后');
    return '$_temp0';
  }

  @override
  String get portRolesLabel => '所需角色';

  @override
  String get portRoleAdd => '添加角色';

  @override
  String get portRoleRemove => '移除角色';

  @override
  String portInvitedTo(String port) {
    return '你受邀加入 $port';
  }

  @override
  String get portsAssignedToMe => '分配给我的';

  @override
  String get portsDueSoon => '即将到期';

  @override
  String get portsNoMyTasks => '没有分配给您的未完成任务。';

  @override
  String get portsSelectHint => '选择一个 Port 以查看摘要并打开。';

  @override
  String get portYourRole => '您的角色';

  @override
  String get portProfessions => '职业';

  @override
  String get portSkills => '技能';

  @override
  String get portProfessionsSearch => '搜索职业…';

  @override
  String get portSkillsSearch => '搜索技能…';

  @override
  String get portTagsAddMore => '添加更多…';

  @override
  String portProfessionsLimit(String max) {
    return '最多 $max 个职业';
  }

  @override
  String portSkillsLimit(String max) {
    return '最多 $max 项技能';
  }

  @override
  String portProfessionsEmpty(String query) {
    return '没有与“$query”匹配的职业';
  }

  @override
  String portSkillsEmpty(String query) {
    return '没有匹配“$query”的技能';
  }

  @override
  String portTagRemove(String name) {
    return '移除 $name';
  }

  @override
  String get settingsAppearance => '外观';

  @override
  String get theme => '主题';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get settingsProfileHint => '头像、姓名、简介和求职偏好。';

  @override
  String get settingsSecurity => '安全';

  @override
  String get settingsSecurityHint => '密码、两步验证、手机号和设备。';

  @override
  String get settingsBilling => '套餐与额度';

  @override
  String get settingsBillingHint => '您的套餐、已用额度以及 Premium 的增值内容。';

  @override
  String get settingsPlanFree => '免费版';

  @override
  String get settingsPlanTitle => '您的套餐';

  @override
  String get settingsCurrentPlan => '当前套餐';

  @override
  String get settingsPlanFreeHint => 'Premium 每天提供更多申请和 Port 额度、更大的团队，并在搜索中置顶。';

  @override
  String get settingsPaymentSoon => '在线支付即将上线。';

  @override
  String get settingsCompare => '免费版与 Premium 对比';

  @override
  String get settingsCompareHint => '每日额度按最近 24 小时计算。Premium 到期后不会删除任何内容，只是超出免费额度后无法再添加。';

  @override
  String get settingsUnlimited => '不限';

  @override
  String get settingsLimitActivePorts => '进行中的 Port';

  @override
  String get settingsStorageByPort => '按 Port 查看存储空间';

  @override
  String get settingsStorageHint => '查看每个 Port 占用了多少空间。';

  @override
  String settingsStorageOf(String size) {
    return '/ $size';
  }

  @override
  String get settingsStorageChatImagesTitle => '聊天图片';

  @override
  String settingsStorageUpsell(String size) {
    return 'Premium 提供 $size。';
  }

  @override
  String get settingsStorageEmpty => '还没有文件';

  @override
  String get settingsStorageEmptyHint => '你的 Port 中的文档和聊天图片都会显示在这里，无论是谁上传的。';

  @override
  String get settingsSeePremium => '了解 Premium';

  @override
  String get settingsStorageByPortHint => '你所有 Port 中的文件都计入你的存储空间，无论是谁上传的。已完成的 Port 也会计入——请删除不再需要的文件。';

  @override
  String settingsStorageChatImages(String size) {
    return '聊天图片 $size';
  }

  @override
  String get settingsLimitDailyPorts => '每天新建 Port';

  @override
  String get settingsLimitMembers => '每个 Port 的成员数';

  @override
  String get settingsLimitStorage => '存储空间';

  @override
  String get settingsLimitInvites => '每天邀请数';

  @override
  String get settingsLimitRequests => '每天申请数';

  @override
  String get settingsLimitOpenRequests => '同时等待中的申请';

  @override
  String get settingsLimitProjects => '作品展示项';

  @override
  String get settingsLimitPhotos => '每项照片数';

  @override
  String get settingsLimitFeatured => '精选项';

  @override
  String get settingsLimitSkills => '技能';

  @override
  String get settingsLimitAnalyticsDays => '资料数据历史';

  @override
  String get settingsPerkTop => '申请者列表置顶';

  @override
  String get settingsPerkSearch => '在专家搜索中排名更靠前';

  @override
  String get settingsUsagePorts => '新建 Port，24 小时';

  @override
  String get settingsUsageRequests => '申请，24 小时';

  @override
  String get settingsUsageOpenRequests => '等待中的申请';

  @override
  String get settingsUsageInvites => '邀请，24 小时';

  @override
  String get settingsUploadPhoto => '上传照片';

  @override
  String get settingsRemovePhoto => '移除';

  @override
  String get settingsRemovePhotoTitle => '移除头像？';

  @override
  String get settingsRemovePhotoMessage => '将改为显示您的姓名首字母。';

  @override
  String get settingsPhotoHint => '方形裁剪，至少 400×400 px。支持 JPEG、PNG 或 WebP。';

  @override
  String get settingsPhotoUpdated => '照片已更新';

  @override
  String get settingsPhotoRemoved => '照片已移除';

  @override
  String get settingsVerifiedName => '已通过证件验证。如需修改姓名，请联系客服。';

  @override
  String get settingsBio => '简介';

  @override
  String get settingsBioHint => '技能、经历和教育背景请在作品集中填写。';

  @override
  String get settingsBirthday => '生日';

  @override
  String get settingsTimezone => '时区';

  @override
  String get settingsNothingFound => '未找到结果';

  @override
  String get settingsOpenToWorkHint => '显示在您的公开资料中，客户和 Port 所有者可看到您愿意接新工作。';

  @override
  String get settingsPasswordHintNever => '请使用未在其他地方使用过的强密码。';

  @override
  String settingsPasswordChangedAgo(String ago) {
    return '上次修改：$ago。';
  }

  @override
  String get settingsCurrentPassword => '当前密码';

  @override
  String get settingsOtherDevicesSignedOut => '其他设备将退出登录。';

  @override
  String get settingsPasswordChanged => '密码已修改，其他设备已退出登录。';

  @override
  String get settingsEnabled => '已启用';

  @override
  String get settingsConnected => '已绑定';

  @override
  String get settingsSetUp => '设置';

  @override
  String get settingsDisable => '停用';

  @override
  String get settingsChange => '更改';

  @override
  String get settingsConnect => '绑定';

  @override
  String get settingsDisconnect => '解除绑定';

  @override
  String get settingsConfirm => '确认';

  @override
  String get settingsTotpOnHint => '已开启：登录时需要输入应用中的验证码。';

  @override
  String get settingsTotpOffHint => '支持 Google Authenticator、1Password、Aegis 等应用的验证码…';

  @override
  String get settingsTotpSetupTitle => '设置身份验证器应用';

  @override
  String get settingsTotpDisableTitle => '停用身份验证器应用？';

  @override
  String get settingsTotpScan => '用身份验证器应用扫描二维码，然后输入显示的 6 位验证码。';

  @override
  String get settingsOpenAuthenticator => '打开身份验证器应用';

  @override
  String get settingsManualKey => '无法扫描？请手动输入此密钥';

  @override
  String get settingsKeyCopied => '密钥已复制';

  @override
  String get settingsAppCode => '应用中的验证码';

  @override
  String get settingsConfirmPassword => '确认您的密码';

  @override
  String get settingsTurnOn => '开启';

  @override
  String get settingsTotpOff => '身份验证器应用已关闭。';

  @override
  String get settingsRecoveryTitle => '保存您的恢复码';

  @override
  String get settingsRecoveryHint => '每个代码只能使用一次。请妥善保存：如果忘记密码，一个代码即可重置密码并关闭身份验证器。';

  @override
  String get settingsCodesCopied => '恢复码已复制';

  @override
  String get settingsSavedThem => '我已保存';

  @override
  String get settingsPhoneTelegram => '手机号与 Telegram';

  @override
  String settingsPhoneOnHint(String phone) {
    return '$phone：可用于登录，验证码和密码重置会发送到 Telegram。';
  }

  @override
  String get settingsPhoneOffHint => '通过我们的 Telegram 机器人绑定手机号，即可用它登录并重置密码。';

  @override
  String get settingsLinkPhoneTitle => '绑定手机号';

  @override
  String get settingsPhoneNumber => '手机号';

  @override
  String settingsPhoneCodeWaiting(String phone) {
    return '如果 $phone 已在我们的 Telegram 机器人中确认，验证码就在那个 Telegram 里。';
  }

  @override
  String get settingsBotStep => '没收到验证码？请在机器人中确认号码：打开机器人并点击“发送我的号码”，然后重新发送验证码。';

  @override
  String get settingsOpenBot => '打开 Telegram 机器人';

  @override
  String get settingsChangeNumber => '更换号码';

  @override
  String settingsResendIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(seconds, locale: localeName, other: '$seconds 秒后可重发');
    return '$_temp0';
  }

  @override
  String get settingsPhoneLinked => '手机号和 Telegram 已绑定。';

  @override
  String get settingsPhoneUnlinked => '手机号和 Telegram 已解除绑定。';

  @override
  String get settingsUnlinkPhoneTitle => '解除手机号和 Telegram 绑定？';

  @override
  String get settingsUnlinkPhoneHint => '您将无法再用此号码登录，登录验证码和密码重置也不再发送到 Telegram。';

  @override
  String get settingsProofConfirmWith => '通过以下方式确认是您本人';

  @override
  String get settingsProofTelegramOption => '当前 Telegram';

  @override
  String get settingsProofTelegramLabel => '当前 Telegram 中的验证码';

  @override
  String get settingsProofTelegramHint => '验证码已发送到此账户绑定的 Telegram。';

  @override
  String get settingsProofTotpHint => '请打开身份验证器应用并输入 6 位验证码。';

  @override
  String get settingsProofSessionOption => '我的 Telegram 已丢失';

  @override
  String get settingsProofSessionHint => '无需验证码。仅限已登录一段时间的设备使用。';

  @override
  String get settingsSessions => '活跃会话';

  @override
  String settingsSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '已在 $count 台设备上登录');
    return '$_temp0';
  }

  @override
  String settingsSessionTooNew(String date) {
    return '为了您的安全，此设备从 $date 起才能让其他设备退出登录。您随时可以退出当前设备。';
  }

  @override
  String get settingsThisDevice => '本设备';

  @override
  String get settingsThisDeviceName => '本设备';

  @override
  String get settingsUnknownDevice => '未知设备';

  @override
  String get settingsUnknownLocation => '未知位置';

  @override
  String get settingsActiveNow => '当前在线';

  @override
  String get settingsSignOut => '退出登录';

  @override
  String settingsSignOutDeviceTitle(String device) {
    return '让 $device 退出登录？';
  }

  @override
  String get settingsSignOutDeviceMessage => '该设备需要重新登录。';

  @override
  String get settingsDeviceSignedOut => '设备已退出登录。';

  @override
  String get settingsSignOutOthers => '退出其他设备';

  @override
  String get settingsSignOutOthersTitle => '退出其他设备？';

  @override
  String settingsSignOutOthersMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '其他 $count 台设备需要重新登录。您在此设备上保持登录。');
    return '$_temp0';
  }

  @override
  String get settingsOthersSignedOut => '其他设备已退出登录。';

  @override
  String get settingsSignOutEverywhere => '退出所有设备';

  @override
  String get settingsSignOutEverywhereTitle => '退出所有设备？';

  @override
  String get settingsSignOutEverywhereMessage => '所有设备都将退出登录，包括本设备。您需要重新登录。';

  @override
  String get settingsActivity => '近期登录记录';

  @override
  String get settingsNoActivity => '暂无记录';

  @override
  String get settingsEventReset => '密码重置';

  @override
  String get settingsResultSuccess => '成功';

  @override
  String get settingsResultFailed => '失败';

  @override
  String get settingsResultIncomplete => '未完成';

  @override
  String get settingsUsernameChange => '更改用户名';

  @override
  String get settingsUsernameNew => '新用户名';

  @override
  String get settingsUsernameRule => '每月可更改一次。';

  @override
  String get settingsUsernameWarning => '每月可更改一次。使用旧用户名的链接将失效。';

  @override
  String settingsUsernameNext(String date) {
    return '$date 后可再次更改。';
  }

  @override
  String get settingsUsernameVerified => '已认证账号无法更改用户名。';

  @override
  String get settingsUsernameChanged => '用户名已更改。';

  @override
  String settingsUsernameConfirmTitle(String username) {
    return '将用户名更改为 @$username？';
  }

  @override
  String get settingsUsernameConfirmHint => '30 天内无法再次更改。';

  @override
  String get settingsDesktop => '在此电脑上';

  @override
  String get settingsDesktopAlerts => '在屏幕上显示通知';

  @override
  String get settingsDesktopAlertsHint => '新消息、任务和请求。当前打开的聊天不会提醒。';

  @override
  String get settingsDesktopTray => '关闭后继续运行';

  @override
  String get settingsDesktopTrayHint => '窗口会关闭，时钟旁边的图标会保留。';

  @override
  String get settingsDesktopAutostart => '开机时打开';

  @override
  String settingsDesktopVersion(String version) {
    return '版本 $version';
  }

  @override
  String get settingsDesktopTimer => '计时器置于其他窗口之上';

  @override
  String get settingsDesktopTimerHint => '计时器运行时，屏幕上会保留一个小时钟。可随意拖动，并可从中切换任务。';

  @override
  String get taskScreenTitle => '我的任务';

  @override
  String get taskScopeMine => '我的';

  @override
  String get taskEditTitle => '编辑任务';

  @override
  String get taskCreate => '创建任务';

  @override
  String get taskDone => '已完成';

  @override
  String taskProgressHint(String done, int total) {
    String _temp0 = intl.Intl.pluralLogic(total, locale: localeName, other: '共 $total 个任务');
    return '$_temp0，已完成 $done 个';
  }

  @override
  String taskPriorityOf(String name) {
    return '$name优先级';
  }

  @override
  String taskLevelOf(String name) {
    return '$name难度';
  }

  @override
  String get taskTabActive => '进行中';

  @override
  String get taskTabDoing => '处理中';

  @override
  String get taskTabDone => '已完成';

  @override
  String get taskAllPorts => '全部 Port';

  @override
  String taskFilterOverdue(String count) {
    return '已逾期 · $count';
  }

  @override
  String get taskFilterHigh => '高优先级';

  @override
  String get taskClearFilters => '清除筛选';

  @override
  String get taskQuickAddHint => '添加任务…按回车键';

  @override
  String taskAdded(String key) {
    return '已添加 $key';
  }

  @override
  String taskDragToReorder(String key) {
    return '移动 $key：拖动';
  }

  @override
  String get taskEmptyTitle => '这里空空如也';

  @override
  String get taskEmptyFiltered => '没有符合筛选条件的任务。';

  @override
  String get taskEmptyCalm => '此视图中没有任务，好好享受清闲吧。';

  @override
  String get taskEmptyTeam => '您拥有或管理的 Port 的任务会显示在这里。';

  @override
  String get taskEmptyMine => '您在 Port 中被分配的任务会显示在这里。';

  @override
  String get taskUpdated => '更新于';

  @override
  String get taskUnassigned => '未分配';

  @override
  String get taskFieldLevel => '难度';

  @override
  String get taskFieldAssignees => '负责人';

  @override
  String get taskFieldPlace => '添加到';

  @override
  String get taskTitleHint => '例如：为支付失败添加重试按钮';

  @override
  String get taskDescriptionHint => '详情、链接、验收标准…';

  @override
  String get taskPlaceBoardHint => '直接放到看板';

  @override
  String get taskPlaceBacklogHint => '留待以后规划';

  @override
  String get taskNoPorts => '暂无 Port';

  @override
  String get taskNoPortsHint => '任务属于您拥有或管理的 Port，请先创建一个 Port。';

  @override
  String taskDeleteTitle(String key) {
    return '删除 $key？';
  }

  @override
  String get taskDeleteMessage => '该任务将从 Port 中为整个团队移除，且无法撤销。';

  @override
  String get taskDeleted => '任务已删除';

  @override
  String get taskPortClosedNote => '此 Port 已关闭，其任务为只读。';

  @override
  String get taskReadOnlyNote => '只有 Port 所有者、管理员或任务负责人可以修改此任务。';

  @override
  String get taskResume => '继续';

  @override
  String get taskPause => '暂停';

  @override
  String get taskReopen => '重新打开';

  @override
  String get taskYourTimer => '您的计时器';

  @override
  String get taskTimeSpent => '已用时间';

  @override
  String taskTotalSpent(String time) {
    return '共 $time';
  }

  @override
  String get taskNoTimeTracked => '尚未记录时间。';

  @override
  String get taskTimerDoneHint => '此任务已完成。请重新打开后再记录时间。';

  @override
  String get taskTimerReviewHint => '此任务正在审核中。移回“进行中”后即可再次记录时间。';

  @override
  String taskSpentMinutes(String minutes) {
    return '$minutes 分';
  }

  @override
  String taskSpentHours(String hours) {
    return '$hours 小时';
  }

  @override
  String taskBoardSummary(String done, String open) {
    return '$open 个进行中 · $done 个已完成';
  }

  @override
  String taskBacklogSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 个未完成任务尚未加入“任务”');
    return '$_temp0';
  }

  @override
  String get taskBacklogPlanHint => 'Port 所有者和管理员决定哪些事项转入“任务”';

  @override
  String get taskBacklogEmpty => '待规划列表为空，所有任务都在“任务”中。';

  @override
  String get taskMoveTo => '移动到…';

  @override
  String get taskMoveToBoard => '移到“任务”';

  @override
  String taskMovedToBoard(String key) {
    return '$key 已移到“任务”';
  }

  @override
  String get taskEmptyTodo => '没有待办事项。可从待规划中移入，或新建一个。';

  @override
  String get taskEmptyProgress => '没有进行中的任务。';

  @override
  String get taskEmptyReview => '没有等待审核的任务。';

  @override
  String get taskEmptyDone => '还没有已完成的任务。';

  @override
  String get taskPeriodWeek => '本周';

  @override
  String get taskPeriodMonth => '本月';

  @override
  String get taskPeriodAll => '全部时间';

  @override
  String get taskPeriodTodayHint => '自零点起';

  @override
  String get taskPeriodWeekHint => '自周一起';

  @override
  String get taskPeriodMonthHint => '自 1 日起';

  @override
  String get taskPeriodAllHint => '自 Port 创建起';

  @override
  String get taskTimersMember => '成员';

  @override
  String get taskTimersEveryone => '所有人';

  @override
  String get taskTimersOnlyYours => '这里只显示您自己的时间';

  @override
  String get taskTimersTracked => '已记录时间';

  @override
  String get taskTimersRunning => '正在计时';

  @override
  String taskTimersRunningHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '个计时器运行中');
    return '$_temp0';
  }

  @override
  String get taskTimersNobody => '无人在计时';

  @override
  String taskTimersTasksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '个有计时的任务');
    return '$_temp0';
  }

  @override
  String get taskTimersPeople => '人员';

  @override
  String get taskTimersPeopleHint => '已记录时间';

  @override
  String get taskTimersEntries => '记录';

  @override
  String get taskTimersEntriesHint => '工作时段';

  @override
  String get taskTimersLive => '实时，每秒更新';

  @override
  String get taskTimersNoneRunning => '没有运行中的计时器。打开任务并点击“开始”即可计时。';

  @override
  String get taskTimersByMember => '按成员';

  @override
  String get taskTimersByTask => '按任务';

  @override
  String get taskTimersNothing => '此期间没有记录时间。';

  @override
  String get taskTimersLog => '时间日志';

  @override
  String get taskTimersLogHint => '每次开始和暂停，最新的在前';

  @override
  String get taskTimersLogEmpty => '尚未记录时间';

  @override
  String get taskTimersLogEmptyHint => '在看板上打开任务并点击“开始”，每个工作时段都会显示在这里。';

  @override
  String get taskTimersNow => '现在';

  @override
  String get commonHigh => '高';

  @override
  String get commonMedium => '中';

  @override
  String get commonLow => '低';

  @override
  String get taskLevelEasy => '简单';

  @override
  String get taskLevelNormal => '普通';

  @override
  String get taskLevelHard => '困难';

  @override
  String get taskTypeStory => '需求';

  @override
  String get commonTask => '任务';

  @override
  String get taskTypeBug => '缺陷';

  @override
  String get taskFilters => '筛选';

  @override
  String get taskViewTable => '表格';

  @override
  String get taskViewBoard => '看板';

  @override
  String get taskTimerRunning => '你的计时器正在运行';

  @override
  String get taskTimerLong => '你的计时器仍在运行——如果已停止工作，请暂停';

  @override
  String get taskTeamWorking => '团队正在工作';

  @override
  String get taskSortByPriority => '按优先级排序';

  @override
  String get taskSortConfirmTitle => '按优先级排序？';

  @override
  String get taskSortConfirmText => '此列表中的任务将按 高 → 中 → 低 排列。你手动设置的顺序会被替换——之后仍可再次拖动调整。';

  @override
  String get taskSort => '排序';

  @override
  String get taskSorted => '已按优先级排序';

  @override
  String taskSpentYears(String years) {
    return '$years 年';
  }

  @override
  String taskSpentMonths(String months) {
    return '$months 个月';
  }

  @override
  String taskSpentDays(String days) {
    return '$days 天';
  }

  @override
  String taskSpentSeconds(String seconds) {
    return '$seconds 秒';
  }

  @override
  String get taskByStatus => '按状态';

  @override
  String get taskByPriority => '按优先级';

  @override
  String get taskByPort => '按 Port';

  @override
  String get taskSelectHint => '选择一个任务以查看详情。';

  @override
  String get taskByPerson => '按人员';

  @override
  String taskPersonStat(String open, String percent) {
    return '$open 个未完成 · 已完成 $percent%';
  }

  @override
  String get taskBoardNoPorts => '看板显示你作为所有者或管理员的进行中的 Port。';

  @override
  String get taskAddImages => '添加图片';

  @override
  String taskImageNumber(String number) {
    return '图片 $number';
  }

  @override
  String taskImagesHint(String count) {
    return '最多 $count 张图片。';
  }

  @override
  String taskImagesLimit(String count) {
    return '每个任务最多可添加 $count 张图片。';
  }

  @override
  String taskCreatedImagesFailed(String key, String reason) {
    return '$key 已创建，但部分图片未能上传：$reason';
  }

  @override
  String taskSavedImagesFailed(String reason) {
    return '已保存，但部分图片未能更新：$reason';
  }

  @override
  String get taskImagesOnly => '只能附加图片，其他文件请上传到“文档”。';

  @override
  String get timerPanelPaused => '已暂停';

  @override
  String get timerPanelMyTasks => '我的任务';

  @override
  String get timerPanelNoTasks => '没有其他未完成的任务';

  @override
  String get timerPanelOpen => '打开任务';
}
