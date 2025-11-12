import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/savings/savings_screen.dart';
import '../features/transactions/transaction_detail_screen.dart';
import '../features/transactions/transaction_form_screen.dart';
import '../features/transactions/transactions_screen.dart';
import '../features/wallets/transfer_screen.dart';
import '../features/wallets/wallets_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'dashboard',
      pageBuilder: (context, state) => _buildPage(
        state,
        const DashboardScreen(),
      ),
    ),
    GoRoute(
      path: '/transactions',
      name: 'transactions',
      pageBuilder: (context, state) => _buildPage(
        state,
        const TransactionsScreen(),
      ),
      routes: [
        GoRoute(
          path: 'new',
          name: 'transaction_new',
          pageBuilder: (context, state) => _buildPage(
            state,
            const TransactionFormScreen(),
          ),
        ),
        GoRoute(
          path: ':id/edit',
          name: 'transaction_edit',
          pageBuilder: (context, state) {
            final idParam = state.pathParameters['id'];
            final id = int.tryParse(idParam ?? '');
            return _buildPage(
              state,
              TransactionFormScreen(transactionId: id),
            );
          },
        ),
        GoRoute(
          path: ':id',
          name: 'transaction_detail',
          pageBuilder: (context, state) {
            final idParam = state.pathParameters['id'];
            final id = int.tryParse(idParam ?? '') ?? -1;
            return _buildPage(
              state,
              TransactionDetailScreen(id: id),
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: '/wallets',
      name: 'wallets',
      pageBuilder: (context, state) => _buildPage(
        state,
        const WalletsScreen(),
      ),
      routes: [
        GoRoute(
          path: 'transfer',
          name: 'transfer',
          pageBuilder: (context, state) => _buildPage(
            state,
            const TransferScreen(),
          ),
        ),
        GoRoute(
          path: 'transfer/:id',
          name: 'transfer_edit',
          pageBuilder: (context, state) {
            final idParam = state.pathParameters['id'];
            final id = int.tryParse(idParam ?? '');
            return _buildPage(
              state,
              TransferScreen(transactionId: id),
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: '/savings',
      name: 'savings',
      pageBuilder: (context, state) => _buildPage(
        state,
        const SavingsScreen(),
      ),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      pageBuilder: (context, state) => _buildPage(
        state,
        const SettingsScreen(),
      ),
    ),
    GoRoute(
      path: '/insights',
      name: 'insights',
      pageBuilder: (context, state) => _buildPage(
        state,
        const InsightsScreen(),
      ),
    ),
    GoRoute(
      path: '/categories',
      name: 'categories',
      pageBuilder: (context, state) => _buildPage(
        state,
        const CategoriesScreen(),
      ),
    ),
  ],
);

CustomTransitionPage<void> _buildPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final slideTween = Tween<Offset>(
        begin: const Offset(0.04, 0.02),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic));

      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: animation.drive(slideTween),
          child: child,
        ),
      );
    },
  );
}
