import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:family_kas/features/authentication/presentation/providers/auth_provider.dart';
import 'package:family_kas/features/authentication/presentation/pages/login_page.dart';
import 'package:family_kas/features/authentication/presentation/pages/register_page.dart';
import 'package:family_kas/features/authentication/presentation/pages/email_verification_page.dart';
import 'package:family_kas/features/budget/presentation/pages/budget_page.dart';
import 'package:family_kas/features/category/presentation/pages/category_page.dart';
import 'package:family_kas/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:family_kas/features/expense/presentation/pages/expense_page.dart';
import 'package:family_kas/features/income/presentation/pages/income_page.dart';
import 'package:family_kas/features/profile/presentation/pages/profile_page.dart';
import 'package:family_kas/features/report/presentation/pages/report_page.dart';
import 'package:family_kas/features/saving/presentation/pages/saving_page.dart';
import 'package:family_kas/features/setting/presentation/pages/setting_page.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (BuildContext context, GoRouterState state) {
      final isLoggedIn = authState.user != null;
      final isVerified = authState.user?.isVerified ?? false;
      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      if (isLoggedIn) {
        if (!isVerified && state.matchedLocation != '/verify-email') {
          return '/verify-email';
        }
        if (isVerified && (isAuthRoute || state.matchedLocation == '/verify-email')) {
          return '/';
        }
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
        path: '/verify-email',
        builder: (BuildContext context, GoRouterState state) => const EmailVerificationPage(),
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
});
