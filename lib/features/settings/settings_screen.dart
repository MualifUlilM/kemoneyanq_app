import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';

import '../../app/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final lockState = ref.watch(appLockControllerProvider);
    final notificationState = ref.watch(notificationControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          notificationState.when(
            data: (settings) => Column(
              children: [
                SwitchListTile(
                  title: Text(l10n.dailyNotificationTitle),
                  subtitle: Text(
                    l10n.dailyNotificationTime(settings.time.format(context)),
                  ),
                  value: settings.enabled,
                  onChanged: (value) async {
                    await ref
                        .read(notificationControllerProvider.notifier)
                        .setEnabled(value);
                  },
                ),
                if (settings.enabled) ...[
                  ListTile(
                    title: Text(l10n.changeReminderTime),
                    trailing: const Icon(Icons.access_time),
                    onTap: () => _pickNotificationTime(context, ref),
                  ),
                ],
              ],
            ),
            loading: () => ListTile(
              title: Text(l10n.dailyNotificationTitle),
              subtitle: Text(l10n.loadingLabel),
            ),
            error: (_, _) => ListTile(
              title: Text(l10n.dailyNotificationTitle),
              subtitle: Text(l10n.loadFailed),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            title: Text(l10n.languageLabel),
            subtitle: const Text('Indonesia'),
            onTap: () {},
          ),
          const SizedBox(height: 12),
          ListTile(
            title: Text(l10n.currencyDefaultLabel),
            subtitle: const Text('IDR'),
            onTap: () {},
          ),
          const SizedBox(height: 12),
          lockState.when(
            data: (state) => Column(
              children: [
                SwitchListTile(
                  title: Text(l10n.appLockTitle),
                  subtitle: Text(
                    state.enabled ? l10n.statusActive : l10n.statusInactive,
                  ),
                  value: state.enabled,
                  onChanged: (value) async {
                    if (value) {
                      await _showPinSetup(context, ref);
                    } else {
                      await ref.read(appLockControllerProvider.notifier).disable();
                    }
                  },
                ),
                if (state.enabled) ...[
                  SwitchListTile(
                    title: Text(l10n.biometricTitle),
                    subtitle: Text(l10n.optionalIfAvailable),
                    value: state.biometricEnabled,
                    onChanged: (_) async {
                      final notifier =
                          ref.read(appLockControllerProvider.notifier);
                      final pin = await _promptPin(context);
                      if (pin == null) {
                        return;
                      }
                      await notifier.enablePin(
                        pin: pin,
                        biometric: !state.biometricEnabled,
                      );
                    },
                  ),
                ],
              ],
            ),
            loading: () => ListTile(
              title: Text(l10n.securityLabel),
              subtitle: Text(l10n.loadingLabel),
            ),
            error: (_, _) => ListTile(
              title: Text(l10n.securityLabel),
              subtitle: Text(l10n.loadFailed),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            title: Text(l10n.categoriesTitle),
            subtitle: Text(l10n.categoriesSubtitle),
            onTap: () => context.push('/categories'),
          ),
          const SizedBox(height: 12),
          ListTile(
            title: Text(l10n.insightsTitle),
            subtitle: Text(l10n.insightsSubtitle),
            onTap: () => context.push('/insights'),
          ),
          const SizedBox(height: 12),
          ListTile(
            title: Text(l10n.backupTitle),
            subtitle: Text(l10n.backupSubtitle),
            onTap: () => _exportBackup(context, ref),
          ),
          const SizedBox(height: 12),
          ListTile(
            title: Text(l10n.restoreTitle),
            subtitle: Text(l10n.restoreSubtitle),
            onTap: () => _restoreBackup(context, ref),
          ),
        ],
      ),
    );
  }
}

Future<void> _showPinSetup(BuildContext context, WidgetRef ref) async {
  final pin = await _promptPin(context);
  if (!context.mounted) {
    return;
  }
  if (pin == null) {
    return;
  }

  final biometric = await _promptBiometric(context);
  if (!context.mounted) {
    return;
  }
  await ref
      .read(appLockControllerProvider.notifier)
      .enablePin(pin: pin, biometric: biometric);
}

Future<String?> _promptPin(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final pinController = TextEditingController();
  final confirmController = TextEditingController();
  String? errorText;

  final result = await showDialog<String>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
        title: Text(l10n.setPinTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            TextField(
              controller: pinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.pinLabel),
            ),
              const SizedBox(height: 12),
            TextField(
              controller: confirmController,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.confirmPinLabel,
                errorText: errorText,
              ),
            ),
            ],
          ),
          actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () {
              if (pinController.text.trim().length < 4) {
                setState(() => errorText = l10n.pinTooShort);
                return;
              }
              if (pinController.text != confirmController.text) {
                setState(() => errorText = l10n.pinMismatch);
                return;
              }
              Navigator.pop(context, pinController.text.trim());
            },
            child: Text(l10n.commonSave),
          ),
          ],
        ),
      );
    },
  );

  pinController.dispose();
  confirmController.dispose();
  return result;
}

Future<bool> _promptBiometric(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.biometricTitle),
      content: Text(l10n.biometricPrompt),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.commonNo),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.commonYes),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  try {
    final service = await ref.read(backupServiceProvider.future);
    final directory = await FilePicker.platform.getDirectoryPath();
    if (directory == null) {
      return;
    }
    final filename =
        'kemoneyanq_backup_${DateTime.now().millisecondsSinceEpoch}.enc';
    final file = File('$directory/$filename');
    final saved = await service.exportToFile(file);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.backupSaved(saved.path))),
    );
  } catch (_) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.backupFailed)),
    );
  }
}

Future<void> _restoreBackup(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  try {
    final service = await ref.read(backupServiceProvider.future);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['enc'],
    );
    if (result == null || result.files.single.path == null) {
      return;
    }
    final file = File(result.files.single.path!);
    await service.restoreFromFile(file);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.restoreSuccess)),
    );
  } catch (_) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.restoreFailed)),
    );
  }
}

Future<void> _pickNotificationTime(BuildContext context, WidgetRef ref) async {
  final state = ref.read(notificationControllerProvider).valueOrNull;
  final initial = state?.time ?? const TimeOfDay(hour: 18, minute: 0);
  final picked = await showTimePicker(
    context: context,
    initialTime: initial,
  );
  if (picked == null) {
    return;
  }

  await ref.read(notificationControllerProvider.notifier).setTime(picked);
}
