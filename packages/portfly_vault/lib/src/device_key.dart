import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:ed25519_edwards/ed25519_edwards.dart' as ed;

/// Qurilma kaliti (Ed25519). Sessiya serverda shu kalitga bog'lanadi: token faqat shu kalit imzosi bilan ishlaydi.
class DeviceKey {
  DeviceKey._(this._seed) : _private = ed.newKeyFromSeed(_seed);

  factory DeviceKey.generate() {
    final random = Random.secure();
    return DeviceKey._(Uint8List.fromList(List.generate(ed.SeedSize, (_) => random.nextInt(256))));
  }

  static DeviceKey? fromSeed(String? value) {
    if (value == null) return null;
    try {
      final seed = base64Url.decode(base64Url.normalize(value));
      return seed.length == ed.SeedSize ? DeviceKey._(seed) : null;
    } on FormatException {
      return null;
    }
  }

  final Uint8List _seed;
  final ed.PrivateKey _private;

  String get seed => _encode(_seed);

  String get publicKey => _encode(Uint8List.fromList(ed.public(_private).bytes));

  /// `X-Portfly-Proof` qiymati: `<unix soniya>.<imzo>`; imzo `portfly-proof:<soniya>:<sha256(token)>` ustidan.
  String proof(String token, DateTime now) {
    final stamp = now.millisecondsSinceEpoch ~/ 1000;
    final digest = sha256.convert(utf8.encode(token)).toString();
    final signature = ed.sign(_private, Uint8List.fromList(utf8.encode('portfly-proof:$stamp:$digest')));
    return '$stamp.${_encode(signature)}';
  }

  static String _encode(Uint8List bytes) => base64Url.encode(bytes).replaceAll('=', '');
}

/// Server soati bilan farq: imzo vaqti server soati bo'yicha olinadi, qurilma soati noto'g'ri bo'lsa ham ishlaydi.
class ServerClock {
  Duration _offset = Duration.zero;

  DateTime now() => DateTime.now().add(_offset);

  /// Javobning `Date` sarlavhasidan farqni yangilaydi. O'zgargan bo'lsa true.
  bool observe(String? date) {
    if (date == null) return false;
    final DateTime server;
    try {
      server = HttpDate.parse(date);
    } on Object {
      return false;
    }
    final difference = server.difference(DateTime.now());
    final offset = difference.abs() < const Duration(seconds: 30) ? Duration.zero : difference;
    final changed = (offset - _offset).abs() >= const Duration(seconds: 30);
    _offset = offset;
    return changed;
  }
}

const proofHeader = 'X-Portfly-Proof';

const proofErrorCodes = {'device_proof_required', 'device_proof_invalid', 'device_proof_expired'};
