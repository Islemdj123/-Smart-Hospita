import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as appwrite_models;

import 'firestore_service.dart';
import 'medical_profile_service.dart';

class AuthServiceEnhanced {
  final Client _client;
  late final Account _account;
  late final Databases _db;

  AuthServiceEnhanced()
      : _client = Client()
          .setEndpoint(AppwriteConfig.endpoint)
          .setProject(AppwriteConfig.projectId) {
    _account = Account(_client);
    _db = Databases(_client);
  }

  /// Sign up with email, password, and username.
  /// Returns null on success, or an error message string on failure.
  /// After successful sign-up, creates a user document in Appwrite Databases.
  Future<String?> signUpWithUsername(
    String email,
    String password,
    String username,
  ) async {
    try {
      if (email.isEmpty || password.isEmpty || username.isEmpty) {
        return 'All fields are required';
      }

      if (password.length < 8) {
        return 'Password must be at least 8 characters';
      }

      final userId = ID.unique();

      await _account.create(
        userId: userId,
        email: email,
        password: password,
      );

      await _account.createEmailPasswordSession(email: email, password: password);

      await _db.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: 'users',
        documentId: userId,
        data: {
          'userId': userId,
          'email': email,
          'username': username,
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
        permissions: [
          Permission.read(Role.user(userId)),
          Permission.update(Role.user(userId)),
          Permission.delete(Role.user(userId)),
        ],
      );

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
      print('Attempting sign in for: $email');
      await _account.createEmailPasswordSession(email: email, password: password);
      print('Sign in successful');
      return null;
    } on AppwriteException catch (e) {
      print('Appwrite sign in error: ${e.message} (Code: ${e.code})');
      return e.message ?? 'Sign in failed';
    } catch (e) {
      print('Unexpected sign in error: $e');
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

  /// Get current user (or null if not authenticated)
  Future<appwrite_models.User?> getCurrentUser() async {
    try {
      final user = await _account.get();
      return user;
    } catch (_) {
      return null;
    }
  }

  /// Get current user's email (or null)
  Future<String?> getCurrentUserEmail() async {
    final user = await getCurrentUser();
    return user?.email;
  }

  /// Get current user's ID (or null)
  Future<String?> getCurrentUserId() async {
    final user = await getCurrentUser();
    return user?.$id;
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

  /// Check if user has completed their medical profile
  Future<bool> hasMedicalProfile(String userId) async {
    try {
      final medicalProfileService = MedicalProfileService();
      return await medicalProfileService.hasMedicalProfile();
    } catch (_) {
      return false;
    }
  }

  /// Get user by ID
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final doc = await _db.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: 'users',
        documentId: userId,
      );
      return doc.data;
    } on AppwriteException catch (e) {
      if (e.code == 404) {
        return null;
      }
      throw Exception('Failed to fetch user: ${e.message}');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Update user username
  Future<void> updateUsername(String userId, String newUsername) async {
    try {
      await _db.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: 'users',
        documentId: userId,
        data: {
          'username': newUsername,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );
    } on AppwriteException catch (e) {
      throw Exception('Failed to update username: ${e.message}');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
