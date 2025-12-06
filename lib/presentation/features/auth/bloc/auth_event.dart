import 'package:equatable/equatable.dart';
import '../../../../domain/entities/user_entity.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Check initial auth state
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Sign in with email
class AuthSignInWithEmailRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthSignInWithEmailRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

/// Sign up with email
class AuthSignUpWithEmailRequested extends AuthEvent {
  final String email;
  final String password;
  final String? displayName;

  const AuthSignUpWithEmailRequested({
    required this.email,
    required this.password,
    this.displayName,
  });

  @override
  List<Object?> get props => [email, password, displayName];
}

/// Sign in with Google
class AuthSignInWithGoogleRequested extends AuthEvent {
  const AuthSignInWithGoogleRequested();
}

/// Sign in with Apple
class AuthSignInWithAppleRequested extends AuthEvent {
  const AuthSignInWithAppleRequested();
}

/// Sign in with biometrics
class AuthSignInWithBiometricsRequested extends AuthEvent {
  const AuthSignInWithBiometricsRequested();
}

/// Sign out
class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

/// Send password reset email
class AuthPasswordResetRequested extends AuthEvent {
  final String email;

  const AuthPasswordResetRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

/// Update user profile
class AuthProfileUpdateRequested extends AuthEvent {
  final String? displayName;
  final String? photoUrl;
  final String? phoneNumber;

  const AuthProfileUpdateRequested({
    this.displayName,
    this.photoUrl,
    this.phoneNumber,
  });

  @override
  List<Object?> get props => [displayName, photoUrl, phoneNumber];
}

/// Update user preferences
class AuthPreferencesUpdateRequested extends AuthEvent {
  final UserPreferences preferences;

  const AuthPreferencesUpdateRequested({required this.preferences});

  @override
  List<Object?> get props => [preferences];
}

/// Clear auth error
class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}
