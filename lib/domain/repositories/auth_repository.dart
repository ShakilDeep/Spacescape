import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../../core/utils/failure.dart';

/// Authentication repository interface
abstract class AuthRepository {
  /// Get current authenticated user
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Sign in with email and password
  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Sign up with email and password
  Future<Either<Failure, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  });

  /// Sign in with Google
  Future<Either<Failure, UserEntity>> signInWithGoogle();

  /// Sign in with Apple
  Future<Either<Failure, UserEntity>> signInWithApple();

  /// Sign in with biometrics
  Future<Either<Failure, UserEntity>> signInWithBiometrics();

  /// Sign out
  Future<Either<Failure, void>> signOut();

  /// Send password reset email
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Update user profile
  Future<Either<Failure, UserEntity>> updateProfile({
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
  });

  /// Update user preferences
  Future<Either<Failure, UserEntity>> updatePreferences(UserPreferences preferences);

  /// Delete account
  Future<Either<Failure, void>> deleteAccount();

  /// Check if biometrics are available
  Future<bool> isBiometricsAvailable();

  /// Stream of auth state changes
  Stream<UserEntity?> get authStateChanges;
}
