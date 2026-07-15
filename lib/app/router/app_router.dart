import 'package:personal_finances_mobile_v1/personal_finances/commons/model/cash_flow.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_finances_mobile_v1/app/router/router_refresh_notifier.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_state.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/pages/login_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/pages/movement_form_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/analysis_page.dart';
import 'package:personal_finances_mobile_v1/app/shell/home_page.dart';
import 'package:personal_finances_mobile_v1/app/router/app_routes.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/pages/profile_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/presentation/pages/expense_csv_page.dart';

import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_filter.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/pages/movement_filter_page.dart';

export 'package:personal_finances_mobile_v1/app/router/app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final isLogin = state.matchedLocation == AppRoutes.login;

      return switch (authState.status) {
        AuthStatus.checking => isLogin ? null : AppRoutes.login,
        AuthStatus.unauthenticated => isLogin ? null : AppRoutes.login,
        AuthStatus.authenticated => isLogin ? AppRoutes.home : null,
      };
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
        routes: [
          GoRoute(
            path: AppRoutes.profileSegment,
            builder: (context, state) => const ProfilePage(),
            routes: [
              GoRoute(
                path: AppRoutes.profileDataSegment,
                builder: (context, state) => const ExpenseCsvPage(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.newExpenseSegment,
            builder: (context, state) => MovementFormPage(
              direction: state.uri.queryParameters['type'] == 'income'
                  ? CashFlowDirection.income
                  : CashFlowDirection.expense,
            ),
          ),
          GoRoute(
            path: AppRoutes.editExpenseSegment,
            redirect: (context, state) =>
                state.extra is Movement ? null : AppRoutes.home,
            builder: (context, state) {
              final expense = state.extra is Movement
                  ? state.extra! as Movement
                  : null;
              return MovementFormPage(expense: expense);
            },
          ),
          GoRoute(
            path: AppRoutes.movementFiltersSegment,
            builder: (context, state) => MovementFilterPage(
              preset: switch (state.extra) {
                final MovementFilterPreset preset => preset,
                _ => null,
              },
            ),
          ),
          GoRoute(
            path: AppRoutes.analysisSegment,
            builder: (context, state) => AnalysisPage(
              initialMonth: state.extra is DateTime
                  ? state.extra! as DateTime
                  : DateTime.now(),
            ),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
