import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfly_app/core/network/api_client.dart';
import 'package:portfly_app/features/messages/application/mentions.dart';
import 'package:portfly_app/features/messages/data/message_models.dart';
import 'package:portfly_app/features/messages/data/messages_api.dart';
import 'package:portfly_app/features/messages/presentation/chat_format.dart';
import 'package:portfly_app/features/messages/presentation/thread_list.dart';
import 'package:portfly_app/features/tasks/data/task_models.dart';

Map<String, Object?> userJson(int id, String username, String name) => {'id': id, 'username': username, 'full_name': name, 'photo': null, 'badges': <String>[]};

Map<String, Object?> messageJson(
  int id,
  String content, {
  int portId = 7,
  String kind = 'message',
  String? image,
  int user = 1,
  String? updated,
  Map<String, Object?>? mentions,
}) => {
  'id': id,
  'port': portId,
  'port_uid': 'abcdefghijk',
  'user': userJson(user, user == 1 ? 'ada' : 'bob', user == 1 ? 'Ada L' : 'Bob'),
  'kind': kind,
  'content': content,
  'image_url': image,
  'image_width': image == null ? null : 640,
  'image_height': image == null ? null : 480,
  'mentions': mentions ?? {'users': <Object>[], 'tasks': <Object>[], 'documents': <Object>[]},
  'created_at': '2026-11-04T10:00:00Z',
  'updated_at': updated ?? '2026-11-04T10:00:00Z',
};

http.Response json(Object body) => http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'});

void main() {
  test('private images resolve on the API host, media stays on the site', () {
    expect(absoluteUrl('/ports/messages/5/image/'), 'https://api.portfly.me/ports/messages/5/image/');
    expect(absoluteUrl('https://portfly.me/media/users/a.webp'), 'https://portfly.me/media/users/a.webp');
  });

  group('message model', () {
    test('parses mentions and image', () {
      final m = Message.fromJson(
        messageJson(
          1,
          'hi @bob see #ABC',
          image: '/ports/messages/1/image/',
          mentions: {
            'users': [userJson(2, 'bob', 'Bob')],
            'tasks': [
              {'id': 5, 'key': 'ABC', 'title': 'Do it', 'group': 'progress'},
            ],
            'documents': [
              {'id': 3, 'key': 'DOC', 'name': 'Spec', 'kind': 'pdf', 'size': 2048, 'extension': 'pdf'},
            ],
          },
        ),
      );
      expect(m.imageUrl, '/ports/messages/1/image/');
      expect(m.imageWidth, 640);
      expect(m.users.single.username, 'bob');
      expect(m.tasks.single.group, TaskGroup.progress);
      expect(m.documents.single.extension, 'pdf');
      expect(m.isMine(1), isTrue);
      expect(m.isMine(2), isFalse);
    });

    test('event kind and edited flag', () {
      expect(Message.fromJson(messageJson(1, 'started #ABC', kind: 'event')).isEvent, isTrue);
      expect(Message.fromJson(messageJson(1, 'x')).edited, isFalse);
      expect(Message.fromJson(messageJson(1, 'x', updated: '2026-11-04T10:05:00Z')).edited, isTrue);
      expect(Message.fromJson(messageJson(1, 'x', kind: 'event', updated: '2026-11-04T10:05:00Z')).edited, isFalse);
    });

    test('parses a reply and marks it deleted', () {
      final m = Message.fromJson({
        ...messageJson(2, 'yes'),
        'reply': {'id': 1, 'user': userJson(2, 'bob', 'Bob'), 'content': 'ok?', 'has_image': true},
        'reply_deleted': false,
      });
      expect(m.reply!.id, 1);
      expect(m.reply!.hasImage, isTrue);
      expect(m.reply!.isMine(2), isTrue);
      final gone = m.withReplyDeleted();
      expect(gone.reply, isNull);
      expect(gone.replyDeleted, isTrue);
      expect(gone.content, 'yes');
      expect(Message.fromJson(messageJson(3, 'x')).reply, isNull);
    });

    test('a deleted author is allowed', () {
      final m = Message.fromJson({...messageJson(1, 'x'), 'user': null});
      expect(m.user, isNull);
      expect(m.isMine(1), isFalse);
    });
  });

  group('mentions', () {
    final message = Message.fromJson(
      messageJson(
        1,
        'ping @Bob and #ABC, read #DOC. Nobody @ghost #ZZZ a@b.com',
        mentions: {
          'users': [userJson(2, 'bob', 'Bob')],
          'tasks': [
            {'id': 5, 'key': 'ABC', 'title': 'Do it', 'group': 'todo'},
          ],
          'documents': [
            {'id': 3, 'key': 'DOC', 'name': 'Spec', 'kind': 'doc', 'size': 10, 'extension': 'md'},
          ],
        },
      ),
    );

    test('splits text into user, task and document parts', () {
      final parts = splitMessage(message);
      expect(parts.map((p) => p.kind), [PartKind.text, PartKind.user, PartKind.text, PartKind.task, PartKind.text, PartKind.doc, PartKind.text]);
      expect(parts[1].text, '@Bob');
      expect(parts[1].user!.id, 2);
      expect(parts[3].text, '#ABC Do it');
      expect(parts[3].task!.id, 5);
      expect(parts[5].text, 'Spec');
      expect(parts.last.text, '. Nobody @ghost #ZZZ a@b.com');
      expect(parts.map((p) => p.text).join().contains('@ghost'), isTrue);
    });

    test('compact documents keep the key', () {
      final parts = splitMessage(message, compact: true);
      expect(parts.firstWhere((p) => p.kind == PartKind.doc).text, '#DOC');
    });

    test('plain text stays one part', () {
      final parts = splitMessage(Message.fromJson(messageJson(1, 'just text')));
      expect(parts.length, 1);
      expect(parts.single.kind, PartKind.text);
    });

    test('detects what is being typed', () {
      expect(typingAt('hello @bo', 9)?.trigger, '@');
      expect(typingAt('hello @bo', 9)?.query, 'bo');
      expect(typingAt('hello @bo', 9)?.start, 6);
      expect(typingAt('see #A', 6)?.trigger, '#');
      expect(typingAt('mail a@b', 8), isNull);
      expect(typingAt('hello @bo there', 15), isNull);
      expect(typingAt('@', 1)?.query, '');
      expect(typingAt('hello @bo', 3), isNull);
    });

    test('applies a suggestion in the middle of the text', () {
      final q = typingAt('hi @bo and more', 6)!;
      final r = applyMention('hi @bo and more', q, '@bob');
      expect(r.text, 'hi @bob  and more');
      expect(r.caret, 8);
    });

    test('filters options by prefix first, then substring', () {
      const pool = [
        MentionOption(insert: '@robert', label: 'Robert', hint: '@robert', search: 'robert robert smith'),
        MentionOption(insert: '@bob', label: 'Bob', hint: '@bob', search: 'bob bob jones'),
        MentionOption(insert: '@ann', label: 'Ann', hint: '@ann', search: 'ann bobby fan'),
      ];
      expect(filterOptions(pool, 'bo').map((o) => o.insert), ['@bob', '@ann']);
      expect(filterOptions(pool, '').length, 3);
      expect(filterOptions(pool, 'zzz'), isEmpty);
      expect(filterOptions(pool, '', limit: 2).length, 2);
    });
  });

  group('threads', () {
    ChatThread thread(int id, String name, {String status = 'track', Message? last}) =>
        ChatThread(port: PortRef.fromJson({'id': id, 'uid': 'u$id', 'name': name, 'status': status, 'role': 'owner', 'team': []}), last: last);

    test('open ports come first, newest activity first, completed last', () {
      final older = Message.fromJson({...messageJson(1, 'a'), 'created_at': '2026-11-01T10:00:00Z'});
      final newer = Message.fromJson({...messageJson(2, 'b'), 'created_at': '2026-11-03T10:00:00Z'});
      final sorted = sortThreads([
        thread(1, 'Old', last: older),
        thread(2, 'Closed', status: 'done', last: newer),
        thread(3, 'New', last: newer),
        thread(4, 'Quiet'),
      ]);
      expect(sorted.map((t) => t.id), [3, 1, 4, 2]);
    });

    test('search looks at name, members and last message', () {
      final withMember = ChatThread(
        port: PortRef.fromJson({
          'id': 1,
          'uid': 'u',
          'name': 'Alpha',
          'status': 'track',
          'role': 'owner',
          'team': [
            {'user': userJson(2, 'bob', 'Bob Marley'), 'title': '', 'role': 'member'},
          ],
        }),
        last: Message.fromJson(messageJson(1, 'deploy tonight')),
      );
      final other = thread(2, 'Beta');
      expect(filterThreads([withMember, other], 'alp').length, 1);
      expect(filterThreads([withMember, other], 'marley').single.id, 1);
      expect(filterThreads([withMember, other], 'deploy').single.id, 1);
      expect(filterThreads([withMember, other], '  ').length, 2);
    });
  });

  group('api', () {
    test('unread counts are keyed by port id', () {
      expect(
        MessagesApi.parseUnread({
          'unread': 5,
          'ports': {'3': 2, '9': 3},
        }),
        {3: 2, 9: 3},
      );
      expect(MessagesApi.parseUnread({'unread': 0, 'ports': <String, Object?>{}}), isEmpty);
    });

    test('pages request newest first and report more', () async {
      late Uri seen;
      final api = MessagesApi(
        ApiClient(
          baseUrl: 'http://x',
          client: MockClient((r) async {
            seen = r.url;
            return json({
              'count': 60,
              'next': 'http://x/ports/messages/?page=2',
              'previous': null,
              'results': [messageJson(2, 'b'), messageJson(1, 'a')],
            });
          }),
        ),
      );
      final page = await api.page(7, 1);
      expect(seen.path, '/ports/messages/');
      expect(seen.queryParameters['port'], '7');
      expect(seen.queryParameters['ordering'], '-created_at');
      expect(page.hasMore, isTrue);
      expect(page.items.map((m) => m.id), [2, 1]);
    });

    test('send, edit, delete and mark read use the right routes', () async {
      final calls = <String>[];
      final api = MessagesApi(
        ApiClient(
          baseUrl: 'http://x',
          client: MockClient((r) async {
            calls.add('${r.method} ${r.url.path} ${r.body}');
            if (r.url.path == '/ports/messages/read/') return json({'unread': 0, 'ports': <String, Object?>{}});
            if (r.method == 'DELETE') return http.Response('', 204);
            return json(messageJson(4, 'hello'));
          }),
        ),
      );
      await api.send(7, 'hello');
      await api.send(7, 'yes', replyTo: 3);
      await api.edit(4, 'hello!');
      await api.delete(4);
      final unread = await api.markRead(7);
      expect(calls[0], 'POST /ports/messages/ {"port":7,"content":"hello"}');
      expect(calls[1], 'POST /ports/messages/ {"port":7,"content":"yes","reply_to":3}');
      expect(calls[2], 'PATCH /ports/messages/4/ {"content":"hello!"}');
      expect(calls[3], startsWith('DELETE /ports/messages/4/'));
      expect(calls[4], 'POST /ports/messages/read/ {"port":7}');
      expect(unread, isEmpty);
    });
  });
}
