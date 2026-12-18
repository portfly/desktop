import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'vault.dart';

final class _Blob extends Struct {
  @Uint32()
  external int size;

  external Pointer<Uint8> data;
}

typedef _ProtectNative = Int32 Function(
  Pointer<_Blob>,
  Pointer<Utf16>,
  Pointer<_Blob>,
  Pointer<Void>,
  Pointer<Void>,
  Uint32,
  Pointer<_Blob>,
);
typedef _Protect = int Function(Pointer<_Blob>, Pointer<Utf16>, Pointer<_Blob>, Pointer<Void>, Pointer<Void>, int, Pointer<_Blob>);
typedef _UnprotectNative = Int32 Function(
  Pointer<_Blob>,
  Pointer<Pointer<Utf16>>,
  Pointer<_Blob>,
  Pointer<Void>,
  Pointer<Void>,
  Uint32,
  Pointer<_Blob>,
);
typedef _Unprotect = int Function(
  Pointer<_Blob>,
  Pointer<Pointer<Utf16>>,
  Pointer<_Blob>,
  Pointer<Void>,
  Pointer<Void>,
  int,
  Pointer<_Blob>,
);

const _uiForbidden = 0x1;
const _entropy = 'me.portfly.app/session';

/// Windows DPAPI (joriy foydalanuvchi kaliti): fayl boshqa foydalanuvchida yoki boshqa kompyuterda ochilmaydi.
class DpapiVault implements Vault {
  DpapiVault(this.file);

  final File file;

  static final _crypt32 = DynamicLibrary.open('crypt32.dll');
  static final _kernel32 = DynamicLibrary.open('kernel32.dll');
  static final _protect = _crypt32.lookupFunction<_ProtectNative, _Protect>('CryptProtectData');
  static final _unprotect = _crypt32.lookupFunction<_UnprotectNative, _Unprotect>('CryptUnprotectData');
  static final _localFree = _kernel32.lookupFunction<Pointer<Void> Function(Pointer<Void>), Pointer<Void> Function(Pointer<Void>)>(
    'LocalFree',
  );

  @override
  Future<String?> read() async {
    final Uint8List sealed;
    try {
      sealed = await file.readAsBytes();
    } on FileSystemException {
      return null;
    }
    final plain = _run(sealed, protect: false);
    return plain == null ? null : utf8.decode(plain);
  }

  @override
  Future<void> write(String? value) async {
    if (value == null) {
      if (await file.exists()) await file.delete();
      return;
    }
    final sealed = _run(Uint8List.fromList(utf8.encode(value)), protect: true);
    if (sealed == null) throw const VaultException('CryptProtectData failed');
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    await temp.writeAsBytes(sealed, flush: true);
    await temp.rename(file.path);
  }

  static Uint8List? _run(Uint8List input, {required bool protect}) {
    return using((arena) {
      final source = _blob(arena, input);
      final entropy = _blob(arena, Uint8List.fromList(utf8.encode(_entropy)));
      final output = arena<_Blob>();
      final ok = protect
          ? _protect(source, nullptr, entropy, nullptr, nullptr, _uiForbidden, output)
          : _unprotect(source, nullptr, entropy, nullptr, nullptr, _uiForbidden, output);
      if (ok == 0) return null;
      try {
        return Uint8List.fromList(output.ref.data.asTypedList(output.ref.size));
      } finally {
        _localFree(output.ref.data.cast());
      }
    });
  }

  static Pointer<_Blob> _blob(Arena arena, Uint8List bytes) {
    final data = arena<Uint8>(bytes.isEmpty ? 1 : bytes.length);
    data.asTypedList(bytes.length).setAll(0, bytes);
    final blob = arena<_Blob>();
    blob.ref
      ..size = bytes.length
      ..data = data;
    return blob;
  }
}
