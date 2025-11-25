import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class KeyManager {
  KeyManager(this._storage);

  static const _keyName = 'kemoneyanq_master_key_v1';
  final FlutterSecureStorage _storage;

  Future<SecretKey> getOrCreateKey() async {
    final existing = await _storage.read(key: _keyName);
    if (existing != null) {
      final bytes = base64Url.decode(existing);
      return SecretKey(bytes);
    }

    final bytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
    await _storage.write(key: _keyName, value: base64Url.encode(bytes));
    return SecretKey(bytes);
  }
}
