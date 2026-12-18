import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'vault.dart';

typedef _Ref = Pointer<Void>;

const _utf8Encoding = 0x08000100;
const _success = 0;
const _notFound = -25300;

/// macOS Keychain (login keychain, generic password). Ilova yozadi; `portfly` buyrug'i birinchi marta o'qiganda
/// macOS ruxsat so'raydi ("Always Allow" — keyin so'ramaydi).
class KeychainVault implements Vault {
  KeychainVault({this.service = vaultService, this.account = vaultAccount});

  final String service;
  final String account;

  static final _cf = DynamicLibrary.open('/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation');
  static final _security = DynamicLibrary.open('/System/Library/Frameworks/Security.framework/Security');

  static final _stringCreate = _cf.lookupFunction<_Ref Function(_Ref, Pointer<Utf8>, Uint32), _Ref Function(_Ref, Pointer<Utf8>, int)>(
    'CFStringCreateWithCString',
  );
  static final _dataCreate = _cf.lookupFunction<_Ref Function(_Ref, Pointer<Uint8>, IntPtr), _Ref Function(_Ref, Pointer<Uint8>, int)>(
    'CFDataCreate',
  );
  static final _dataLength = _cf.lookupFunction<IntPtr Function(_Ref), int Function(_Ref)>('CFDataGetLength');
  static final _dataBytes = _cf.lookupFunction<Pointer<Uint8> Function(_Ref), Pointer<Uint8> Function(_Ref)>('CFDataGetBytePtr');
  static final _dictionaryCreate = _cf
      .lookupFunction<
        _Ref Function(_Ref, Pointer<_Ref>, Pointer<_Ref>, IntPtr, Pointer<Void>, Pointer<Void>),
        _Ref Function(_Ref, Pointer<_Ref>, Pointer<_Ref>, int, Pointer<Void>, Pointer<Void>)
      >('CFDictionaryCreate');
  static final _release = _cf.lookupFunction<Void Function(_Ref), void Function(_Ref)>('CFRelease');
  static final _keyCallBacks = _cf.lookup<Void>('kCFTypeDictionaryKeyCallBacks');
  static final _valueCallBacks = _cf.lookup<Void>('kCFTypeDictionaryValueCallBacks');
  static final _true = _cf.lookup<_Ref>('kCFBooleanTrue').value;

  static final _itemAdd = _security.lookupFunction<Int32 Function(_Ref, Pointer<_Ref>), int Function(_Ref, Pointer<_Ref>)>('SecItemAdd');
  static final _itemCopy = _security.lookupFunction<Int32 Function(_Ref, Pointer<_Ref>), int Function(_Ref, Pointer<_Ref>)>(
    'SecItemCopyMatching',
  );
  static final _itemUpdate = _security.lookupFunction<Int32 Function(_Ref, _Ref), int Function(_Ref, _Ref)>('SecItemUpdate');
  static final _itemDelete = _security.lookupFunction<Int32 Function(_Ref), int Function(_Ref)>('SecItemDelete');

  static _Ref _constant(String name) => _security.lookup<_Ref>(name).value;

  @override
  Future<String?> read() async {
    return _withQuery({_constant('kSecReturnData'): _true, _constant('kSecMatchLimit'): _constant('kSecMatchLimitOne')}, (query) {
      final result = calloc<_Ref>();
      try {
        final status = _itemCopy(query, result);
        if (status == _notFound) return null;
        if (status != _success) throw VaultException('SecItemCopyMatching: $status');
        final data = result.value;
        try {
          return utf8.decode(_dataBytes(data).asTypedList(_dataLength(data)));
        } finally {
          _release(data);
        }
      } finally {
        calloc.free(result);
      }
    });
  }

  @override
  Future<void> write(String? value) async {
    if (value == null) {
      _withQuery({}, (query) {
        final status = _itemDelete(query);
        if (status != _success && status != _notFound) throw VaultException('SecItemDelete: $status');
      });
      return;
    }
    final data = _data(Uint8List.fromList(utf8.encode(value)));
    try {
      final status = _withQuery({}, (query) {
        final changes = _dictionary({_constant('kSecValueData'): data});
        try {
          return _itemUpdate(query, changes);
        } finally {
          _release(changes);
        }
      });
      if (status == _success) return;
      if (status != _notFound) throw VaultException('SecItemUpdate: $status');
      final label = _string('Portfly');
      try {
        final added = _withQuery({_constant('kSecValueData'): data, _constant('kSecAttrLabel'): label}, (query) {
          return _itemAdd(query, nullptr);
        });
        if (added != _success) throw VaultException('SecItemAdd: $added');
      } finally {
        _release(label);
      }
    } finally {
      _release(data);
    }
  }

  T _withQuery<T>(Map<_Ref, _Ref> extra, T Function(_Ref query) body) {
    final serviceRef = _string(service);
    final accountRef = _string(account);
    final query = _dictionary({
      _constant('kSecClass'): _constant('kSecClassGenericPassword'),
      _constant('kSecAttrService'): serviceRef,
      _constant('kSecAttrAccount'): accountRef,
      ...extra,
    });
    try {
      return body(query);
    } finally {
      _release(query);
      _release(serviceRef);
      _release(accountRef);
    }
  }

  static _Ref _string(String value) => using((arena) => _stringCreate(nullptr, value.toNativeUtf8(allocator: arena), _utf8Encoding));

  static _Ref _data(Uint8List bytes) => using((arena) {
    final buffer = arena<Uint8>(bytes.isEmpty ? 1 : bytes.length);
    buffer.asTypedList(bytes.length).setAll(0, bytes);
    return _dataCreate(nullptr, buffer, bytes.length);
  });

  static _Ref _dictionary(Map<_Ref, _Ref> entries) => using((arena) {
    final keys = arena<_Ref>(entries.length);
    final values = arena<_Ref>(entries.length);
    var i = 0;
    for (final e in entries.entries) {
      keys[i] = e.key;
      values[i] = e.value;
      i++;
    }
    return _dictionaryCreate(nullptr, keys, values, entries.length, _keyCallBacks, _valueCallBacks);
  });
}
