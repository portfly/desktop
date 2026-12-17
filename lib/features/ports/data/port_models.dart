import '../../../core/network/json.dart';
import '../../tasks/data/task_models.dart';

extension _Money on Json {
  String? moneyOrNull(String key) => switch (this[key]) {
    final String s => s,
    final num n => n.toString(),
    _ => null,
  };

  String money(String key) => moneyOrNull(key) ?? '';
}

class PortUser {
  const PortUser(this.json);

  final Json json;

  int get id => json.integer('id');
  String get username => json.string('username');
  String get fullName => json.string('full_name');
  String get name => fullName.isEmpty ? username : fullName;
  String? get photo => json.stringOrNull('photo');
  bool get verified => ((json['badges'] as List?) ?? const []).contains('verified');
}

class TaskStats {
  const TaskStats(this.json);

  final Json json;

  int get todo => json.integer('todo');
  int get progress => json.integer('progress');
  int get review => json.integer('review');
  int get done => json.integer('done');
  int get backlog => json.integer('backlog');
  int get effortTotal => json.integer('effort_total');
  int get effortDone => json.integer('effort_done');
  int get open => todo + progress + review;
  int get percent => effortTotal == 0 ? 0 : (effortDone * 100 / effortTotal).round();
}

class PortTeamEntry {
  const PortTeamEntry(this.json);

  final Json json;

  PortUser get user => PortUser(json.object('user') ?? const {});
  String get title => json.string('title');
  String get role => json.string('role');
}

class PortTag {
  const PortTag(this.json);

  final Json json;

  int get id => json.integer('id');
  String get name => json.string('name');
}

class Port {
  const Port(this.json);

  final Json json;

  int get id => json.integer('id');
  String get uid => json.string('uid');
  String get name => json.string('name');
  String get desc => json.string('desc');
  PortUser? get owner => json.object('owner') == null ? null : PortUser(json.object('owner')!);
  String? get role => json.stringOrNull('role');
  int? get membership => json.integerOrNull('membership');
  bool get isAdmin => json.flag('is_admin');
  String get status => json.string('status');
  String? get deadline => json.stringOrNull('deadline');
  DateTime? get deadlineDate => json.date('deadline');
  String? get budget => json.moneyOrNull('budget');
  String get currency => json.string('currency');
  bool get paymentVerified => json.flag('payment_verified');
  String? get paidAmount => json.moneyOrNull('paid_amount');
  List<String> get roles => [for (final r in (json['roles'] as List?) ?? const []) '$r'];
  List<PortTag> get professions => json.objects('professions').map(PortTag.new).toList();
  List<PortTag> get skills => json.objects('skills').map(PortTag.new).toList();
  bool get isHiring => json.flag('is_hiring');
  String get visibility => json.string('visibility');
  int get membersCount => json.integer('members_count');
  int get tasksCount => json.integer('tasks_count');
  TaskStats get stats => TaskStats(json.object('task_stats') ?? const {});
  List<PortTeamEntry> get team => json.objects('team').map(PortTeamEntry.new).toList();
  DateTime? get createdAt => json.date('created_at');
  DateTime? get updatedAt => json.date('updated_at');

  bool get isOwner => role == 'owner';
  bool get isTeam => isOwner || role == 'accepted';
  bool get isVisitor => !isTeam;
  bool get canManage => isOwner || isAdmin;
  bool get isClosed => status == 'done';
  bool get isPaid => budget != null;
}

class PortOfferPending {
  const PortOfferPending(this.json);

  final Json json;

  int get id => json.integer('id');
  String get amount => json.money('amount');
  String get note => json.string('note');
}

class PortMember {
  const PortMember(this.json);

  final Json json;

  int get id => json.integer('id');
  int get portId => json.integer('port');
  String get portUid => json.string('port_uid');
  String get portName => json.string('port_name');
  PortUser get user => PortUser(json.object('user') ?? const {});
  String get status => json.string('status');
  bool get isAdmin => json.flag('is_admin');
  String get title => json.string('title');
  String get note => json.string('note');
  String get currency => json.string('currency');
  String? get bid => json.moneyOrNull('bid');
  int? get days => json.integerOrNull('days');
  String? get amount => json.moneyOrNull('amount');
  PortOfferPending? get offer => json.object('offer') == null ? null : PortOfferPending(json.object('offer')!);
  DateTime? get createdAt => json.date('created_at');
}

class PortOffer {
  const PortOffer(this.json);

  final Json json;

  int get id => json.integer('id');
  String get amount => json.money('amount');
  String get note => json.string('note');
  String get status => json.string('status');
  DateTime? get respondedAt => json.date('responded_at');
  DateTime? get createdAt => json.date('created_at');
}

class HiringInfo {
  const HiringInfo(this.json);

  final Json json;

  PortMember get member => PortMember(json.object('member') ?? const {});
  Json get port => json.object('port') ?? const {};
  String get portUid => port.string('uid');
  String get portName => port.string('name');
  String? get budget => port.moneyOrNull('budget');
  String get currency => port.string('currency');
  bool get paymentVerified => port.flag('payment_verified');
  PortUser? get owner => json.object('owner') == null ? null : PortUser(json.object('owner')!);
  String get side => json.string('side');
  bool get isOwnerSide => side == 'owner';
  bool get isOpen => json.flag('is_open');
  String? get available => json.moneyOrNull('available');
}

class PortDocument {
  const PortDocument(this.json);

  final Json json;

  int get id => json.integer('id');
  String get key => json.string('key');
  String get name => json.string('name');
  String get kind => json.string('kind');
  int get size => json.integer('size');
  String get extension => json.string('extension');
  String get url => json.string('url');
  PortUser? get user => json.object('user') == null ? null : PortUser(json.object('user')!);
  DateTime? get createdAt => json.date('created_at');
}

class PayoutPlan {
  const PayoutPlan(this.json);

  final Json json;

  int get member => json.integer('member');
  PortUser get user => PortUser(json.object('user') ?? const {});
  String get title => json.string('title');
  String get amount => json.money('amount');
  String get fee => json.money('fee');
  String get net => json.money('net');
}

class ClosePlan {
  const ClosePlan(this.json);

  final Json json;

  String get paid => json.money('paid');
  String get currency => json.string('currency');
  int get feePercent => json.integer('fee_percent');
  String get feeTotal => json.money('fee_total');
  String get refund => json.money('refund');
  List<PayoutPlan> get payouts => json.objects('payouts').map(PayoutPlan.new).toList();
}

class PortTransfer {
  const PortTransfer(this.json);

  final Json json;

  int get id => json.integer('id');
  PortUser get recipient => PortUser(json.object('recipient') ?? const {});
  String get kind => json.string('kind');
  String get amount => json.money('amount');
  String get fee => json.money('fee');
  String get net => json.money('net');
  String get currency => json.string('currency');
}

class PortPayment {
  const PortPayment(this.json);

  final Json json;

  int get id => json.integer('id');
  String get amount => json.money('amount');
  String get currency => json.string('currency');
  String get status => json.string('status');
  DateTime? get paidAt => json.date('paid_at');
  DateTime? get createdAt => json.date('created_at');
}

class PortTaskBrief {
  const PortTaskBrief(this.json);

  final Json json;

  String get type => json.string('type');
  String get group => json.string('group');
  String get level => json.string('level');
  bool get isDone => group == 'done';
  int get weight => switch (level) {
    'easy' => 1,
    'hard' => 3,
    _ => 2,
  };
  List<int> get assigneeIds => [for (final a in json.objects('assignees')) a.integer('id')];
}

class PublicTask {
  const PublicTask(this.json);

  final Json json;

  String get key => json.string('key');
  String get title => json.string('title');
  String get desc => json.string('desc');
  TaskType get type => TaskType.parse(json.stringOrNull('type'));
  TaskGroup get group => TaskGroup.parse(json.stringOrNull('group'));
  TaskPriority get priority => TaskPriority.parse(json.stringOrNull('priority'));
  TaskLevel get level => TaskLevel.parse(json.stringOrNull('level'));
}
