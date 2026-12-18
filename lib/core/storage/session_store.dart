import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:portfly_vault/portfly_vault.dart';

import 'key_value_store.dart';

const _legacyKey = 'portfly.session';

/// Sessiya OS omborida (portfly_vault). Ilova ochilganda bir marta o'qiladi; 1.0.16 gacha u shifrlanmagan
/// sozlamalar faylida edi — shu yerdan omborga ko'chiriladi va eskisi o'chiriladi.
class SessionStore {
  SessionStore(this._vault, [this.current]);

  /// Testlar uchun: xotiradagi ombor, eski yozuv bo'lsa undan.
  factory SessionStore.memory(KeyValueStore legacy) {
    final old = legacy.readJson(_legacyKey);
    final record = old == null ? null : SessionRecord.decode(jsonEncode(old));
    return SessionStore(MemoryVault(record?.encode()), record);
  }

  final Vault _vault;
  SessionRecord? current;

  static Future<SessionStore> open(Vault vault, KeyValueStore legacy) async {
    SessionRecord? record;
    try {
      record = SessionRecord.decode(await vault.read());
    } catch (e) {
      debugPrint('Session vault: $e');
    }
    final old = legacy.readJson(_legacyKey);
    if (old != null) {
      final store = SessionStore(vault, record ?? SessionRecord.decode(jsonEncode(old)));
      final moved = record != null || store.current == null || await store.save(store.current);
      if (moved) await legacy.writeJson(_legacyKey, null);
      return store;
    }
    return SessionStore(vault, record);
  }

  Future<bool> save(SessionRecord? record) async {
    current = record;
    try {
      await _vault.write(record?.encode());
      return true;
    } catch (e) {
      debugPrint('Session vault: $e');
      return false;
    }
  }
}
