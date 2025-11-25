import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';

import '../../app/providers.dart';

class AppLockScreen extends ConsumerStatefulWidget {
  const AppLockScreen({super.key});

  @override
  ConsumerState<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends ConsumerState<AppLockScreen> {
  final _pinController = TextEditingController();
  String? _error;
  bool _isUnlocking = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _error = null;
      _isUnlocking = true;
    });
    final notifier = ref.read(appLockControllerProvider.notifier);
    final success = await notifier.unlockWithPin(_pinController.text.trim());
    if (!mounted) {
      return;
    }
    setState(() {
      _isUnlocking = false;
      _error = success ? null : l10n.pinWrong;
    });
  }

  Future<void> _unlockWithBiometric() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _error = null;
      _isUnlocking = true;
    });
    final notifier = ref.read(appLockControllerProvider.notifier);
    final success = await notifier.unlockWithBiometric();
    if (!mounted) {
      return;
    }
    setState(() {
      _isUnlocking = false;
      _error = success ? null : l10n.biometricFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lockState = ref.watch(appLockControllerProvider).valueOrNull;
    final biometricEnabled = lockState?.biometricEnabled ?? false;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Text(
                l10n.appLockTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.appLockSubtitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.pinLabel,
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isUnlocking ? null : _unlock,
                  child: _isUnlocking
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.unlockButton),
                ),
              ),
              if (biometricEnabled) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isUnlocking ? null : _unlockWithBiometric,
                    child: Text(l10n.biometricButton),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
