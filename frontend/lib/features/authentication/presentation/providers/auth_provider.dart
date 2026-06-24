import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_finance_manager/core/network/api_client.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/storage/secure_storage.dart';
import 'package:home_finance_manager/features/authentication/data/models/user_model.dart';

class AuthState {
  final bool isLoading;
  final String? errorMessage;
  final UserModel? user;

  AuthState({
    this.isLoading = false,
    this.errorMessage,
    this.user,
  });

  AuthState copyWith({
    bool? isLoading,
    String? errorMessage,
    UserModel? user,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      user: user ?? this.user,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState()) {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    state = state.copyWith(isLoading: true);
    try {
      final token = await SecureStorage.instance.getAccessToken();
      if (token != null) {
        // Fetch profile to confirm token is valid
        final response = await ApiClient.instance.dio.get(ApiEndpoints.profile);
        if (response.statusCode == 200 && response.data['success'] == true) {
          final userModel = UserModel.fromJson(response.data['data']);
          state = AuthState(user: userModel);
          return;
        }
      }
    } catch (e) {
      // Clear token if invalid
      await SecureStorage.instance.clearTokens();
    }
    state = AuthState(user: null);
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await ApiClient.instance.dio.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final accessToken = data['access_token'];
        final refreshToken = data['refresh_token'];
        final userModel = UserModel.fromJson(data['user']);

        await SecureStorage.instance.saveTokens(access: accessToken, refresh: refreshToken);
        state = AuthState(user: userModel);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.data['message'] ?? 'Login gagal',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Koneksi gagal atau password salah',
      );
    }
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await ApiClient.instance.dio.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 201 && response.data['success'] == true) {
        final data = response.data['data'];
        final accessToken = data['access_token'];
        final refreshToken = data['refresh_token'];
        final userModel = UserModel.fromJson(data['user']);

        await SecureStorage.instance.saveTokens(access: accessToken, refresh: refreshToken);
        state = AuthState(user: userModel);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.data['message'] ?? 'Pendaftaran gagal',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Koneksi gagal, silakan coba lagi',
      );
    }
    return false;
  }

  Future<void> logout() async {
    await SecureStorage.instance.clearTokens();
    state = AuthState(user: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
