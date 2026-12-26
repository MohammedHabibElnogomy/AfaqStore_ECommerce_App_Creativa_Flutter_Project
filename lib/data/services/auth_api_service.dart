// lib/data/services/auth_api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Token pair returned by `/api/auth/login` and `/api/auth/refresh-token`.
class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAtUtc,
  });

  final String accessToken;
  final String refreshToken;
  final String expiresAtUtc;

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      expiresAtUtc: json['expiresAtUtc'] as String? ?? '',
    );
  }
}

/// Authenticated user info returned by `/api/auth/me`.
class AuthUser {
  const AuthUser({
    required this.userId,
    required this.email,
    required this.fullName,
    this.profilePicture,
  });

  final String userId;
  final String email;
  final String fullName;
  final String? profilePicture;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      userId: json['userId']?.toString() ?? '',
      email: json['email'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      profilePicture: json['profilePicture'] as String?,
    );
  }
}

/// Exception thrown when an authentication API request fails.
class AuthApiException implements Exception {
  const AuthApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final bool isNetworkError;

  bool get indicatesUnverifiedEmail {
    final lower = message.toLowerCase();
    return lower.contains('not verified') ||
        lower.contains('unverified') ||
        lower.contains('verify your email') ||
        lower.contains('email not confirmed') ||
        lower.contains('not confirmed') ||
        lower.contains('confirm your email');
  }

  @override
  String toString() => message;
}

/// REST API client for authentication endpoints on
/// `https://accessories-eshop.runasp.net/`.
class AuthApiService {
  AuthApiService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        logPrint: (obj) => debugPrint(obj.toString()),
      ),
    );
  }

  static const String baseUrl = 'https://accessories-eshop.runasp.net';

  final Dio _dio;

  // ─── Register ─────────────────────────────────────────────────────────────

  /// `POST /api/auth/register` — returns `204 No Content`.
  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      await _dio.post(
        '/api/auth/register',
        data: {
          'email': email.trim(),
          'password': password,
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
        },
      );
    } on DioException catch (e) {
      throw _mapError(e, fallback: 'Registration failed. Please try again.');
    }
  }

  // ─── Verify Email OTP ─────────────────────────────────────────────────────

  /// `POST /api/auth/verify-email` — returns `204 No Content`.
  Future<void> verifyEmail({
    required String email,
    required String otp,
  }) async {
    try {
      await _dio.post(
        '/api/auth/verify-email',
        data: {
          'email': email.trim(),
          'otp': otp.trim(),
        },
      );
    } on DioException catch (e) {
      throw _mapError(
        e,
        fallback: 'Invalid or expired verification code. Please try again.',
      );
    }
  }

  // ─── Resend OTP ───────────────────────────────────────────────────────────

  /// `POST /api/auth/resend-otp` — returns `200 OK`.
  Future<void> resendOtp({required String email}) async {
    try {
      await _dio.post(
        '/api/auth/resend-otp',
        data: {'email': email.trim()},
      );
    } on DioException catch (e) {
      throw _mapError(
        e,
        fallback: 'Could not resend verification code. Please try again.',
      );
    }
  }

  // ─── Login ────────────────────────────────────────────────────────────────

  /// `POST /api/auth/login` — returns [AuthTokens].
  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/api/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final tokens = AuthTokens.fromJson(data);
        if (tokens.accessToken.isNotEmpty) return tokens;
      }
      throw const AuthApiException('Invalid login response from server.');
    } on DioException catch (e) {
      throw _mapError(
        e,
        fallback: 'Invalid email or password. Please try again.',
      );
    }
  }

  // ─── Refresh Token ────────────────────────────────────────────────────────

  /// `POST /api/auth/refresh-token` — returns new [AuthTokens].
  Future<AuthTokens> refreshToken({required String refreshToken}) async {
    try {
      final response = await _dio.post(
        '/api/auth/refresh-token',
        data: {
          'refreshToken': refreshToken,
          'useCookies': false,
        },
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final tokens = AuthTokens.fromJson(data);
        if (tokens.accessToken.isNotEmpty) return tokens;
      }
      throw const AuthApiException('Invalid refresh token response.');
    } on DioException catch (e) {
      throw _mapError(
        e,
        fallback: 'Your session expired. Please sign in again.',
      );
    }
  }

  // ─── Current User (/me) ───────────────────────────────────────────────────

  /// `GET /api/auth/me` — returns [AuthUser].
  Future<AuthUser> getCurrentUser({required String accessToken}) async {
    try {
      final response = await _dio.get(
        '/api/auth/me',
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return AuthUser.fromJson(data);
      }
      throw const AuthApiException('Invalid user profile response.');
    } on DioException catch (e) {
      throw _mapError(
        e,
        fallback: 'Failed to load account profile. Please try again.',
      );
    }
  }

  // ─── Change Password ──────────────────────────────────────────────────────

  /// `POST /api/auth/change-password` — returns `200 OK`.
  Future<void> changePassword({
    required String accessToken,
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    try {
      await _dio.post(
        '/api/auth/change-password',
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
          'confirmNewPassword': confirmNewPassword,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );
    } on DioException catch (e) {
      throw _mapError(
        e,
        fallback: 'Could not update password. Please check your current password.',
      );
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────

  /// `POST /api/auth/logout` — best-effort server sign out.
  Future<void> logout({String? accessToken}) async {
    try {
      await _dio.post(
        '/api/auth/logout',
        options: accessToken != null && accessToken.isNotEmpty
            ? Options(headers: {'Authorization': 'Bearer $accessToken'})
            : null,
      );
    } on DioException catch (e) {
      debugPrint('Logout API warning: ${e.response?.statusCode} ${e.message}');
    } catch (e) {
      debugPrint('Logout API warning: $e');
    }
  }

  // ─── Error Mapping ────────────────────────────────────────────────────────

  AuthApiException _mapError(DioException e, {required String fallback}) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const AuthApiException(
        'Network error. Please check your internet connection.',
        isNetworkError: true,
      );
    }

    final statusCode = e.response?.statusCode;
    final body = e.response?.data;

    final extracted = _extractMessage(body);
    if (extracted != null && extracted.isNotEmpty) {
      return AuthApiException(extracted, statusCode: statusCode);
    }

    if (statusCode == 401) {
      return AuthApiException(
        'Invalid email or password. Please check your credentials.',
        statusCode: statusCode,
      );
    }
    if (statusCode == 429) {
      return AuthApiException(
        'Too many attempts. Please wait a moment and try again.',
        statusCode: statusCode,
      );
    }

    return AuthApiException(fallback, statusCode: statusCode);
  }

  String? _extractMessage(dynamic body) {
    if (body is String && body.trim().isNotEmpty) {
      return body.trim();
    }
    if (body is Map<String, dynamic>) {
      // ASP.NET validation errors map: { "errors": { "Email": ["..."] } }
      final errors = body['errors'];
      if (errors is Map<String, dynamic> && errors.isNotEmpty) {
        final firstVal = errors.values.first;
        if (firstVal is List && firstVal.isNotEmpty) {
          return firstVal.first.toString();
        }
        if (firstVal != null) return firstVal.toString();
      }
      // ProblemDetails: detail / message / title
      for (final key in ['detail', 'message', 'error', 'title']) {
        final val = body[key];
        if (val is String && val.trim().isNotEmpty) {
          return val.trim();
        }
      }
    }
    return null;
  }
}
