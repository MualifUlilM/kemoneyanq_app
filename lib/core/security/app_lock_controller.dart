import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import 'app_lock_service.dart';

final appLockServiceProvider = Provider<AppLockService>((ref) {
  const storage = FlutterSecureStorage();
  final auth = LocalAuthentication();
  return AppLockService(storage, auth);
});

final appLockControllerProvider =
    AsyncNotifierProvider<AppLockController, AppLockState>(
  AppLockController.new,
);

class AppLockState {
  const AppLockState({
    required this.enabled,
    required this.locked,
    required this.biometricEnabled,
    required this.hasPin,
  });

  final bool enabled;
  final bool locked;
  final bool biometricEnabled;
  final bool hasPin;

  AppLockState copyWith({
    bool? enabled,
    bool? locked,
    bool? biometricEnabled,
    bool? hasPin,
  }) {
    return AppLockState(
      enabled: enabled ?? this.enabled,
      locked: locked ?? this.locked,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      hasPin: hasPin ?? this.hasPin,
    );
  }
}

class AppLockController extends AsyncNotifier<AppLockState> {
  @override
  Future<AppLockState> build() async {
    final service = ref.read(appLockServiceProvider);
    final enabled = await service.isEnabled();
    final biometricEnabled = await service.isBiometricEnabled();
    final hasPin = await service.hasPin();
    return AppLockState(
      enabled: enabled,
      locked: enabled,
      biometricEnabled: biometricEnabled,
      hasPin: hasPin,
    );
  }

  AppLockService get _service => ref.read(appLockServiceProvider);

  Future<void> enablePin({required String pin, bool biometric = false}) async {
    await _service.enableLock(pin: pin, biometric: biometric);
    state = AsyncValue.data(
      AppLockState(
        enabled: true,
        locked: true,
        biometricEnabled: biometric,
        hasPin: true,
      ),
    );
  }

  Future<void> disable() async {
    await _service.disableLock();
    state = const AsyncValue.data(
      AppLockState(
        enabled: false,
        locked: false,
        biometricEnabled: false,
        hasPin: false,
      ),
    );
  }

  Future<bool> unlockWithPin(String pin) async {
    final valid = await _service.verifyPin(pin);
    if (valid) {
      final current = state.valueOrNull;
      if (current != null) {
        state = AsyncValue.data(current.copyWith(locked: false));
      }
    }
    return valid;
  }

  Future<bool> unlockWithBiometric() async {
    final success = await _service.authenticateBiometric();
    if (success) {
      final current = state.valueOrNull;
      if (current != null) {
        state = AsyncValue.data(current.copyWith(locked: false));
      }
    }
    return success;
  }

  void lock() {
    final current = state.valueOrNull;
    if (current != null && current.enabled) {
      state = AsyncValue.data(current.copyWith(locked: true));
    }
  }
}
