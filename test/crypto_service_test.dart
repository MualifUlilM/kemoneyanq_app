import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kemoneyanq_app/core/security/crypto_service.dart';

void main() {
  test('CryptoService encrypt/decrypt roundtrip', () async {
    final keyBytes = List<int>.filled(32, 7);
    final service = CryptoService(SecretKey(keyBytes));

    const message = 'hello-world';
    final encrypted = await service.encryptString(message);
    final decrypted = await service.decryptString(encrypted);

    expect(decrypted, message);
  });

  test('CryptoService encrypt/decrypt int roundtrip', () async {
    final keyBytes = List<int>.filled(32, 3);
    final service = CryptoService(SecretKey(keyBytes));

    const value = 123456;
    final encrypted = await service.encryptInt(value);
    final decrypted = await service.decryptInt(encrypted);

    expect(decrypted, value);
  });
}
