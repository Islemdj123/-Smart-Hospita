import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as appwrite_models;

import 'firestore_service.dart';

/// Authentication service using Appwrite Account API
class AuthService {
  final Client _client;
  late final Account _account;

  AuthService()
      : _client = Client()
          .setEndpoint(AppwriteConfig.endpoint)
          .setProject(AppwriteConfig.projectId) {
    _account = Account(_client);
  }

  /// Sign up with email and password.
  /// Returns null on success, or an error message string on failure.
  Future<String?> signUp(String email, String password) async {
    try {
      await _account.create(
        userId: ID.unique(),
        email: email,
        password: password,
      );
      // Auto sign-in after sign-up for convenience
      await _account.createEmailPasswordSession(email: email, password: password);
      return null;
    } on AppwriteException catch (e) {
      return e.message ?? 'Registration failed';
    } catch (e) {
      return e.toString();
    }
  }

  /// Sign in with email and password.
  /// Returns null on success, or an error message string on failure.
  Future<String?> signIn(String email, String password) async {
    try {
      await _account.createEmailPasswordSession(email: email, password: password);
      return null;
    } on AppwriteException catch (e) {
      return e.message ?? 'Sign in failed';
    } catch (e) {
      return e.toString();
    }
  }

  /// Sign in anonymously.
  /// Returns null on success, or an error message string on failure.
  Future<String?> signInAnonymously() async {
    try {
      await _account.createAnonymousSession();
      return null;
    } on AppwriteException catch (e) {
      return e.message ?? 'Anonymous sign in failed';
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    try {
      await _account.deleteSessions();
    } catch (_) {
      // ignore errors on logout
    }
  }

  /// Password recovery requires a valid redirect URL configured in Appwrite.
  /// Replace the URL below with your app's recovery handler.
  Future<void> resetPassword(String email) async {
    try {
      await _account.createRecovery(
        email: email,
        url: 'https://example.com/recovery',
      );
    } on AppwriteException catch (e) {
      throw Exception(e.message ?? 'Password recovery failed');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Get current user (or null if not authenticated)
  Future<appwrite_models.User?> getCurrentUser() async {
    try {
      final user = await _account.get();
      return user;
    } catch (_) {
      return null;
    }
  }

  /// Convenience method to get current user's email (or null)
  Future<String?> getCurrentUserEmail() async {
    final user = await getCurrentUser();
    return user?.email;
  }

  /// Check if there is an active session
  Future<bool> hasActiveSession() async {
    try {
      final sessions = await _account.listSessions();
      return sessions.total > 0;
    } catch (_) {
      return false;
    }
  }
}
