// lib/features/auth/cubit/auth_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/shared_prefs_helper.dart';
import '../../../data/services/auth_api_service.dart';
import 'auth_state.dart';

/// Cubit managing authentication against `https://accessories-eshop.runasp.net/`
/// with local token persistence via [SharedPrefsHelper].
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthApiService authApiService,
    required SharedPrefsHelper prefsHelper,
  })  : _authApi = authApiService,
        _prefs = prefsHelper,
        super(const AuthInitial());

  final AuthApiService _authApi;
  final SharedPrefsHelper _prefs;

  // Held in memory only so we can seamlessly log the user in right after
  // `POST /api/auth/verify-email` succeeds (that endpoint returns 204).
  String? _pendingEmail;
  String? _pendingPassword;
  String? _pendingDisplayName;

  /// Checks persisted tokens on startup, refreshing if expired, and fetches `/me`.
  Future<void> checkAuthStatus() async {
    final accessToken = _prefs.getAccessToken();
    final refreshToken = _prefs.getRefreshToken();

    if ((accessToken == null || accessToken.isEmpty) &&
        (refreshToken == null || refreshToken.isEmpty)) {
      emit(const AuthUnauthenticated());
      return;
    }

    var activeToken = accessToken ?? '';

    try {
      // Refresh proactively when access token is missing or about to expire.
      if (activeToken.isEmpty || _isTokenExpiredOrExpiring()) {
        if (refreshToken == null || refreshToken.isEmpty) {
          await _prefs.clearAuthSession();
          emit(const AuthUnauthenticated());
          return;
        }
        final refreshed = await _authApi.refreshToken(refreshToken: refreshToken);
        activeToken = refreshed.accessToken;
        await _prefs.saveAuthSession(
          accessToken: refreshed.accessToken,
          refreshToken: refreshed.refreshToken,
          expiresAtUtc: refreshed.expiresAtUtc,
        );
      }

      AuthUser user;
      try {
        user = await _authApi.getCurrentUser(accessToken: activeToken);
      } on AuthApiException catch (e) {
        if (e.statusCode == 401 &&
            refreshToken != null &&
            refreshToken.isNotEmpty) {
          final refreshed =
              await _authApi.refreshToken(refreshToken: refreshToken);
          activeToken = refreshed.accessToken;
          await _prefs.saveAuthSession(
            accessToken: refreshed.accessToken,
            refreshToken: refreshed.refreshToken,
            expiresAtUtc: refreshed.expiresAtUtc,
          );
          user = await _authApi.getCurrentUser(accessToken: activeToken);
        } else {
          rethrow;
        }
      }

      await _prefs.saveAuthUser(
        userId: user.userId,
        email: user.email,
        fullName: user.fullName,
        profilePicture: user.profilePicture,
      );

      emit(AuthAuthenticated(
        userId: user.userId,
        email: user.email,
        displayName: user.fullName.isNotEmpty ? user.fullName : null,
        profilePicture: user.profilePicture,
      ));
    } on AuthApiException catch (e) {
      if (e.isNetworkError && _prefs.getUserId() != null) {
        // Offline fallback using cached profile data.
        emit(AuthAuthenticated(
          userId: _prefs.getUserId() ?? '',
          email: _prefs.getUserEmail() ?? '',
          displayName: _prefs.getUserFullName(),
          profilePicture: _prefs.getUserProfilePicture(),
        ));
      } else {
        await _prefs.clearAuthSession();
        emit(const AuthUnauthenticated());
      }
    } catch (_) {
      await _prefs.clearAuthSession();
      emit(const AuthUnauthenticated());
    }
  }

  bool _isTokenExpiredOrExpiring() {
    final expiresRaw = _prefs.getExpiresAtUtc();
    if (expiresRaw == null || expiresRaw.isEmpty) return false;
    final expires = DateTime.tryParse(expiresRaw)?.toUtc();
    if (expires == null) return false;
    return DateTime.now().toUtc().isAfter(
          expires.subtract(const Duration(seconds: 30)),
        );
  }

  // ─── Sign In ──────────────────────────────────────────────────────────────

  /// Signs in via `POST /api/auth/login` and loads user profile via `/api/auth/me`.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    final trimmedEmail = email.trim();
    try {
      await _completeLogin(email: trimmedEmail, password: password);
    } on AuthApiException catch (e) {
      if (e.indicatesUnverifiedEmail) {
        _pendingEmail = trimmedEmail;
        _pendingPassword = password;
        _pendingDisplayName = null;
        try {
          await _authApi.resendOtp(email: trimmedEmail);
        } catch (_) {
          // Still take the user to the OTP screen so they can retry resend.
        }
        emit(AuthEmailVerificationRequired(email: trimmedEmail));
      } else {
        emit(AuthError(message: e.message));
      }
    } catch (_) {
      emit(const AuthError(
        message: 'An unexpected error occurred. Please try again.',
      ));
    }
  }

  // ─── Register ─────────────────────────────────────────────────────────────

  /// Registers a new user via `POST /api/auth/register`.
  /// Splits [displayName] into `firstName` and `lastName` as required by the API.
  Future<void> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    emit(const AuthLoading());
    final trimmedEmail = email.trim();
    final parts = (displayName ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    final firstName = parts.isNotEmpty ? parts.first : trimmedEmail.split('@').first;
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : firstName;

    try {
      await _authApi.register(
        email: trimmedEmail,
        password: password,
        firstName: firstName,
        lastName: lastName,
      );
      _pendingEmail = trimmedEmail;
      _pendingPassword = password;
      _pendingDisplayName =
          (displayName?.trim().isNotEmpty ?? false) ? displayName!.trim() : null;

      emit(AuthEmailVerificationRequired(
        email: trimmedEmail,
        displayName: _pendingDisplayName,
      ));
    } on AuthApiException catch (e) {
      emit(AuthError(message: e.message));
    } catch (_) {
      emit(const AuthError(
        message: 'An unexpected error occurred. Please try again.',
      ));
    }
  }

  // ─── Verify Email OTP ─────────────────────────────────────────────────────

  /// Verifies the numeric OTP via `POST /api/auth/verify-email`.
  /// Automatically logs the user in when their password is held in memory.
  Future<bool> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    final targetEmail = email.trim();
    final current = state is AuthEmailVerificationRequired
        ? state as AuthEmailVerificationRequired
        : AuthEmailVerificationRequired(
            email: targetEmail,
            displayName: _pendingDisplayName,
          );

    emit(current.copyWith(isVerifying: true));
    try {
      await _authApi.verifyEmail(email: targetEmail, otp: otp.trim());

      final savedPassword =
          (_pendingEmail?.toLowerCase() == targetEmail.toLowerCase())
              ? _pendingPassword
              : null;

      if (savedPassword != null) {
        try {
          await _completeLogin(
            email: targetEmail,
            password: savedPassword,
            fallbackDisplayName: _pendingDisplayName,
          );
          _clearPendingCredentials();
          return true;
        } catch (_) {
          // Verification succeeded even if auto-login failed; send user to login.
          _clearPendingCredentials();
          emit(AuthEmailVerified(email: targetEmail));
          return true;
        }
      }

      _clearPendingCredentials();
      emit(AuthEmailVerified(email: targetEmail));
      return true;
    } on AuthApiException catch (e) {
      emit(AuthError(message: e.message));
      emit(current.copyWith(isVerifying: false));
      return false;
    } catch (_) {
      emit(const AuthError(
        message: 'Unable to verify code. Please try again.',
      ));
      emit(current.copyWith(isVerifying: false));
      return false;
    }
  }

  // ─── Resend OTP ───────────────────────────────────────────────────────────

  /// Requests a new OTP code via `POST /api/auth/resend-otp`.
  Future<bool> resendOtp({required String email}) async {
    final targetEmail = email.trim();
    final current = state is AuthEmailVerificationRequired
        ? state as AuthEmailVerificationRequired
        : AuthEmailVerificationRequired(
            email: targetEmail,
            displayName: _pendingDisplayName,
          );

    emit(current.copyWith(isResending: true));
    try {
      await _authApi.resendOtp(email: targetEmail);
      emit(current.copyWith(isResending: false));
      return true;
    } on AuthApiException catch (e) {
      emit(AuthError(message: e.message));
      emit(current.copyWith(isResending: false));
      return false;
    } catch (_) {
      emit(const AuthError(
        message: 'Failed to resend verification code. Please try again.',
      ));
      emit(current.copyWith(isResending: false));
      return false;
    }
  }

  /// Cancels an in-progress OTP verification and clears in-memory credentials.
  void cancelPendingVerification() {
    _clearPendingCredentials();
    emit(const AuthUnauthenticated());
  }

  // ─── Change Password ──────────────────────────────────────────────────────

  /// Updates the signed-in user's password via `POST /api/auth/change-password`.
  /// Returns `null` on success, or an error message string on failure.
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    final accessToken = _prefs.getAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      return 'You must be signed in to change your password.';
    }
    try {
      await _authApi.changePassword(
        accessToken: accessToken,
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmNewPassword: confirmNewPassword,
      );
      return null;
    } on AuthApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update password. Please try again.';
    }
  }

  // ─── Sign Out ─────────────────────────────────────────────────────────────

  /// Calls `POST /api/auth/logout` (best-effort) and clears local tokens.
  Future<void> signOut() async {
    final accessToken = _prefs.getAccessToken();
    _clearPendingCredentials();
    await _authApi.logout(accessToken: accessToken);
    await _prefs.clearAuthSession();
    emit(const AuthUnauthenticated());
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  Future<void> _completeLogin({
    required String email,
    required String password,
    String? fallbackDisplayName,
  }) async {
    final tokens = await _authApi.login(email: email, password: password);
    AuthUser? user;
    try {
      user = await _authApi.getCurrentUser(accessToken: tokens.accessToken);
    } catch (_) {
      // Login succeeded; proceed with fallback profile if /me fails briefly.
    }

    final resolvedUserId = user?.userId ?? '';
    final resolvedEmail =
        (user?.email.isNotEmpty ?? false) ? user!.email : email;
    final resolvedName = (user?.fullName.isNotEmpty ?? false)
        ? user!.fullName
        : (fallbackDisplayName ?? '');

    await _prefs.saveAuthSession(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      expiresAtUtc: tokens.expiresAtUtc,
      userId: resolvedUserId,
      email: resolvedEmail,
      fullName: resolvedName,
      profilePicture: user?.profilePicture,
    );

    emit(AuthAuthenticated(
      userId: resolvedUserId,
      email: resolvedEmail,
      displayName: resolvedName.isNotEmpty ? resolvedName : null,
      profilePicture: user?.profilePicture,
    ));
  }

  void _clearPendingCredentials() {
    _pendingEmail = null;
    _pendingPassword = null;
    _pendingDisplayName = null;
  }
}
