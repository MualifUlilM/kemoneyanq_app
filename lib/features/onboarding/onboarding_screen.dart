import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';

import '../../app/providers.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Text(
                l10n.onboardingTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.onboardingSubtitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              _OnboardingCard(
                title: l10n.onboardingCard1Title,
                description: l10n.onboardingCard1Desc,
              ),
              const SizedBox(height: 12),
              _OnboardingCard(
                title: l10n.onboardingCard2Title,
                description: l10n.onboardingCard2Desc,
              ),
              const SizedBox(height: 12),
              _OnboardingCard(
                title: l10n.onboardingCard3Title,
                description: l10n.onboardingCard3Desc,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _completeOnboarding(context, ref),
                  child: Text(l10n.onboardingStart),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _setupPin(context, ref),
                  child: Text(l10n.onboardingSetupPin),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _completeOnboarding(BuildContext context, WidgetRef ref) async {
  final service = await ref.read(onboardingServiceProvider.future);
  await service.setComplete();
  ref.invalidate(onboardingStatusProvider);
}

Future<void> _setupPin(BuildContext context, WidgetRef ref) async {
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
  await _completeOnboarding(context, ref);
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
