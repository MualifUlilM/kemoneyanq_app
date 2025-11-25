import 'dart:convert';

import 'package:cryptography/cryptography.dart';

class CryptoService {
  CryptoService(this._secretKey);

  final SecretKey _secretKey;
  final Cipher _cipher = AesGcm.with256bits();

  Future<String> encryptString(String plaintext) async {
    final nonce = _cipher.newNonce();
    final secretBox = await _cipher.encrypt(
      utf8.encode(plaintext),
      secretKey: _secretKey,
      nonce: nonce,
    );

    return _encodeSecretBox(secretBox);
  }

  Future<String> decryptString(String cipherText) async {
    final secretBox = _decodeSecretBox(cipherText);
    final clearBytes = await _cipher.decrypt(
      secretBox,
      secretKey: _secretKey,
    );

    return utf8.decode(clearBytes);
  }

  Future<String> encryptInt(int value) => encryptString(value.toString());

  Future<int> decryptInt(String cipherText) async {
    final clearText = await decryptString(cipherText);
    return int.parse(clearText);
  }

  String _encodeSecretBox(SecretBox box) {
    final nonce = base64UrlEncode(box.nonce);
    final cipherText = base64UrlEncode(box.cipherText);
    final mac = base64UrlEncode(box.mac.bytes);
    return '$nonce.$cipherText.$mac';
  }

  SecretBox _decodeSecretBox(String encoded) {
    final parts = encoded.split('.');
    if (parts.length != 3) {
      throw const FormatException('Invalid cipher text format');
    }

    return SecretBox(
      base64Url.decode(parts[1]),
      nonce: base64Url.decode(parts[0]),
      mac: Mac(base64Url.decode(parts[2])),
    );
  }
}
