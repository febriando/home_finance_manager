import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:home_finance_manager/core/storage/secure_storage.dart';
import 'package:home_finance_manager/features/authentication/presentation/pages/login_page.dart';
import 'package:home_finance_manager/features/authentication/presentation/pages/register_page.dart';
import 'package:home_finance_manager/features/budget/presentation/pages/budget_page.dart';
import 'package:home_finance_manager/features/category/presentation/pages/category_page.dart';
import 'package:home_finance_manager/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:home_finance_manager/features/expense/presentation/pages/expense_page.dart';
import 'package:home_finance_manager/features/income/presentation/pages/income_page.dart';
import 'package:home_finance_manager/features/profile/presentation/pages/profile_page.dart';
import 'package:home_finance_manager/features/report/presentation/pages/report_page.dart';
import 'package:home_finance_manager/features/saving/presentation/pages/saving_page.dart';
import 'package:home_finance_manager/features/setting/presentation/pages/setting_page.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (BuildContext context, GoRouterState state) async {
      final token = await SecureStorage.instance.getAccessToken();
      final isLoggedIn = token != null;
      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      if (isLoggedIn && isAuthRoute) {
        return '/';
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (BuildContext context, GoRouterState state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/',
        builder: (BuildContext context, GoRouterState state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/categories',
        builder: (BuildContext context, GoRouterState state) => const CategoryPage(),
      ),
      GoRoute(
        path: '/incomes',
        builder: (BuildContext context, GoRouterState state) => const IncomePage(),
      ),
      GoRoute(
        path: '/expenses',
        builder: (BuildContext context, GoRouterState state) => const ExpensePage(),
      ),
      GoRoute(
        path: '/budgets',
        builder: (BuildContext context, GoRouterState state) => const BudgetPage(),
      ),
      GoRoute(
        path: '/savings',
        builder: (BuildContext context, GoRouterState state) => const SavingPage(),
      ),
      GoRoute(
        path: '/reports',
        builder: (BuildContext context, GoRouterState state) => const ReportPage(),
      ),
      GoRoute(
        path: '/profile',
        builder: (BuildContext context, GoRouterState state) => const ProfilePage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (BuildContext context, GoRouterState state) => const SettingPage(),
      ),
    ],
  );
}
