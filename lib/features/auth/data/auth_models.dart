import '../../../core/network/json.dart';

class Account {
  const Account(this.json);

  final Json json;

  int get id => json.integer('id');
  String get username => json.string('username');
  DateTime? get usernameChangeAt => json.date('username_change_at');
  String get firstName => json.string('first_name');
  String get lastName => json.string('last_name');
  String get fullName => json.string('full_name');
  String get displayName => fullName.isEmpty ? username : fullName;
  String? get photo => json.stringOrNull('photo');
  String get language => json.string('language');
  bool get phoneVerified => json.flag('phone_verified');
  bool get isPremium => json.flag('is_premium');
  bool get isVerified => json.flag('is_verified');
  bool get hasTelegram => json.flag('has_telegram');

  Account withLanguage(String code) => Account({...json, 'language': code});
}

class AuthStep {
  const AuthStep({required this.done, this.methods = const []});

  factory AuthStep.fromJson(Json json) =>
      AuthStep(done: json.string('step') == 'done', methods: [for (final m in (json['methods'] as List?) ?? const []) '$m']);

  final bool done;

  final List<String> methods;
}
