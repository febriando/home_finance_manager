class ApiEndpoints {
  ApiEndpoints._();

  // For Android emulator, use 10.0.2.2 instead of localhost
  static const String baseUrl = 'http://localhost:8080/api';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';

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
