import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dbus/dbus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'system_tray.dart';

const _watcher = 'org.kde.StatusNotifierWatcher';
const _itemInterface = 'org.kde.StatusNotifierItem';
const _menuInterface = 'com.canonical.dbusmenu';
const _propertiesInterface = 'org.freedesktop.DBus.Properties';
const _appId = 'me.portfly.app';
const _symbolicIcon = '$_appId-symbolic';
const _symbolicUnreadIcon = '$_appId-unread-symbolic';
const _symbolicDir = 'icons/hicolor/symbolic/apps';
const _iconSizes = [22, 32, 48, 64];
const _openId = 1;
const _separatorId = 2;
const _quitId = 3;
final _watcherPath = DBusObjectPath('/StatusNotifierWatcher');
final _itemPath = DBusObjectPath('/StatusNotifierItem');
final _menuPath = DBusObjectPath('/MenuBar');
final _pixmapSignature = DBusSignature('(iiay)');

/// Linux'dagi belgi: StatusNotifierItem va dbusmenu, D-Bus orqali — qo'shimcha tizim kutubxonasi kerak emas.
/// Telegram kabi bir rangli: .deb o'rnatgan symbolic ikonni panel o'z rangiga bo'yaydi, bo'lmasa oq yoki qora rasm beriladi.
class LinuxTray with WidgetsBindingObserver implements SystemTray {
  LinuxTray({DBusClient? client, bool? symbolic, Brightness Function()? brightness, Map<String, String>? environment})
    : _injected = client,
      _symbolicOverride = symbolic,
      _brightness = brightness ?? (() => WidgetsBinding.instance.platformDispatcher.platformBrightness),
      _environment = environment ?? Platform.environment;

  final DBusClient? _injected;
  final bool? _symbolicOverride;
  final Brightness Function() _brightness;
  final Map<String, String> _environment;
  late final bool _symbolic = _symbolicOverride ?? _hasSymbolicIcon();
  bool _unread = false;
  final _available = ValueNotifier<bool>(false);
  final _pixmaps = <String, DBusArray>{};
  DBusClient? _client;
  StreamSubscription<DBusNameOwnerChangedEvent>? _owners;
  _TrayItem? _item;
  _TrayMenu? _menu;
  String? _busName;

  @override
  ValueListenable<bool> get available => _available;

  @override
  Future<void> start({required void Function(String? token) onOpen, required VoidCallback onQuit}) async {
    try {
      final client = _client = _injected ?? DBusClient.session();
      final item = _item = _TrayItem(onOpen);
      final menu = _menu = _TrayMenu(onOpen: () => onOpen(item.takeToken()), onQuit: onQuit);
      await _showIcon(item);
      await client.registerObject(item);
      WidgetsBinding.instance.addObserver(this);
      await client.registerObject(menu);
      final name = _busName = '$_itemInterface-$pid-1';
      await client.requestName(name);
      _owners = client.nameOwnerChanged.where((e) => e.name == _watcher).listen((e) => e.newOwner == null ? _available.value = false : _register());
      if (await client.nameHasOwner(_watcher)) await _register();
    } catch (e) {
      debugPrint('LinuxTray: $e');
    }
  }

  Future<void> _register() async {
    final client = _client;
    final name = _busName;
    if (client == null || name == null) return;
    try {
      await client.callMethod(
        destination: _watcher,
        path: _watcherPath,
        interface: _watcher,
        name: 'RegisterStatusNotifierItem',
        values: [DBusString(name)],
        replySignature: DBusSignature(''),
      );
      _available.value = await _hasHost(client);
    } catch (e) {
      debugPrint('LinuxTray: $e');
      _available.value = false;
    }
  }

  Future<bool> _hasHost(DBusClient client) async {
    try {
      final reply = await client.callMethod(
        destination: _watcher,
        path: _watcherPath,
        interface: _propertiesInterface,
        name: 'Get',
        values: [const DBusString(_watcher), const DBusString('IsStatusNotifierHostRegistered')],
        replySignature: DBusSignature('v'),
      );
      return reply.values.single.asVariant().asBoolean();
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> update({required bool unread, required TrayLabels labels}) async {
    try {
      _unread = unread;
      final item = _item;
      if (item != null) await _showIcon(item);
      await _menu?.setLabels(labels);
    } catch (e) {
      debugPrint('LinuxTray: $e');
    }
  }

  @override
  void didChangePlatformBrightness() {
    final item = _item;
    if (item != null) unawaited(_showIcon(item).catchError((Object e) => debugPrint('LinuxTray: $e')));
  }

  bool get _onDark => _brightness() == Brightness.dark || (_environment['XDG_CURRENT_DESKTOP'] ?? '').toUpperCase().contains('GNOME');

  Future<void> _showIcon(_TrayItem item) async {
    final name = _symbolic ? (_unread ? _symbolicUnreadIcon : _symbolicIcon) : '';
    final asset = 'assets/tray/tray_on_${_onDark ? 'dark' : 'light'}${_unread ? '_unread' : ''}.png';
    await item.setIcon(name, await _pixmap(asset));
  }

  bool _hasSymbolicIcon() {
    final home = _environment['HOME'];
    final dirs = [
      _environment['XDG_DATA_HOME'] ?? (home == null ? null : '$home/.local/share'),
      '/usr/local/share',
      '/usr/share',
    ];
    return dirs.nonNulls.any((dir) => File('$dir/$_symbolicDir/$_symbolicIcon.svg').existsSync());
  }

  Future<DBusArray> _pixmap(String asset) async {
    final ready = _pixmaps[asset];
    if (ready != null) return ready;
    final bytes = (await rootBundle.load(asset)).buffer.asUint8List();
    final icons = [for (final size in _iconSizes) await _argb(bytes, size)];
    return _pixmaps[asset] = DBusArray(_pixmapSignature, icons);
  }

  Future<DBusStruct> _argb(Uint8List png, int size) async {
    final codec = await ui.instantiateImageCodec(png, targetWidth: size, targetHeight: size);
    final image = (await codec.getNextFrame()).image;
    final rgba = (await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!.buffer.asUint8List();
    image.dispose();
    codec.dispose();
    final argb = Uint8List(rgba.length);
    for (var i = 0; i < rgba.length; i += 4) {
      argb[i] = rgba[i + 3];
      argb[i + 1] = rgba[i];
      argb[i + 2] = rgba[i + 1];
      argb[i + 3] = rgba[i + 2];
    }
    return DBusStruct([DBusInt32(size), DBusInt32(size), DBusArray.byte(argb)]);
  }

  @override
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    _available.value = false;
    await _owners?.cancel();
    await _client?.close();
    _client = null;
  }
}

DBusIntrospectArgument _in(String signature, String name) => DBusIntrospectArgument(DBusSignature(signature), DBusArgumentDirection.in_, name: name);

DBusIntrospectArgument _out(String signature, String name) => DBusIntrospectArgument(DBusSignature(signature), DBusArgumentDirection.out, name: name);

List<DBusIntrospectProperty> _introspectProperties(Map<String, DBusValue> values) => [
  for (final e in values.entries) DBusIntrospectProperty(e.key, e.value.signature, access: DBusPropertyAccess.read),
];

abstract class _ReadOnlyObject extends DBusObject {
  _ReadOnlyObject(super.path);

  String get interfaceName;

  Map<String, DBusValue> get properties;

  @override
  Future<DBusMethodResponse> getProperty(String interface, String name) async {
    final value = interface == interfaceName ? properties[name] : null;
    return value == null ? DBusMethodErrorResponse.unknownProperty() : DBusGetPropertyResponse(value);
  }

  @override
  Future<DBusMethodResponse> getAllProperties(String interface) async => DBusGetAllPropertiesResponse(interface == interfaceName ? properties : const {});
}

class _TrayItem extends _ReadOnlyObject {
  _TrayItem(this._onOpen) : super(_itemPath);

  final void Function(String? token) _onOpen;
  DBusArray _icon = DBusArray(_pixmapSignature);
  String _iconName = '';
  String? _token;

  String? takeToken() {
    final token = _token;
    _token = null;
    return token;
  }

  Future<void> setIcon(String name, DBusArray icon) async {
    if (name == _iconName && identical(icon, _icon)) return;
    _iconName = name;
    _icon = icon;
    await emitSignal(_itemInterface, 'NewIcon');
  }

  @override
  String get interfaceName => _itemInterface;

  @override
  Map<String, DBusValue> get properties => {
    'Category': const DBusString('Communications'),
    'Id': const DBusString('me.portfly.app'),
    'Title': const DBusString('Portfly'),
    'Status': const DBusString('Active'),
    'WindowId': const DBusInt32(0),
    'IconName': DBusString(_iconName),
    'IconThemePath': const DBusString(''),
    'IconPixmap': _icon,
    'OverlayIconName': const DBusString(''),
    'OverlayIconPixmap': DBusArray(_pixmapSignature),
    'AttentionIconName': const DBusString(''),
    'AttentionIconPixmap': DBusArray(_pixmapSignature),
    'AttentionMovieName': const DBusString(''),
    'ToolTip': DBusStruct([const DBusString(''), DBusArray(_pixmapSignature), const DBusString('Portfly'), const DBusString('')]),
    'ItemIsMenu': const DBusBoolean(false),
    'Menu': _menuPath,
  };

  @override
  List<DBusIntrospectInterface> introspect() => [
    DBusIntrospectInterface(
      _itemInterface,
      methods: [
        for (final name in const ['Activate', 'SecondaryActivate', 'ContextMenu']) DBusIntrospectMethod(name, args: [_in('i', 'x'), _in('i', 'y')]),
        DBusIntrospectMethod('Scroll', args: [_in('i', 'delta'), _in('s', 'orientation')]),
        DBusIntrospectMethod('ProvideXdgActivationToken', args: [_in('s', 'token')]),
      ],
      signals: [
        for (final name in const ['NewTitle', 'NewIcon', 'NewToolTip']) DBusIntrospectSignal(name),
      ],
      properties: _introspectProperties(properties),
    ),
  ];

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall call) async {
    if (call.interface != null && call.interface != _itemInterface) return DBusMethodErrorResponse.unknownInterface();
    switch (call.name) {
      case 'ProvideXdgActivationToken':
        _token = call.values.firstOrNull?.asString();
      case 'Activate' || 'SecondaryActivate':
        _onOpen(takeToken());
      case 'ContextMenu' || 'Scroll':
        break;
      default:
        return DBusMethodErrorResponse.unknownMethod();
    }
    return DBusMethodSuccessResponse();
  }
}

class _TrayMenu extends _ReadOnlyObject {
  _TrayMenu({required this.onOpen, required this.onQuit}) : super(_menuPath);

  final VoidCallback onOpen;
  final VoidCallback onQuit;
  TrayLabels _labels = (open: 'Open Portfly', quit: 'Quit');
  int _revision = 1;

  Future<void> setLabels(TrayLabels labels) async {
    if (labels == _labels) return;
    _labels = labels;
    _revision++;
    await emitSignal(_menuInterface, 'LayoutUpdated', [DBusUint32(_revision), const DBusInt32(0)]);
  }

  Map<String, DBusValue> _itemProperties(int id) => switch (id) {
    0 => {'children-display': const DBusString('submenu')},
    _openId => {'label': DBusString(_labels.open), 'enabled': const DBusBoolean(true), 'visible': const DBusBoolean(true)},
    _separatorId => {'type': const DBusString('separator'), 'visible': const DBusBoolean(true)},
    _quitId => {'label': DBusString(_labels.quit), 'enabled': const DBusBoolean(true), 'visible': const DBusBoolean(true)},
    _ => const {},
  };

  DBusStruct _node(int id, {bool children = false}) => DBusStruct([
    DBusInt32(id),
    DBusDict.stringVariant(_itemProperties(id)),
    DBusArray.variant([
      if (children)
        for (final child in const [_openId, _separatorId, _quitId]) _node(child),
    ]),
  ]);

  void _event(int id, String event) {
    if (event != 'clicked') return;
    if (id == _openId) onOpen();
    if (id == _quitId) onQuit();
  }

  @override
  String get interfaceName => _menuInterface;

  @override
  Map<String, DBusValue> get properties => {
    'Version': const DBusUint32(3),
    'TextDirection': const DBusString('ltr'),
    'Status': const DBusString('normal'),
    'IconThemePath': DBusArray.string(const []),
  };

  @override
  List<DBusIntrospectInterface> introspect() => [
    DBusIntrospectInterface(
      _menuInterface,
      methods: [
        DBusIntrospectMethod(
          'GetLayout',
          args: [_in('i', 'parentId'), _in('i', 'recursionDepth'), _in('as', 'propertyNames'), _out('u', 'revision'), _out('(ia{sv}av)', 'layout')],
        ),
        DBusIntrospectMethod('GetGroupProperties', args: [_in('ai', 'ids'), _in('as', 'propertyNames'), _out('a(ia{sv})', 'properties')]),
        DBusIntrospectMethod('GetProperty', args: [_in('i', 'id'), _in('s', 'name'), _out('v', 'value')]),
        DBusIntrospectMethod('Event', args: [_in('i', 'id'), _in('s', 'eventId'), _in('v', 'data'), _in('u', 'timestamp')]),
        DBusIntrospectMethod('EventGroup', args: [_in('a(isvu)', 'events'), _out('ai', 'idErrors')]),
        DBusIntrospectMethod('AboutToShow', args: [_in('i', 'id'), _out('b', 'needUpdate')]),
        DBusIntrospectMethod('AboutToShowGroup', args: [_in('ai', 'ids'), _out('ai', 'updatesNeeded'), _out('ai', 'idErrors')]),
      ],
      signals: [
        DBusIntrospectSignal('LayoutUpdated', args: [_out('u', 'revision'), _out('i', 'parent')]),
        DBusIntrospectSignal('ItemsPropertiesUpdated', args: [_out('a(ia{sv})', 'updatedProps'), _out('a(ias)', 'removedProps')]),
      ],
      properties: _introspectProperties(properties),
    ),
  ];

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall call) async {
    if (call.interface != null && call.interface != _menuInterface) return DBusMethodErrorResponse.unknownInterface();
    final values = call.values;
    switch (call.name) {
      case 'GetLayout':
        final id = values[0].asInt32();
        return DBusMethodSuccessResponse([DBusUint32(_revision), _node(id, children: id == 0 && values[1].asInt32() != 0)]);
      case 'GetGroupProperties':
        final asked = values[0].asInt32Array().toList();
        final ids = asked.isEmpty ? const [0, _openId, _separatorId, _quitId] : asked;
        return DBusMethodSuccessResponse([
          DBusArray(DBusSignature('(ia{sv})'), [
            for (final id in ids) DBusStruct([DBusInt32(id), DBusDict.stringVariant(_itemProperties(id))]),
          ]),
        ]);
      case 'GetProperty':
        final value = _itemProperties(values[0].asInt32())[values[1].asString()];
        return value == null ? DBusMethodErrorResponse.invalidArgs() : DBusMethodSuccessResponse([DBusVariant(value)]);
      case 'Event':
        _event(values[0].asInt32(), values[1].asString());
        return DBusMethodSuccessResponse();
      case 'EventGroup':
        for (final event in values[0].asArray().map((e) => e.asStruct())) {
          _event(event[0].asInt32(), event[1].asString());
        }
        return DBusMethodSuccessResponse([DBusArray.int32(const [])]);
      case 'AboutToShow':
        return DBusMethodSuccessResponse([const DBusBoolean(false)]);
      case 'AboutToShowGroup':
        return DBusMethodSuccessResponse([DBusArray.int32(const []), DBusArray.int32(const [])]);
      default:
        return DBusMethodErrorResponse.unknownMethod();
    }
  }
}
