import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AppLockService {
  AppLockService(this._storage, this._auth);

  static const _pinHashKey = 'app_lock_pin_hash';
  static const _pinSaltKey = 'app_lock_pin_salt';
  static const _enabledKey = 'app_lock_enabled';
  static const _biometricKey = 'app_lock_biometric';

  final FlutterSecureStorage _storage;
  final LocalAuthentication _auth;
  final _hash = Sha256();

  Future<bool> isEnabled() async {
    final value = await _storage.read(key: _enabledKey);
    return value == 'true';
  }

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: _biometricKey);
    return value == 'true';
  }

  Future<bool> hasPin() async {
    final hash = await _storage.read(key: _pinHashKey);
    final salt = await _storage.read(key: _pinSaltKey);
    return hash != null && salt != null;
  }

  Future<void> enableLock({required String pin, bool biometric = false}) async {
    final salt = _randomBytes(16);
    final digest = await _hashPin(pin, salt);
    await _storage.write(key: _pinSaltKey, value: base64Url.encode(salt));
    await _storage.write(key: _pinHashKey, value: base64Url.encode(digest));
    await _storage.write(key: _enabledKey, value: 'true');
    await _storage.write(key: _biometricKey, value: biometric.toString());
  }

  Future<void> disableLock() async {
    await _storage.write(key: _enabledKey, value: 'false');
    await _storage.delete(key: _pinHashKey);
    await _storage.delete(key: _pinSaltKey);
    await _storage.write(key: _biometricKey, value: 'false');
  }

  Future<bool> verifyPin(String pin) async {
    final saltEncoded = await _storage.read(key: _pinSaltKey);
    final hashEncoded = await _storage.read(key: _pinHashKey);
    if (saltEncoded == null || hashEncoded == null) {
      return false;
    }

    final salt = base64Url.decode(saltEncoded);
    final expected = base64Url.decode(hashEncoded);
    final actual = await _hashPin(pin, salt);
    return _constantTimeEquals(actual, expected);
  }

  Future<bool> authenticateBiometric() async {
    final canCheck = await _auth.canCheckBiometrics;
    if (!canCheck) {
      return false;
    }

    try {
      return await _auth.authenticate(
        localizedReason: 'Verifikasi untuk membuka aplikasi',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  List<int> _randomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  Future<List<int>> _hashPin(String pin, List<int> salt) async {
    final bytes = utf8.encode(pin) + salt;
    final digest = await _hash.hash(bytes);
    return digest.bytes;
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) {
      return false;
    }
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
