import 'dart:convert';
import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:local_auth/local_auth.dart';
import 'package:crypto/crypto.dart';
import '../../core/utils/failure.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

/// Implementation of AuthRepository using Firebase Auth
class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final LocalAuthentication _localAuth = LocalAuthentication();

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        return Right(_mapFirebaseUserToEntity(user));
      }
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure(message: 'Failed to get current user: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (userCredential.user != null) {
        return Right(_mapFirebaseUserToEntity(userCredential.user!));
      } else {
        return Left(AuthFailure(message: 'Sign in failed: No user returned'));
      }
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthExceptionToFailure(e));
    } catch (e) {
      return Left(AuthFailure(message: 'Sign in failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Update display name if provided
      if (displayName != null && userCredential.user != null) {
        await userCredential.user!.updateDisplayName(displayName);
      }
      
      if (userCredential.user != null) {
        return Right(_mapFirebaseUserToEntity(userCredential.user!));
      } else {
        return Left(AuthFailure(message: 'Sign up failed: No user returned'));
      }
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthExceptionToFailure(e));
    } catch (e) {
      return Left(AuthFailure(message: 'Sign up failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        return Left(AuthFailure(message: 'Google sign in aborted'));
      }
      
      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      // Sign in to Firebase with the Google credential
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      
      if (userCredential.user != null) {
        return Right(_mapFirebaseUserToEntity(userCredential.user!));
      } else {
        return Left(AuthFailure(message: 'Google sign in failed: No user returned'));
      }
    } catch (e) {
      return Left(AuthFailure(message: 'Google sign in failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithApple() async {
    try {
      // Check if we're on a platform that supports Apple Sign In
      if (!await SignInWithApple.isAvailable()) {
        return Left(AuthFailure(message: 'Apple Sign In is not available on this platform'));
      }
      
      // To prevent replay attacks with the credential returned from Apple, we
      // include a nonce in the credential request.
      final rawNonce = generateNonce();
      final nonce = sha256ofString(rawNonce);
      
      // Request credential for the currently signed in Apple account.
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );
      
      // Create an `OAuthCredential` from the credential returned by Apple.
      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
      );
      
      // Sign in to Firebase with the OAuth provider credential.
      final userCredential = await _firebaseAuth.signInWithCredential(oauthCredential);
      
      if (userCredential.user != null) {
        return Right(_mapFirebaseUserToEntity(userCredential.user!));
      } else {
        return Left(AuthFailure(message: 'Apple sign in failed: No user returned'));
      }
    } on SignInWithAppleAuthorizationException catch (e) {
      return Left(AuthFailure(message: 'Apple sign in failed: ${e.message}'));
    } catch (e) {
      return Left(AuthFailure(message: 'Apple sign in failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithBiometrics() async {
    try {
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Scan your fingerprint to authenticate',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      
      if (didAuthenticate) {
        // For biometric auth, we would typically use it to unlock a stored credential
        // For simplicity in this implementation, we'll return the current user
        final currentUser = await getCurrentUser();
        return currentUser.fold(
          (failure) => Left(failure),
          (user) => user != null 
            ? Right(user) 
            : Left(AuthFailure(message: 'No authenticated user found')),
        );
      } else {
        return Left(AuthFailure(message: 'Biometric authentication failed'));
      }
    } catch (e) {
      return Left(AuthFailure(message: 'Biometric authentication error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _firebaseAuth.signOut();
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure(message: 'Sign out failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthExceptionToFailure(e));
    } catch (e) {
      return Left(AuthFailure(message: 'Failed to send password reset email: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      
      if (user == null) {
        return Left(AuthFailure(message: 'No authenticated user found'));
      }
      
      // Update profile information
      await user.updateProfile(
        displayName: displayName,
        photoURL: photoUrl,
      );
      
      // Update phone number if provided
      // Note: In a real implementation, you'd need to verify the phone number first
      // This is a simplified implementation for demonstration purposes
      
      // Reload user to get updated information
      await user.reload();
      
      return Right(_mapFirebaseUserToEntity(_firebaseAuth.currentUser!));
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthExceptionToFailure(e));
    } catch (e) {
      return Left(AuthFailure(message: 'Failed to update profile: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updatePreferences(UserPreferences preferences) async {
    try {
      final user = _firebaseAuth.currentUser;
      
      if (user == null) {
        return Left(AuthFailure(message: 'No authenticated user found'));
      }
      
      // In a real implementation, you would save preferences to Firestore or another database
      // For now, we'll just return the current user with updated preferences
      final currentUserEntity = _mapFirebaseUserToEntity(user);
      final updatedUserEntity = currentUserEntity.copyWith(preferences: preferences);
      
      return Right(updatedUserEntity);
    } catch (e) {
      return Left(AuthFailure(message: 'Failed to update preferences: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      final user = _firebaseAuth.currentUser;
      
      if (user == null) {
        return Left(AuthFailure(message: 'No authenticated user found'));
      }
      
      await user.delete();
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthExceptionToFailure(e));
    } catch (e) {
      return Left(AuthFailure(message: 'Failed to delete account: ${e.toString()}'));
    }
  }

  @override
  Future<bool> isBiometricsAvailable() async {
    try {
      return await _localAuth.isAvailable();
    } catch (e) {
      return false;
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map((user) {
      return user != null ? _mapFirebaseUserToEntity(user) : null;
    });
  }

  /// Maps Firebase User to UserEntity
  UserEntity _mapFirebaseUserToEntity(User user) {
    return UserEntity(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      phoneNumber: user.phoneNumber,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
      lastLoginAt: user.metadata.lastSignInTime,
      emailVerified: user.emailVerified,
    );
  }

  /// Maps FirebaseAuthException to appropriate Failure
  Failure _mapFirebaseAuthExceptionToFailure(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return AuthFailure(message: 'The email address is badly formatted.', code: e.code);
      case 'user-disabled':
        return AuthFailure(message: 'The user account has been disabled.', code: e.code);
      case 'user-not-found':
        return AuthFailure(message: 'There is no user record corresponding to this email.', code: e.code);
      case 'wrong-password':
        return AuthFailure(message: 'The password is invalid.', code: e.code);
      case 'email-already-in-use':
        return AuthFailure(message: 'The email address is already in use by another account.', code: e.code);
      case 'operation-not-allowed':
        return AuthFailure(message: 'Email/password accounts are not enabled.', code: e.code);
      case 'weak-password':
        return AuthFailure(message: 'The password must be 6 characters long or more.', code: e.code);
      default:
        return AuthFailure(message: e.message ?? 'An unknown error occurred.', code: e.code);
    }
  }

  /// Generates a cryptographically secure nonce
  String generateNonce([int length = 32]) {
    final charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  /// SHA256 hash of a string
  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
