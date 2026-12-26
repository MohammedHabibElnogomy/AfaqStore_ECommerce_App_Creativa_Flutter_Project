// lib/core/utils/shared_prefs_helper.dart
import 'package:shared_preferences/shared_preferences.dart';

/// Helper class for all SharedPreferences operations.
/// Handles onboarding state, login persistence, and theme mode.
class SharedPrefsHelper {
  final SharedPreferences _prefs;
  static SharedPrefsHelper? _instance;

  SharedPrefsHelper._(this._prefs);

  /// Must be called once at app startup (before runApp).
  static Future<SharedPrefsHelper> init() async {
    final prefs = await SharedPreferences.getInstance();
    _instance = SharedPrefsHelper._(prefs);
    return _instance!;
  }

  /// Global instance accessor.
  static SharedPrefsHelper get instance => _instance!;

  // ─── Onboarding ─────────────────────────────────────────────────────────────

  /// Returns true if the user hasn't seen onboarding yet (first launch).
  bool isFirstLaunch() => !(_prefs.getBool('onboarding_seen') ?? false);

  /// Returns true if onboarding has been seen.
  static bool get hasSeenOnboarding =>
      _instance?._prefs.getBool('onboarding_seen') ?? false;

  /// Marks the onboarding screens as seen.
  Future<void> setOnboardingSeen() async =>
      await _prefs.setBool('onboarding_seen', true);

  /// Static convenience method to mark onboarding as seen.
  static Future<void> markOnboardingSeen() async =>
      await _instance?.setOnboardingSeen();

  // ─── Login State ────────────────────────────────────────────────────────────

  /// Returns true if a user session was previously persisted.
  bool isLoggedIn() => _prefs.getBool('user_logged_in') ?? false;

  /// Persists login state.
  Future<void> setLoggedIn(bool value) async =>
      await _prefs.setBool('user_logged_in', value);

  /// Clears login state on logout.
  Future<void> clearLoginState() async =>
      await _prefs.remove('user_logged_in');

  // ─── Auth API Session ───────────────────────────────────────────────────────

  static const String _keyAccessToken = 'auth_access_token';
  static const String _keyRefreshToken = 'auth_refresh_token';
  static const String _keyExpiresAtUtc = 'auth_expires_at_utc';
  static const String _keyUserId = 'auth_user_id';
  static const String _keyUserEmail = 'auth_user_email';
  static const String _keyUserFullName = 'auth_user_full_name';
  static const String _keyUserProfilePicture = 'auth_user_profile_picture';

  /// Persists API tokens and optional user metadata.
  Future<void> saveAuthSession({
    required String accessToken,
    required String refreshToken,
    required String expiresAtUtc,
    String? userId,
    String? email,
    String? fullName,
    String? profilePicture,
  }) async {
    await _prefs.setString(_keyAccessToken, accessToken);
    await _prefs.setString(_keyRefreshToken, refreshToken);
    await _prefs.setString(_keyExpiresAtUtc, expiresAtUtc);
    await _prefs.setBool('user_logged_in', true);

    if (userId != null) await _prefs.setString(_keyUserId, userId);
    if (email != null) await _prefs.setString(_keyUserEmail, email);
    if (fullName != null) await _prefs.setString(_keyUserFullName, fullName);
    if (profilePicture != null) {
      await _prefs.setString(_keyUserProfilePicture, profilePicture);
    } else {
      await _prefs.remove(_keyUserProfilePicture);
    }
  }

  /// Updates cached user profile metadata without touching tokens.
  Future<void> saveAuthUser({
    required String userId,
    required String email,
    required String fullName,
    String? profilePicture,
  }) async {
    await _prefs.setString(_keyUserId, userId);
    await _prefs.setString(_keyUserEmail, email);
    await _prefs.setString(_keyUserFullName, fullName);
    if (profilePicture != null) {
      await _prefs.setString(_keyUserProfilePicture, profilePicture);
    } else {
      await _prefs.remove(_keyUserProfilePicture);
    }
  }

  String? getAccessToken() => _prefs.getString(_keyAccessToken);
  String? getRefreshToken() => _prefs.getString(_keyRefreshToken);
  String? getExpiresAtUtc() => _prefs.getString(_keyExpiresAtUtc);
  String? getUserId() => _prefs.getString(_keyUserId);
  String? getUserEmail() => _prefs.getString(_keyUserEmail);
  String? getUserFullName() => _prefs.getString(_keyUserFullName);
  String? getUserProfilePicture() => _prefs.getString(_keyUserProfilePicture);

  bool hasSavedSession() {
    final access = getAccessToken();
    final refresh = getRefreshToken();
    return (access != null && access.isNotEmpty) ||
        (refresh != null && refresh.isNotEmpty);
  }

  /// Clears all saved auth tokens and user profile fields.
  Future<void> clearAuthSession() async {
    await _prefs.remove(_keyAccessToken);
    await _prefs.remove(_keyRefreshToken);
    await _prefs.remove(_keyExpiresAtUtc);
    await _prefs.remove(_keyUserId);
    await _prefs.remove(_keyUserEmail);
    await _prefs.remove(_keyUserFullName);
    await _prefs.remove(_keyUserProfilePicture);
    await _prefs.remove('user_logged_in');
  }

  // ─── Theme Mode ─────────────────────────────────────────────────────────────

  /// Returns true if dark mode is enabled.
  bool isDarkMode() => _prefs.getBool('dark_mode') ?? false;

  /// Persists the dark mode preference.
  Future<void> setDarkMode(bool isDark) async =>
      await _prefs.setBool('dark_mode', isDark);
}

