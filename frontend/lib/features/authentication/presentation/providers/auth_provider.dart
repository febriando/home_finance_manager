import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:family_kas/core/network/api_client.dart';
import 'package:family_kas/core/network/api_endpoints.dart';
import 'package:family_kas/core/storage/secure_storage.dart';
import 'package:family_kas/features/authentication/data/models/user_model.dart';
import 'package:google_sign_in/google_sign_in.dart';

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
    } catch (e, stack) {
      if (kDebugMode) {
        print('Login error: $e');
        print(stack);
      }
      String msg = 'Koneksi gagal atau password salah';
      if (e is DioException) {
        if (e.response?.data != null && e.response?.data['message'] != null) {
          msg = e.response?.data['message'];
        } else if (e.message != null) {
          msg = e.message!;
        }
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: msg,
      );
    }
    return false;
  }

  Future<bool> loginWithGoogle() async {
    state = state.copyWith(isLoading: true);
    try {
      const serverClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
      final googleSignIn = GoogleSignIn(
        serverClientId: serverClientId.isNotEmpty ? serverClientId : null,
      );
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        state = state.copyWith(isLoading: false);
        return false;
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Gagal mendapatkan token autentikasi Google',
        );
        return false;
      }

      final response = await ApiClient.instance.dio.post(
        ApiEndpoints.googleLogin,
        data: {
          'token_id': idToken,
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
          errorMessage: response.data['message'] ?? 'Login Google gagal',
        );
      }
    } catch (e, stack) {
      if (kDebugMode) {
        print('Google Sign-In error: $e');
        print(stack);
      }
      String msg = 'Gagal masuk menggunakan Google';
      if (e is DioException) {
        if (e.response?.data != null && e.response?.data['message'] != null) {
          msg = e.response?.data['message'];
        } else if (e.message != null) {
          msg = e.message!;
        }
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: msg,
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
    } catch (e, stack) {
      if (kDebugMode) {
        print('Register error: $e');
        print(stack);
      }
      String msg = 'Koneksi gagal, silakan coba lagi';
      if (e is DioException) {
        if (e.response?.data != null && e.response?.data['message'] != null) {
          msg = e.response?.data['message'];
        } else if (e.message != null) {
          msg = e.message!;
        }
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: msg,
      );
    }
    return false;
  }

  Future<bool> resendVerificationEmail() async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await ApiClient.instance.dio.post(ApiEndpoints.resendVerification);
      if (response.statusCode == 200 && response.data['success'] == true) {
        state = state.copyWith(isLoading: false);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.data['message'] ?? 'Gagal mengirim ulang email verifikasi',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal menghubungi server',
      );
    }
    return false;
  }

  Future<void> refreshProfile() async {
    try {
      final response = await ApiClient.instance.dio.get(ApiEndpoints.profile);
      if (response.statusCode == 200 && response.data['success'] == true) {
        final userModel = UserModel.fromJson(response.data['data']);
        state = state.copyWith(user: userModel);
      }
    } catch (e) {
      // Ignore background profile check errors
    }
  }

  Future<void> logout() async {
    await SecureStorage.instance.clearTokens();
    state = AuthState(user: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
