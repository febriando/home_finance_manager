import 'package:flutter/foundation.dart';

class ApiEndpoints {
  ApiEndpoints._();

  // For Android emulator, use 10.0.2.2 instead of localhost.
  // For physical devices, use your computer's local IP address (e.g., 192.168.x.x).
  static String get host {
    const apiHostEnv = String.fromEnvironment('API_HOST');
    if (apiHostEnv.isNotEmpty) {
      return apiHostEnv;
    }
    
    // Auto-detect local development environment in debug mode
    if (kDebugMode) {
      return 'http://192.168.10.116:8080';
    }
    
    return 'https://familykas.fmanik.com';
  }

  static String get baseUrl => '$host/api/v1';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String googleLogin = '/auth/google';
  static const String resendVerification = '/auth/resend-verification';

  // Profile
  static const String profile = '/profile';
  static const String password = '/profile/password';
  static const String avatar = '/profile/avatar';

  // Categories
  static const String categories = '/categories';

  // Incomes
  static const String incomes = '/incomes';

  // Expenses
  static const String expenses = '/expenses';

  // Budgets
  static const String budgets = '/budgets';
  static const String budgetProgress = '/budgets/progress';

  // Savings
  static const String savings = '/savings';

  // Dashboard & Reports
  static const String dashboard = '/dashboard';
  static const String reports = '/reports';
  static const String exportPdf = '/reports/export/pdf';
  static const String exportExcel = '/reports/export/excel';
}
