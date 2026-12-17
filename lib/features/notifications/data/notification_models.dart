import '../../../core/network/json.dart';

class NotificationActor {
  const NotificationActor({required this.name, this.photo});

  factory NotificationActor.fromJson(Json json) {
    final full = json.string('full_name');
    return NotificationActor(name: full.isEmpty ? json.string('username') : full, photo: json.stringOrNull('photo'));
  }

  final String name;
  final String? photo;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.url,
    required this.isRead,
    required this.createdAt,
    this.actor,
  });

  factory AppNotification.fromJson(Json json) {
    final actor = json.object('actor');
    return AppNotification(
      id: json.integer('id'),
      kind: json.string('kind'),
      title: json.string('title'),
      body: json.string('body'),
      url: json.string('url'),
      actor: actor == null ? null : NotificationActor.fromJson(actor),
      isRead: json.flag('is_read'),
      createdAt: json.date('created_at') ?? DateTime.now(),
    );
  }

  final int id;
  final String kind;
  final String title;
  final String body;
  final String url;
  final NotificationActor? actor;
  final bool isRead;
  final DateTime createdAt;

  AppNotification withRead(bool value) =>
      AppNotification(id: id, kind: kind, title: title, body: body, url: url, actor: actor, isRead: value, createdAt: createdAt);
}
