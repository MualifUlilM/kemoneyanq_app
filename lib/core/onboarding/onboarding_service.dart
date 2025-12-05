import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class OnboardingService {
  static const _onboardedKey = 'onboarding_complete';

  final FlutterSecureStorage _storage;

  OnboardingService(this._storage);

  Future<bool> isComplete() async {
    final value = await _storage.read(key: _onboardedKey);
    return value == 'true';
  }

  Future<void> setComplete() async {
    await _storage.write(key: _onboardedKey, value: 'true');
  }
}
