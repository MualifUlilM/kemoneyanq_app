import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:kemoneyanq_app/l10n/app_localizations.dart';

import '../core/theme/app_theme.dart';
import '../features/security/app_lock_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import 'providers.dart';
import 'router.dart';

class KemoneyanqApp extends ConsumerWidget {
  const KemoneyanqApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboardingAsync = ref.watch(onboardingStatusProvider);
    final lockState = ref.watch(appLockControllerProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: appRouter,
      locale: const Locale('id'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final l10n = AppLocalizations.of(context);
        return onboardingAsync.when(
          data: (isComplete) {
            if (!isComplete) {
              return const OnboardingScreen();
            }
            return lockState.when(
              data: (state) {
                if (state.enabled && state.locked) {
                  return const AppLockScreen();
                }
                return child ?? const SizedBox.shrink();
              },
              loading: () => const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => Scaffold(
                body: Center(child: Text(l10n?.loadFailed ?? 'Error')),
              ),
            );
          },
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Scaffold(
            body: Center(child: Text(l10n?.loadFailed ?? 'Error')),
          ),
        );
      },
    );
  }
}
