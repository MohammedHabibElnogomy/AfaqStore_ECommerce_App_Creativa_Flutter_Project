// lib/features/auth/cubit/auth_state.dart
import 'package:equatable/equatable.dart';

/// All possible states for the authentication flow.
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any session check.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// An authentication API operation is in progress.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// The user must enter the OTP code sent to [email] to verify their account.
class AuthEmailVerificationRequired extends AuthState {
  final String email;
  final String? displayName;
  final bool isVerifying;
  final bool isResending;

  const AuthEmailVerificationRequired({
    required this.email,
    this.displayName,
    this.isVerifying = false,
    this.isResending = false,
  });

  AuthEmailVerificationRequired copyWith({
    String? email,
    String? displayName,
    bool? isVerifying,
    bool? isResending,
  }) {
    return AuthEmailVerificationRequired(
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      isVerifying: isVerifying ?? this.isVerifying,
      isResending: isResending ?? this.isResending,
    );
  }

  @override
  List<Object?> get props => [email, displayName, isVerifying, isResending];
}

/// Email OTP verification succeeded, and the user should now sign in
/// (emitted only when credentials are not held in memory for auto-login).
class AuthEmailVerified extends AuthState {
  final String email;

  const AuthEmailVerified({required this.email});

  @override
  List<Object?> get props => [email];
}

/// The user is successfully authenticated via the Auth API.
class AuthAuthenticated extends AuthState {
  final String userId;
  final String email;
  final String? displayName;
  final String? profilePicture;

  const AuthAuthenticated({
    required this.userId,
    required this.email,
    this.displayName,
    this.profilePicture,
  });

  @override
  List<Object?> get props => [userId, email, displayName, profilePicture];
}

/// The user is not authenticated.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// An authentication error occurred.
class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}
