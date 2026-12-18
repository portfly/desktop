import 'dart:async';
import 'dart:convert';

import 'package:dbus/dbus.dart';

import 'vault.dart';

const _bus = 'org.freedesktop.secrets';
const _serviceInterface = 'org.freedesktop.Secret.Service';
const _itemInterface = 'org.freedesktop.Secret.Item';
const _promptInterface = 'org.freedesktop.Secret.Prompt';
const _root = DBusObjectPath.unchecked('/');

/// Linux Secret Service (GNOME Keyring, KWallet): sessiya login parol bilan shifrlangan keyring'da turadi.
/// Xizmat bo'lmasa (D-Bus yo'q, keyring o'rnatilmagan) — `fallback`.
class SecretServiceVault implements Vault {
  SecretServiceVault({required this.fallback, this.attributes = const {'application': vaultService, 'key': vaultAccount}});

  final Vault fallback;
  final Map<String, String> attributes;

  static const openTimeout = Duration(seconds: 5);

  @override
  Future<String?> read() async {
    final value = await _session((s) async {
      final items = await s.search(unlock: true);
      if (items.isEmpty) return null;
      return s.secret(items.first);
    });
    return value.available ? value.result ?? await fallback.read() : fallback.read();
  }

  @override
  Future<void> write(String? value) async {
    final done = await _session((s) async {
      if (value == null) {
        for (final item in await s.search(unlock: false)) {
          await s.delete(item);
        }
      } else {
        await s.store(value, attributes);
      }
      return null;
    });
    if (!done.available) return fallback.write(value);
    await fallback.write(null);
  }

  Future<({bool available, String? result})> _session(Future<String?> Function(_Session s) body) async {
    final DBusClient client;
    try {
      client = DBusClient.session();
    } on Object {
      return (available: false, result: null);
    }
    _Session? session;
    try {
      session = await _Session.open(client, attributes).timeout(openTimeout);
    } on DBusServiceUnknownException {
      await client.close();
      return (available: false, result: null);
    } on TimeoutException {
      await client.close();
      return (available: false, result: null);
    } on Object catch (e) {
      await client.close();
      if (_unavailable(e)) return (available: false, result: null);
      rethrow;
    }
    try {
      return (available: true, result: await body(session));
    } finally {
      await session.close();
      await client.close();
    }
  }

  static bool _unavailable(Object e) {
    final text = e.toString();
    return text.contains('ServiceUnknown') ||
        text.contains('NoReply') ||
        text.contains('No such file') ||
        text.contains('Connection refused') ||
        text.contains('DBUS_SESSION_BUS_ADDRESS');
  }
}

class _Session {
  _Session(this.client, this.service, this.path, this.attributes);

  final DBusClient client;
  final DBusRemoteObject service;
  final DBusObjectPath path;
  final Map<String, String> attributes;

  static Future<_Session> open(DBusClient client, Map<String, String> attributes) async {
    final service = DBusRemoteObject(client, name: _bus, path: DBusObjectPath('/org/freedesktop/secrets'));
    final reply = await service.callMethod(_serviceInterface, 'OpenSession', [
      const DBusString('plain'),
      const DBusVariant(DBusString('')),
    ], replySignature: DBusSignature('vo'));
    return _Session(client, service, reply.values[1].asObjectPath(), attributes);
  }

  DBusDict get _attributes =>
      DBusDict(DBusSignature('s'), DBusSignature('s'), {for (final e in attributes.entries) DBusString(e.key): DBusString(e.value)});

  Future<List<DBusObjectPath>> search({required bool unlock}) async {
    final reply = await service.callMethod(_serviceInterface, 'SearchItems', [_attributes], replySignature: DBusSignature('aoao'));
    final unlocked = reply.values[0].asObjectPathArray().toList();
    final locked = reply.values[1].asObjectPathArray().toList();
    if (locked.isEmpty || !unlock) return [...unlocked, ...locked];
    return [...unlocked, ...await _unlock(locked)];
  }

  Future<List<DBusObjectPath>> _unlock(List<DBusObjectPath> paths) async {
    final reply = await service.callMethod(_serviceInterface, 'Unlock', [
      DBusArray.objectPath(paths),
    ], replySignature: DBusSignature('aoo'));
    final unlocked = reply.values[0].asObjectPathArray().toList();
    final prompt = reply.values[1].asObjectPath();
    if (prompt == _root) return unlocked;
    final result = await _prompt(prompt);
    return result == null ? const [] : result.asObjectPathArray().toList();
  }

  Future<DBusValue?> _prompt(DBusObjectPath path) async {
    final prompt = DBusRemoteObject(client, name: _bus, path: path);
    final completed = DBusRemoteObjectSignalStream(object: prompt, interface: _promptInterface, name: 'Completed').first;
    await prompt.callMethod(_promptInterface, 'Prompt', [const DBusString('')], replySignature: DBusSignature(''));
    final signal = await completed;
    if (signal.values[0].asBoolean()) return null;
    return signal.values[1].asVariant();
  }

  Future<String?> secret(DBusObjectPath item) async {
    final object = DBusRemoteObject(client, name: _bus, path: item);
    final reply = await object.callMethod(_itemInterface, 'GetSecret', [path], replySignature: DBusSignature('(oayays)'));
    final bytes = reply.values[0].asStruct()[2].asByteArray().toList();
    return utf8.decode(bytes);
  }

  Future<void> delete(DBusObjectPath item) async {
    final object = DBusRemoteObject(client, name: _bus, path: item);
    final reply = await object.callMethod(_itemInterface, 'Delete', const [], replySignature: DBusSignature('o'));
    final prompt = reply.values[0].asObjectPath();
    if (prompt != _root) await _prompt(prompt);
  }

  Future<void> store(String value, Map<String, String> attributes) async {
    final collection = await _defaultCollection();
    final object = DBusRemoteObject(client, name: _bus, path: collection);
    final properties = DBusDict.stringVariant({
      'org.freedesktop.Secret.Item.Label': const DBusString('Portfly'),
      'org.freedesktop.Secret.Item.Attributes': _attributes,
    });
    final secret = DBusStruct([
      path,
      DBusArray.byte(const []),
      DBusArray.byte(utf8.encode(value)),
      const DBusString('text/plain; charset=utf8'),
    ]);
    final reply = await object.callMethod('org.freedesktop.Secret.Collection', 'CreateItem', [
      properties,
      secret,
      const DBusBoolean(true),
    ], replySignature: DBusSignature('oo'));
    final prompt = reply.values[1].asObjectPath();
    if (prompt != _root && await _prompt(prompt) == null) throw const VaultException('Keyring prompt dismissed');
  }

  Future<DBusObjectPath> _defaultCollection() async {
    final reply = await service.callMethod(_serviceInterface, 'ReadAlias', [
      const DBusString('default'),
    ], replySignature: DBusSignature('o'));
    var collection = reply.values[0].asObjectPath();
    if (collection == _root) {
      final created = await service.callMethod(_serviceInterface, 'CreateCollection', [
        DBusDict.stringVariant({'org.freedesktop.Secret.Collection.Label': const DBusString('Login')}),
        const DBusString('default'),
      ], replySignature: DBusSignature('oo'));
      collection = created.values[0].asObjectPath();
      final prompt = created.values[1].asObjectPath();
      if (collection == _root && prompt != _root) {
        final result = await _prompt(prompt);
        if (result == null) throw const VaultException('Keyring prompt dismissed');
        collection = result.asObjectPath();
      }
    }
    final unlocked = await _unlock([collection]);
    if (!unlocked.contains(collection)) throw const VaultException('Keyring is locked');
    return collection;
  }

  Future<void> close() async {
    try {
      await DBusRemoteObject(
        client,
        name: _bus,
        path: path,
      ).callMethod('org.freedesktop.Secret.Session', 'Close', const [], replySignature: DBusSignature(''));
    } on Object {
      return;
    }
  }
}
