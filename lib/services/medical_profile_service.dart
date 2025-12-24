import 'dart:io';
import 'dart:typed_data';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as appwrite_models;

import '../models/medical_profile_model.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

class MedicalProfileService {
  final Client _client;
  late final Databases _db;
  late final Storage _storage;
  late final Account _account;

  static const String _profileCollectionId = 'userprofiles';
  static const String _profilePhotoBucket = '69481de6002a464e0989';


  MedicalProfileService()
      : _client = Client()
          .setEndpoint(AppwriteConfig.endpoint)
          .setProject(AppwriteConfig.projectId) {
    _db = Databases(_client);
    _storage = Storage(_client);
    _account = Account(_client);
  }

  Future<String> _getUserId() async {
    try {
      final user = await _account.get();
      return user.$id;
    } catch (_) {
      throw Exception('User not authenticated');
    }
  }

  Future<String> _getUsername() async {
    try {
      final user = await _account.get();
      return user.email.split('@')[0];
    } catch (_) {
      return 'user';
    }
  }

  Future<String> _getUserEmail() async {
    try {
      final user = await _account.get();
      return user.email;
    } catch (_) {
      throw Exception('User not authenticated');
    }
  }

  Future<String?> _uploadProfilePhoto(
    String userId,
    File photoFile,
  ) async {
    try {
      final bytes = await photoFile.readAsBytes();
      final fileName = 'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final response = await _storage.createFile(
        bucketId: _profilePhotoBucket,
        fileId: ID.unique(),
        file: InputFile.fromBytes(
          bytes: bytes,
          filename: fileName,
        ),
        permissions: [
          Permission.read(Role.any()),
        ],
      );

      return response.$id;
    } on AppwriteException catch (e) {
      throw Exception('Failed to upload profile photo: ${e.message}');
    } catch (e) {
      throw Exception('Upload error: $e');
    }
  }

  Future<String?> _uploadProfilePhotoFromBytes(
    String userId,
    Uint8List bytes,
  ) async {
    try {
      final fileName = 'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final response = await _storage.createFile(
        bucketId: _profilePhotoBucket,
        fileId: ID.unique(),
        file: InputFile.fromBytes(
          bytes: bytes,
          filename: fileName,
        ),
        permissions: [
          Permission.read(Role.any()),
        ],
      );

      return response.$id;
    } on AppwriteException catch (e) {
      throw Exception('Failed to upload profile photo: ${e.message}');
    } catch (e) {
      throw Exception('Upload error: $e');
    }
  }

  String _getProfilePhotoUrl(String fileId) {
    return '${AppwriteConfig.endpoint}/storage/buckets/$_profilePhotoBucket/files/$fileId/view?project=${AppwriteConfig.projectId}';
  }

  Future<void> saveMedicalProfile(
    MedicalProfile profile, {
    File? photoFile,
    Uint8List? photoBytes,
  }) async {
    try {
      final userId = await _getUserId();
      final username = await _getUsername();
      final email = await _getUserEmail();

      String? photoUrl;
      if (photoFile != null) {
        final fileId = await _uploadProfilePhoto(userId, photoFile);
        if (fileId != null) {
          photoUrl = _getProfilePhotoUrl(fileId);
        }
      } else if (photoBytes != null) {
        final fileId = await _uploadProfilePhotoFromBytes(userId, photoBytes);
        if (fileId != null) {
          photoUrl = _getProfilePhotoUrl(fileId);
        }
      }

      final updatedProfile = profile.copyWith(
        photoUrl: photoUrl ?? profile.photoUrl,
        updatedAt: DateTime.now(),
      );

      await _db.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: _profileCollectionId,
        documentId: userId,
        data: {
          'userId': userId,
          'username': username,
          'email': email,
          'fullName': updatedProfile.fullName,
          'birthDate': updatedProfile.birthDate.toIso8601String(),
          'gender': updatedProfile.gender,
          'bloodGroup': updatedProfile.bloodGroup,
          'height': updatedProfile.height,
          'weight': updatedProfile.weight,
          'emergencyContact': updatedProfile.emergencyContact,
          'photoUrl': photoUrl ?? profile.photoUrl,
          'qrCodeData': updatedProfile.qrCodeData,
          'diseases': updatedProfile.diseases,
          'allergies': updatedProfile.allergies,
        },
        permissions: [
          Permission.read(Role.user(userId)),
          Permission.update(Role.user(userId)),
        ],
      );
    } on AppwriteException catch (e) {
      if (e.code == '409') {
        await updateMedicalProfile(profile, photoFile: photoFile, photoBytes: photoBytes);
      } else {
        throw Exception('Failed to save medical profile: ${e.message}');
      }
    } catch (e) {
      throw Exception('Error saving profile: $e');
    }
  }

  Future<void> updateMedicalProfile(
    MedicalProfile profile, {
    File? photoFile,
    Uint8List? photoBytes,
  }) async {
    try {
      final userId = await _getUserId();

      String? photoUrl = profile.photoUrl;
      if (photoFile != null) {
        final fileId = await _uploadProfilePhoto(userId, photoFile);
        if (fileId != null) {
          photoUrl = _getProfilePhotoUrl(fileId);
        }
      } else if (photoBytes != null) {
        final fileId = await _uploadProfilePhotoFromBytes(userId, photoBytes);
        if (fileId != null) {
          photoUrl = _getProfilePhotoUrl(fileId);
        }
      }

      final updatedProfile = profile.copyWith(
        photoUrl: photoUrl ?? profile.photoUrl,
        updatedAt: DateTime.now(),
      );

      await _db.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: _profileCollectionId,
        documentId: userId,
        data: {
          'fullName': updatedProfile.fullName,
          'birthDate': updatedProfile.birthDate.toIso8601String(),
          'gender': updatedProfile.gender,
          'bloodGroup': updatedProfile.bloodGroup,
          'height': updatedProfile.height,
          'weight': updatedProfile.weight,
          'emergencyContact': updatedProfile.emergencyContact,
          'photoUrl': photoUrl ?? profile.photoUrl,
          'qrCodeData': updatedProfile.qrCodeData,
          'diseases': updatedProfile.diseases,
          'allergies': updatedProfile.allergies,
        },
      );
    } on AppwriteException catch (e) {
      throw Exception('Failed to update medical profile: ${e.message}');
    } catch (e) {
      throw Exception('Error updating profile: $e');
    }
  }

  Future<MedicalProfile?> getMedicalProfile() async {
    try {
      final userId = await _getUserId();

      final doc = await _db.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: _profileCollectionId,
        documentId: userId,
      );

      return MedicalProfile.fromJson(doc.data);
    } on AppwriteException catch (e) {
      if (e.code == '404') {
        return null;
      }
      throw Exception('Failed to fetch medical profile: ${e.message}');
    } catch (e) {
      throw Exception('Error fetching profile: $e');
    }
  }

  Future<UserModel?> getUserWithProfile() async {
    try {
      final userId = await _getUserId();
      final user = await _account.get();

      final doc = await _db.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: _profileCollectionId,
        documentId: userId,
      );

      final medicalProfile = MedicalProfile.fromJson(doc.data);

      return UserModel(
        id: user.$id,
        email: user.email,
        username: doc.data['username'] ?? user.email.split('@')[0],
        medicalProfile: medicalProfile,
        photoUrl: doc.data['photoUrl'],
        createdAt: DateTime.now(),
      );
    } on AppwriteException catch (e) {
      if (e.code == '404') {
        final user = await _account.get();
        return UserModel(
          id: user.$id,
          email: user.email,
          username: user.email.split('@')[0],
          createdAt: DateTime.now(),
        );
      }
      throw Exception('Failed to fetch user profile: ${e.message}');
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }

  Future<void> deleteProfilePhoto() async {
    try {
      final userId = await _getUserId();
      final profile = await getMedicalProfile();

      if (profile?.photoUrl != null) {
        await _db.updateDocument(
          databaseId: AppwriteConfig.databaseId,
          collectionId: _profileCollectionId,
          documentId: userId,
          data: {
            'photoUrl': null,
          },
        );
      }
    } catch (e) {
      throw Exception('Error deleting photo: $e');
    }
  }

  Future<bool> hasMedicalProfile() async {
    try {
      final profile = await getMedicalProfile();
      return profile != null && profile.fullName.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
