import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../../../../services/firebase_service.dart';

/// Repository handling authentication and user data operations
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseService _firebaseService;

  AuthRepository(this._firebaseService);

  /// Get current auth user
  User? get currentUser => _auth.currentUser;

  /// Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Check if we are using a dummy API key
  bool get _isDummyApi => _firebaseService.isDummyApiKey;

  /// Sign in with email and password
  Future<UserModel> signInWithEmail(String email, String password) async {
    if (_isDummyApi) {
      // Mock Bypass for local prototyping
      await Future.delayed(const Duration(seconds: 1)); // Simulate network
      return UserModel(
        uid: 'mock-user-123',
        email: email,
        displayName: email.split('@')[0],
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );
    }
    
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Login failed. Please try again.');
      }

      // Update last login
      final userData = await _firebaseService.getUserData(credential.user!.uid);
      if (userData != null) {
        await _firebaseService.saveUserData(
          userData.copyWith(lastLoginAt: DateTime.now()),
        );
        return userData;
      }

      // Create user data if it doesn't exist
      final newUser = UserModel(
        uid: credential.user!.uid,
        email: credential.user!.email ?? email,
        displayName: credential.user!.displayName ?? email.split('@')[0],
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );
      await _firebaseService.saveUserData(newUser);
      return newUser;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } catch (e) {
      throw Exception('An unexpected error occurred during sign in: $e');
    }
  }

  /// Sign up with email and password
  Future<UserModel> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    if (_isDummyApi) {
      // Mock Bypass for local prototyping
      await Future.delayed(const Duration(seconds: 1)); // Simulate network
      return UserModel(
        uid: 'mock-user-123',
        email: email,
        displayName: displayName,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Registration failed. Please try again.');
      }

      // Update display name
      await credential.user!.updateDisplayName(displayName);

      // Create user document in Firestore
      final newUser = UserModel(
        uid: credential.user!.uid,
        email: email.trim(),
        displayName: displayName,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );
      await _firebaseService.saveUserData(newUser);
      return newUser;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } catch (e) {
      throw Exception('An unexpected error occurred during sign up: $e');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Get user data from Firestore
  Future<UserModel?> getUserData(String uid) async {
    if (_isDummyApi && uid == 'mock-user-123') {
      return UserModel(
        uid: uid,
        email: 'mockuser@example.com',
        displayName: 'Mock User',
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );
    }
    return await _firebaseService.getUserData(uid);
  }

  /// Stream user data
  Stream<UserModel?> streamUserData(String uid) {
    if (_isDummyApi && uid == 'mock-user-123') {
      return Stream.value(UserModel(
        uid: uid,
        email: 'mockuser@example.com',
        displayName: 'Mock User',
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      ));
    }
    return _firebaseService.streamUserData(uid);
  }

  /// Update user profile
  Future<void> updateProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
  }) async {
    if (_isDummyApi) return;
    
    final updates = <String, dynamic>{};
    if (displayName != null) updates['displayName'] = displayName;
    if (photoUrl != null) updates['photoUrl'] = photoUrl;

    await _firebaseService.updateDocument('users', uid, updates);

    // Also update Firebase Auth profile
    if (displayName != null) {
      await _auth.currentUser?.updateDisplayName(displayName);
    }
    if (photoUrl != null) {
      await _auth.currentUser?.updatePhotoURL(photoUrl);
    }
  }

  /// Send password reset email
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Handle Firebase Auth errors with user-friendly messages
  Exception _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return Exception('No account found with this email.');
      case 'wrong-password':
        return Exception('Incorrect password. Please try again.');
      case 'email-already-in-use':
        return Exception('An account already exists with this email.');
      case 'weak-password':
        return Exception('Password is too weak. Use at least 6 characters.');
      case 'invalid-email':
        return Exception('Please enter a valid email address.');
      case 'too-many-requests':
        return Exception('Too many attempts. Please try again later.');
      case 'user-disabled':
        return Exception('This account has been disabled.');
      case 'channel-error':
        return Exception('Connection error. Please try again later.');
      default:
        debugPrint('FirebaseAuthException code: ${e.code}, message: ${e.message}');
        return Exception('Authentication error: ${e.message}');
    }
  }
}
