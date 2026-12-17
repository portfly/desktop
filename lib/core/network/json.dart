typedef Json = Map<String, Object?>;

extension JsonRead on Json {
  int integer(String key) => (this[key] as num?)?.toInt() ?? 0;
  int? integerOrNull(String key) => (this[key] as num?)?.toInt();
  double number(String key) => (this[key] as num?)?.toDouble() ?? 0;
  String string(String key) => this[key] as String? ?? '';
  String? stringOrNull(String key) => this[key] as String?;

  String? codeOrNull(String key) => switch (this[key]) {
    final String s when s.trim().isNotEmpty && s.trim() != '0' => s.trim(),
    final num n when n != 0 => n.toInt().toString(),
    _ => null,
  };
  bool flag(String key) => this[key] as bool? ?? false;
  DateTime? date(String key) => switch (this[key]) {
    final String s => DateTime.tryParse(s),
    _ => null,
  };
  Json? object(String key) => (this[key] as Map?)?.cast<String, Object?>();
  List<Json> objects(String key) => [for (final e in (this[key] as List?) ?? const []) (e as Map).cast<String, Object?>()];
}

class Page<T> {
  const Page({required this.items, required this.count, this.hasMore = false});

  /// DRF sahifasi: `next` — keyingi sahifa havolasi yoki null.
  factory Page.fromJson(Json json, T Function(Json) parse) =>
      Page(items: json.objects('results').map(parse).toList(), count: json.integer('count'), hasMore: json['next'] != null);

  final List<T> items;
  final int count;
  final bool hasMore;
}
