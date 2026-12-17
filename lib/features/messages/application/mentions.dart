import '../../tasks/data/task_models.dart';
import '../data/message_models.dart';

final _mention = RegExp(r'(?<![\w@])@([A-Za-z0-9_]{1,100})|(?<![\w#])#([A-Z]{3})(?!\w)');
final _typing = RegExp(r'(?:^|[^\w@#])([@#])(\w{0,100})$');

enum PartKind { text, user, task, doc }

class MessagePart {
  const MessagePart.text(this.text) : kind = PartKind.text, user = null, task = null, doc = null;

  const MessagePart.user(this.text, this.user) : kind = PartKind.user, task = null, doc = null;

  const MessagePart.task(this.text, this.task) : kind = PartKind.task, user = null, doc = null;

  const MessagePart.doc(this.text, this.doc) : kind = PartKind.doc, user = null, task = null;

  final PartKind kind;
  final String text;
  final Person? user;
  final MentionedTask? task;
  final MentionedDocument? doc;
}

List<MessagePart> splitMessage(Message message, {bool compact = false}) {
  final content = message.content;
  final parts = <MessagePart>[];
  var last = 0;
  for (final match in _mention.allMatches(content)) {
    final text = match.group(0)!;
    final username = match.group(1);
    final key = match.group(2);
    MessagePart? part;
    if (username != null) {
      for (final u in message.users) {
        if (u.username == username.toLowerCase()) part = MessagePart.user(text, u);
      }
    } else if (key != null) {
      final task = message.tasks.where((t) => t.key == key).firstOrNull;
      final doc = message.documents.where((d) => d.key == key).firstOrNull;
      if (task != null) {
        part = MessagePart.task('$text ${task.title}', task);
      } else if (doc != null) {
        part = MessagePart.doc(compact ? text : doc.name, doc);
      }
    }
    if (part == null) continue;
    if (match.start > last) parts.add(MessagePart.text(content.substring(last, match.start)));
    parts.add(part);
    last = match.end;
  }
  if (last < content.length) parts.add(MessagePart.text(content.substring(last)));
  return parts;
}

class MentionQuery {
  const MentionQuery({required this.trigger, required this.query, required this.start});

  final String trigger;
  final String query;
  final int start;

  int get end => start + 1 + query.length;
}

MentionQuery? typingAt(String text, int caret) {
  final at = caret.clamp(0, text.length);
  final match = _typing.firstMatch(text.substring(0, at));
  if (match == null) return null;
  final trigger = match.group(1)!;
  final query = match.group(2)!;
  return MentionQuery(trigger: trigger, query: query, start: at - query.length - 1);
}

({String text, int caret}) applyMention(String text, MentionQuery query, String insert) {
  final replacement = '$insert ';
  final next = text.substring(0, query.start) + replacement + text.substring(query.end.clamp(0, text.length));
  return (text: next, caret: query.start + replacement.length);
}

class MentionOption {
  const MentionOption({required this.insert, required this.label, required this.hint, required this.search, this.person, this.isTask = false, this.kind = ''});

  final String insert;
  final String label;
  final String hint;
  final String search;
  final Person? person;
  final bool isTask;
  final String kind;
}

List<MentionOption> filterOptions(List<MentionOption> pool, String query, {int limit = 8}) {
  final q = query.toLowerCase();
  final starts = [
    for (final o in pool)
      if (o.insert.substring(1).toLowerCase().startsWith(q)) o,
  ];
  final rest = [
    for (final o in pool)
      if (!starts.contains(o) && o.search.contains(q)) o,
  ];
  return [...starts, ...rest].take(limit).toList();
}
