import 'package:dartz/dartz.dart';
import '../../core/utils/failure.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

/// Implementation of AuthRepository
/// TODO: Implement with Firebase Auth
class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    // TODO: Implement Firebase Auth check
    return const Right(null);
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    // TODO: Implement Firebase Auth
    await Future.delayed(const Duration(seconds: 1));
    return Right(UserEntity(
      id: '1',
      email: email,
      displayName: 'Demo User',
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    // TODO: Implement Firebase Auth
    await Future.delayed(const Duration(seconds: 1));
    return Right(UserEntity(
      id: '1',
      email: email,
      displayName: displayName,
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    // TODO: Implement Google Sign In
    await Future.delayed(const Duration(seconds: 1));
    return Right(UserEntity(
      id: '1',
      email: 'google@example.com',
      displayName: 'Google User',
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithApple() async {
    // TODO: Implement Apple Sign In
    await Future.delayed(const Duration(seconds: 1));
    return Right(UserEntity(
      id: '1',
      email: 'apple@example.com',
      displayName: 'Apple User',
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithBiometrics() async {
    // TODO: Implement Biometric Auth
    return const Left(AuthFailure(message: 'Biometrics not configured'));
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    // TODO: Implement Firebase Auth sign out
    await Future.delayed(const Duration(milliseconds: 500));
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    // TODO: Implement Firebase Auth
    await Future.delayed(const Duration(seconds: 1));
    return const Right(null);
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
  }) async {
    // TODO: Implement Firebase Auth
    return Right(UserEntity(
      id: '1',
      email: 'user@example.com',
      displayName: displayName,
      photoUrl: photoUrl,
      phoneNumber: phoneNumber,
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<Either<Failure, UserEntity>> updatePreferences(UserPreferences preferences) async {
    // TODO: Implement
    return Right(UserEntity(
      id: '1',
      email: 'user@example.com',
      createdAt: DateTime.now(),
      preferences: preferences,
    ));
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    // TODO: Implement
    return const Right(null);
  }

  @override
  Future<bool> isBiometricsAvailable() async {
    // TODO: Check device biometrics capability
    return false;
  }

  @override
  Stream<UserEntity?> get authStateChanges {
    // TODO: Implement Firebase Auth state stream
    return Stream.value(null);
  }
}
