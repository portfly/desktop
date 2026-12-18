import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:portfly/core/platform/data_folder.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('portfly_data_folder_'));
  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  File write(String relative, String content) {
    final file = File(path.join(root.path, relative));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
    return file;
  }

  String read(String relative) => File(path.join(root.path, relative)).readAsStringSync();

  group('moveDataFolder', () {
    test('renames the old folder when the new one is missing and removes the empty parent', () async {
      write('me.portfly/Portfly/shared_preferences.json', '{"flutter.a":1}');
      write('me.portfly/Portfly/cache/image.bin', 'image');
      final old = Directory(path.join(root.path, 'me.portfly', 'Portfly'));
      final folder = Directory(path.join(root.path, 'Portfly'));

      await moveDataFolder(old, folder);

      expect(old.existsSync(), isFalse);
      expect(Directory(path.join(root.path, 'me.portfly')).existsSync(), isFalse);
      expect(read('Portfly/shared_preferences.json'), '{"flutter.a":1}');
      expect(read('Portfly/cache/image.bin'), 'image');
    });

    test('creates the missing parent of the new folder', () async {
      write('me.portfly/Portfly/a.txt', 'a');
      final old = Directory(path.join(root.path, 'me.portfly', 'Portfly'));
      final folder = Directory(path.join(root.path, 'nested', 'Portfly'));

      await moveDataFolder(old, folder);

      expect(read('nested/Portfly/a.txt'), 'a');
      expect(old.existsSync(), isFalse);
    });

    test('keeps a parent that still has other files', () async {
      write('me.portfly/Portfly/a.txt', 'a');
      write('me.portfly/other.txt', 'other');
      final old = Directory(path.join(root.path, 'me.portfly', 'Portfly'));
      final folder = Directory(path.join(root.path, 'Portfly'));

      await moveDataFolder(old, folder);

      expect(old.existsSync(), isFalse);
      expect(read('me.portfly/other.txt'), 'other');
      expect(read('Portfly/a.txt'), 'a');
    });

    test('merges into an existing folder without overwriting and deletes the old one', () async {
      write('me.portfly/Portfly/shared_preferences.json', 'old prefs');
      write('me.portfly/Portfly/only_old.txt', 'only old');
      write('me.portfly/Portfly/sub/deep.txt', 'deep');
      write('me.portfly/Portfly/sub/both.txt', 'old both');
      write('Portfly/shared_preferences.json', 'new prefs');
      write('Portfly/sub/both.txt', 'new both');
      write('Portfly/only_new.txt', 'only new');
      final old = Directory(path.join(root.path, 'me.portfly', 'Portfly'));
      final folder = Directory(path.join(root.path, 'Portfly'));

      await moveDataFolder(old, folder);

      expect(read('Portfly/shared_preferences.json'), 'new prefs');
      expect(read('Portfly/sub/both.txt'), 'new both');
      expect(read('Portfly/only_new.txt'), 'only new');
      expect(read('Portfly/only_old.txt'), 'only old');
      expect(read('Portfly/sub/deep.txt'), 'deep');
      expect(old.existsSync(), isFalse);
      expect(Directory(path.join(root.path, 'me.portfly')).existsSync(), isFalse);
    });

    test('copies empty folders from the old folder when merging', () async {
      Directory(path.join(root.path, 'me.portfly', 'Portfly', 'empty')).createSync(recursive: true);
      write('Portfly/a.txt', 'a');
      final old = Directory(path.join(root.path, 'me.portfly', 'Portfly'));
      final folder = Directory(path.join(root.path, 'Portfly'));

      await moveDataFolder(old, folder);

      expect(Directory(path.join(root.path, 'Portfly', 'empty')).existsSync(), isTrue);
      expect(old.existsSync(), isFalse);
    });

    test('does nothing when the old folder is missing', () async {
      write('Portfly/a.txt', 'a');
      final old = Directory(path.join(root.path, 'me.portfly', 'Portfly'));
      final folder = Directory(path.join(root.path, 'Portfly'));

      await moveDataFolder(old, folder);

      expect(read('Portfly/a.txt'), 'a');
      expect(root.listSync().map((e) => path.basename(e.path)), ['Portfly']);
    });

    test('does nothing when neither folder exists', () async {
      await moveDataFolder(Directory(path.join(root.path, 'me.portfly', 'Portfly')), Directory(path.join(root.path, 'Portfly')));

      expect(root.listSync(), isEmpty);
    });
  });

  group('FilePreferencesStore', () {
    late File file;

    setUp(() => file = File(path.join(root.path, 'Portfly', 'shared_preferences.json')));

    test('saves every value type and reads it back from a fresh instance', () async {
      final store = FilePreferencesStore(file);
      expect(await store.setValue('String', 'flutter.name', 'Portfly'), isTrue);
      expect(await store.setValue('Bool', 'flutter.dark', true), isTrue);
      expect(await store.setValue('Int', 'flutter.count', 7), isTrue);
      expect(await store.setValue('Double', 'flutter.scale', 1.5), isTrue);
      expect(await store.setValue('StringList', 'flutter.tabs', <String>['a', 'b']), isTrue);

      expect(file.existsSync(), isTrue);
      expect(await store.getAll(), {
        'flutter.name': 'Portfly',
        'flutter.dark': true,
        'flutter.count': 7,
        'flutter.scale': 1.5,
        'flutter.tabs': ['a', 'b'],
      });

      final fresh = FilePreferencesStore(file);
      final values = await fresh.getAll();
      expect(values, {
        'flutter.name': 'Portfly',
        'flutter.dark': true,
        'flutter.count': 7,
        'flutter.scale': 1.5,
        'flutter.tabs': ['a', 'b'],
      });
      expect(values['flutter.tabs'], isA<List<String>>());
      expect(values['flutter.count'], isA<int>());
      expect(values['flutter.scale'], isA<double>());
    });

    test('writes the same plain JSON map as shared_preferences_windows', () async {
      final store = FilePreferencesStore(file);
      await store.setValue('String', 'flutter.name', 'Portfly');
      await store.setValue('StringList', 'flutter.tabs', <String>['a']);

      expect(jsonDecode(file.readAsStringSync()), {
        'flutter.name': 'Portfly',
        'flutter.tabs': ['a'],
      });
    });

    test('getAll returns only flutter. keys', () async {
      final store = FilePreferencesStore(file);
      await store.setValue('String', 'flutter.name', 'Portfly');
      await store.setValue('String', 'other.name', 'Other');

      expect(await store.getAll(), {'flutter.name': 'Portfly'});
      expect(await store.getAllWithPrefix('other.'), {'other.name': 'Other'});
      expect(await store.getAllWithPrefix(''), {'flutter.name': 'Portfly', 'other.name': 'Other'});
    });

    test('getAllWithParameters respects the allow list', () async {
      final store = FilePreferencesStore(file);
      await store.setValue('String', 'flutter.a', 'a');
      await store.setValue('String', 'flutter.b', 'b');

      final values = await store.getAllWithParameters(GetAllParameters(filter: PreferencesFilter(prefix: 'flutter.', allowList: {'flutter.b'})));

      expect(values, {'flutter.b': 'b'});
    });

    test('remove deletes one key and persists it', () async {
      final store = FilePreferencesStore(file);
      await store.setValue('String', 'flutter.a', 'a');
      await store.setValue('String', 'flutter.b', 'b');

      expect(await store.remove('flutter.a'), isTrue);

      expect(await store.getAll(), {'flutter.b': 'b'});
      expect(await FilePreferencesStore(file).getAll(), {'flutter.b': 'b'});
    });

    test('clear removes only flutter. keys and persists it', () async {
      final store = FilePreferencesStore(file);
      await store.setValue('String', 'flutter.a', 'a');
      await store.setValue('String', 'other.b', 'b');

      expect(await store.clear(), isTrue);

      expect(await store.getAll(), isEmpty);
      expect(await FilePreferencesStore(file).getAllWithPrefix(''), {'other.b': 'b'});
    });

    test('clearWithPrefix and clearWithParameters remove the matching keys', () async {
      final store = FilePreferencesStore(file);
      await store.setValue('String', 'flutter.a', 'a');
      await store.setValue('String', 'flutter.b', 'b');
      await store.setValue('String', 'other.c', 'c');

      expect(await store.clearWithParameters(ClearParameters(filter: PreferencesFilter(prefix: 'flutter.', allowList: {'flutter.a'}))), isTrue);
      expect(await store.getAllWithPrefix(''), {'flutter.b': 'b', 'other.c': 'c'});

      expect(await store.clearWithPrefix('other.'), isTrue);
      expect(await FilePreferencesStore(file).getAllWithPrefix(''), {'flutter.b': 'b'});
    });

    test('reads a file written by shared_preferences_windows', () async {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(jsonEncode({
        'flutter.token': 'abc',
        'flutter.dark': false,
        'flutter.count': 3,
        'flutter.scale': 2.25,
        'flutter.recent': ['x', 'y'],
        'flutter.gone': null,
      }));

      final values = await FilePreferencesStore(file).getAll();

      expect(values, {
        'flutter.token': 'abc',
        'flutter.dark': false,
        'flutter.count': 3,
        'flutter.scale': 2.25,
        'flutter.recent': ['x', 'y'],
      });
      expect(values['flutter.recent'], isA<List<String>>());
    });

    test('a missing file reads as empty', () async {
      expect(await FilePreferencesStore(file).getAll(), isEmpty);
      expect(file.existsSync(), isFalse);
    });

    test('a corrupt file reads as empty and can be written again', () async {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync('{"flutter.a": ');
      final store = FilePreferencesStore(file);

      expect(await store.getAll(), isEmpty);

      expect(await store.setValue('String', 'flutter.a', 'a'), isTrue);
      expect(await FilePreferencesStore(file).getAll(), {'flutter.a': 'a'});
    });

    test('a JSON file that is not a map reads as empty', () async {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync('[1, 2, 3]');

      expect(await FilePreferencesStore(file).getAll(), isEmpty);
    });
  });

  test('useWindowsDataFolder does nothing off Windows', () async {
    final before = SharedPreferencesStorePlatform.instance;

    await useWindowsDataFolder();

    expect(SharedPreferencesStorePlatform.instance, same(before));
  });
}
