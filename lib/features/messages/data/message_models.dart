import '../../../core/network/json.dart';
import '../../tasks/data/task_models.dart';

enum MessageKind { message, event }

class MentionedTask {
  const MentionedTask({required this.id, required this.key, required this.title, required this.group});

  factory MentionedTask.fromJson(Json json) =>
      MentionedTask(id: json.integer('id'), key: json.string('key'), title: json.string('title'), group: TaskGroup.parse(json.stringOrNull('group')));

  final int id;
  final String key;
  final String title;
  final TaskGroup group;
}

class MentionedDocument {
  const MentionedDocument({required this.id, required this.key, required this.name, required this.kind, required this.size, required this.extension});

  factory MentionedDocument.fromJson(Json json) => MentionedDocument(
    id: json.integer('id'),
    key: json.string('key'),
    name: json.string('name'),
    kind: json.string('kind'),
    size: json.integer('size'),
    extension: json.string('extension'),
  );

  final int id;
  final String key;
  final String name;
  final String kind;
  final int size;
  final String extension;

  bool get isImage => kind == 'image';
}

/// Javob berilgan xabarning qisqa ko'rinishi (server `reply`): asl xabar o'chsa null, `replyDeleted` true bo'ladi.
class MessageReply {
  const MessageReply({required this.id, required this.content, required this.hasImage, this.user});

  factory MessageReply.fromJson(Json json) => MessageReply(
    id: json.integer('id'),
    content: json.string('content'),
    hasImage: json.flag('has_image'),
    user: json.object('user') == null ? null : Person.fromJson(json.object('user')!),
  );

  factory MessageReply.of(Message message) => MessageReply(id: message.id, content: message.content, hasImage: message.imageUrl != null, user: message.user);

  final int id;
  final String content;
  final bool hasImage;
  final Person? user;

  bool isMine(int userId) => user != null && user!.id == userId;
}

class Message {
  const Message({
    required this.id,
    required this.portId,
    required this.kind,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.user,
    this.imageUrl,
    this.imageWidth,
    this.imageHeight,
    this.users = const [],
    this.tasks = const [],
    this.documents = const [],
    this.deletedAt,
    this.deleteUntil,
    this.reply,
    this.replyDeleted = false,
  });

  factory Message.fromJson(Json json) {
    final mentions = json.object('mentions') ?? const {};
    return Message(
      id: json.integer('id'),
      portId: json.integer('port'),
      kind: json.string('kind') == 'event' ? MessageKind.event : MessageKind.message,
      content: json.string('content'),
      createdAt: json.date('created_at') ?? DateTime.now(),
      updatedAt: json.date('updated_at') ?? json.date('created_at') ?? DateTime.now(),
      user: json.object('user') == null ? null : Person.fromJson(json.object('user')!),
      imageUrl: json.stringOrNull('image_url'),
      imageWidth: json.integerOrNull('image_width'),
      imageHeight: json.integerOrNull('image_height'),
      users: mentions.objects('users').map(Person.fromJson).toList(),
      tasks: mentions.objects('tasks').map(MentionedTask.fromJson).toList(),
      documents: mentions.objects('documents').map(MentionedDocument.fromJson).toList(),
      deletedAt: json.date('deleted_at'),
      deleteUntil: json.date('delete_until'),
      reply: json.object('reply') == null ? null : MessageReply.fromJson(json.object('reply')!),
      replyDeleted: json.flag('reply_deleted'),
    );
  }

  final int id;
  final int portId;
  final MessageKind kind;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Person? user;
  final String? imageUrl;
  final int? imageWidth;
  final int? imageHeight;
  final List<Person> users;
  final List<MentionedTask> tasks;
  final List<MentionedDocument> documents;
  final DateTime? deletedAt;
  final DateTime? deleteUntil;
  final MessageReply? reply;
  final bool replyDeleted;

  bool get isEvent => kind == MessageKind.event;
  bool get isDeleted => deletedAt != null;
  bool canDelete(int userId) => isMine(userId) && !isDeleted && deleteUntil != null && DateTime.now().isBefore(deleteUntil!);

  Message deleted() => Message(
    id: id,
    portId: portId,
    kind: kind,
    content: '',
    createdAt: createdAt,
    updatedAt: updatedAt,
    user: user,
    deletedAt: DateTime.now(),
  );

  Message withReplyDeleted() => Message(
    id: id,
    portId: portId,
    kind: kind,
    content: content,
    createdAt: createdAt,
    updatedAt: updatedAt,
    user: user,
    imageUrl: imageUrl,
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    users: users,
    tasks: tasks,
    documents: documents,
    deletedAt: deletedAt,
    deleteUntil: deleteUntil,
    replyDeleted: true,
  );
  bool get edited => !isEvent && updatedAt.difference(createdAt).inSeconds > 2;
  bool isMine(int userId) => user != null && user!.id == userId;
}

class ChatThread {
  const ChatThread({required this.port, this.last});

  final PortRef port;
  final Message? last;

  int get id => port.id;

  ChatThread withLast(Message? value) => ChatThread(port: port, last: value);
}

class MessagePage {
  const MessagePage({required this.items, required this.hasMore});

  final List<Message> items;
  final bool hasMore;
}

class MentionSource {
  const MentionSource({required this.key, required this.label, required this.isTask, this.kind = ''});

  final String key;
  final String label;
  final bool isTask;
  final String kind;
}
