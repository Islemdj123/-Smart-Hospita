import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as appwrite_models;

import '../models/medical_record.dart';

/// Appwrite configuration placeholders.
/// TODO: Replace the placeholder values with your actual Appwrite project configuration.
class AppwriteConfig {
  static const String endpoint = 'https://fra.cloud.appwrite.io/v1'; // e.g., 'http://localhost/v1' or Appwrite Cloud endpoint
  static const String projectId = '69480f970034e3bf7085';

  // Database/Collections
  static const String databaseId = '6948106b0029be737381';
  static const String collectionMedicalRecordsId = 'medicalrecordsid';
  static const String collectionMedicalDocumentsId = 'medicaldocumentsid';

  // Storage bucket for medical documents
  static const String bucketMedicalDocsId = '69481de6002a464e0989';
}

/// FirestoreService has been re-implemented using Appwrite (Databases + Storage + Account)
/// to keep compatibility with the rest of the app without changing call sites.
class FirestoreService {
  final Client _client;
  late final Databases _db;
  late final Storage _storage;
  late final Account _account;

  FirestoreService()
      : _client = Client()
          .setEndpoint(AppwriteConfig.endpoint)
          .setProject(AppwriteConfig.projectId) {
    _db = Databases(_client);
    _storage = Storage(_client);
    _account = Account(_client);
  }

  Future<String> _getUserId() async {
    try {
      final appwrite_models.SessionList sessions = await _account.listSessions();
      if (sessions.total > 0) {
        final appwrite_models.User user = await _account.get();
        return user.$id;
      }
      return 'anonymous';
    } catch (_) {
      return 'anonymous';
    }
  }

  /// Save a medical record (diagnosis result with clinical input) into Appwrite Databases.
  Future<void> saveMedicalRecord(
    ClinicalData clinicalData,
    DiagnosisResult diagnosisResult,
  ) async {
    try {
      final userId = await _getUserId();

      await _db.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionMedicalRecordsId,
        documentId: ID.unique(),
        data: {
          'patientId': userId,
          'userId': userId,
          'attendingPhysicianId': 'system',
          'diagnosisDate': DateTime.now().toIso8601String(),
          'status': 'completed',
          'clinical_data': jsonEncode(clinicalData.toJson()),
          'diagnosis': diagnosisResult.diagnosis,
          'confidence': diagnosisResult.confidence,
          'note': diagnosisResult.note,
          'timestamp': DateTime.now().toIso8601String(),
        },
        permissions: [
          Permission.read(Role.any()),
          Permission.write(Role.any()),
        ],
      );
    } catch (e) {
      throw Exception('Error saving medical record: $e');
    }
  }

  /// Fetch medical records ordered by timestamp desc (client-side sort for simplicity).
  Future<List<DiagnosisResult>> getMedicalRecords() async {
    try {
      final userId = await _getUserId();

      final res = await _db.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionMedicalRecordsId,
        queries: [
          Query.equal('userId', userId),
          // Appwrite does not guarantee server-side sort across all plans; sort client-side.
        ],
      );

      final results = res.documents.map((doc) {
        final data = doc.data;
        final tsStr = (data['timestamp'] as String?) ?? DateTime.now().toIso8601String();
        return DiagnosisResult(
          diagnosis: (data['diagnosis'] ?? '').toString(),
          confidence: (data['confidence'] as num?)?.toDouble() ?? 0.0,
          note: (data['note'] ?? '').toString(),
          timestamp: DateTime.tryParse(tsStr) ?? DateTime.now(),
        );
      }).toList();

      results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return results;
    } catch (e) {
      throw Exception('Error fetching medical records: $e');
    }
  }

  /// Uploads a medical document from memory (Uint8List bytes) to Appwrite Storage.
  /// Then automatically creates a metadata document in Appwrite Database.
  /// This is the universal method for both Web and Mobile, ensuring web compatibility.
  ///
  /// On Flutter Web, get bytes from FilePickerResult:
  /// ```dart
  /// FilePickerResult? result = await FilePicker.platform.pickFiles(withData: true);
  /// if (result != null && result.files.single.bytes != null) {
  ///   String fileName = result.files.single.name;
  ///   Uint8List fileBytes = result.files.single.bytes!;
  ///   // await firestoreService.uploadMedicalDocument(fileName, fileBytes);
  /// }
  /// ```
  ///
  /// On Mobile, read bytes from the file path:
  /// ```dart
  /// FilePickerResult? result = await FilePicker.platform.pickFiles();
  /// if (result != null && result.files.single.path != null) {
  ///   File file = File(result.files.single.path!);
  ///   Uint8List fileBytes = await file.readAsBytes();
  ///   String fileName = file.path.split('/').last;
  ///   // await firestoreService.uploadMedicalDocument(fileName, fileBytes);
  /// }
  /// ```
  Future<void> uploadMedicalDocument(String fileName, Uint8List bytes) async {
    String? fileIdCreated;
    try {
      print('[Upload] Starting upload for file: $fileName');
      
      // Get userId or 'anonymous'
      final userId = await _getUserId();
      print('[Upload] User ID: $userId');

      // STEP 1: Upload file to Appwrite Storage
      print('[Upload] Uploading file to storage bucket: ${AppwriteConfig.bucketMedicalDocsId}');
      final fileRes = await _storage.createFile(
        bucketId: AppwriteConfig.bucketMedicalDocsId,
        fileId: ID.unique(),
        file: InputFile.fromBytes(
          bytes: bytes,
          filename: fileName,
        ),
      );

      fileIdCreated = fileRes.$id;
      print('[Upload] File uploaded successfully. File ID: $fileIdCreated');

      // Construct a download URL for the file preview/download
      final downloadUrl =
          '${AppwriteConfig.endpoint}/storage/buckets/${AppwriteConfig.bucketMedicalDocsId}/files/$fileIdCreated/download?project=${AppwriteConfig.projectId}';

      // STEP 2: Create metadata document in Appwrite Database
      // This is critical - without this, the file won't appear in the app UI
      print('[Upload] Creating metadata document in database...');
      
      // Use Role.any() for anonymous users so guest can read/write documents
      final permissions = userId == 'anonymous'
          ? [Permission.read(Role.any()), Permission.write(Role.any())]
          : [Permission.read(Role.user(userId)), Permission.write(Role.user(userId))];

      final docData = {
        'userId': userId,
        'fileId': fileIdCreated,           // Store the file ID from storage
        'fileName': fileName,
        'type': getDocumentType(fileName),
        'storageUrl': downloadUrl,         // URL to download/preview file
        'uploadedAt': DateTime.now().toIso8601String(),
        'uploadedBy': userId,
      };

      print('[Upload] Document data: $docData');
      print('[Upload] Permissions: $permissions');

      final dbDoc = await _db.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionMedicalDocumentsId,
        documentId: ID.unique(),
        data: docData,
        permissions: permissions,
      );

      print('[Upload] Metadata document created successfully. Doc ID: ${dbDoc.$id}');
      print('[Upload] Upload complete for file: $fileName');
      
    } on AppwriteException catch (e) {
      print('[Upload ERROR] Appwrite exception: ${e.message} (Code: ${e.code})');
      
      // If file was uploaded but DB failed, provide helpful error
      if (fileIdCreated != null) {
        print('[Upload WARNING] File was uploaded to storage (ID: $fileIdCreated) but metadata save failed.');
        print('[Upload WARNING] You may need to manually clean up this file from storage.');
      }
      
      throw Exception('Upload failed: ${e.message ?? 'Unknown Appwrite error'}');
    } catch (e) {
      print('[Upload ERROR] Unexpected error: $e');
      throw Exception('Upload failed: ${e.toString()}');
    }
  }

  /// List medical documents for the current user.
  /// Fetches metadata from database and generates preview URLs from fileId.
  Future<List<MedicalDocument>> getMedicalDocuments() async {
    try {
      final userId = await _getUserId();
      print('[GetDocs] Fetching documents for user: $userId');

      // Query documents from database where userId matches
      final res = await _db.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionMedicalDocumentsId,
        queries: [
          Query.equal('userId', userId),
        ],
      );

      print('[GetDocs] Found ${res.documents.length} documents in database');

      // Convert database documents to MedicalDocument objects
      final docs = res.documents.map((doc) {
        final data = doc.data;
        final fileId = (data['fileId'] ?? '').toString();
        final fileName = (data['fileName'] ?? '').toString();
        
        // Generate preview URL from fileId if available
        final previewUrl = fileId.isNotEmpty
            ? '${AppwriteConfig.endpoint}/storage/buckets/${AppwriteConfig.bucketMedicalDocsId}/files/$fileId/preview?project=${AppwriteConfig.projectId}&width=200&height=200'
            : '';

        print('[GetDocs] Document: $fileName (ID: ${doc.$id}, FileID: $fileId)');

        return MedicalDocument(
          id: doc.$id,                                          // Database document ID (for deletion)
          fileId: fileId,                                        // Storage file ID
          fileName: fileName,
          type: (data['type'] ?? 'File').toString(),
          storageUrl: (data['storageUrl'] ?? previewUrl).toString(),  // Use stored URL or generate preview
          uploadedAt: DateTime.tryParse((data['uploadedAt'] ?? '').toString()) ?? DateTime.now(),
          uploadedBy: (data['uploadedBy'] ?? '').toString(),
        );
      }).toList();

      // Sort by upload date (newest first)
      docs.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
      
      print('[GetDocs] Successfully fetched ${docs.length} documents');
      return docs;
    } on AppwriteException catch (e) {
      print('[GetDocs ERROR] Appwrite error: ${e.message} (Code: ${e.code})');
      throw Exception('Failed to fetch documents: ${e.message ?? 'Unknown error'}');
    } catch (e) {
      print('[GetDocs ERROR] Unexpected error: $e');
      throw Exception('Error fetching documents: ${e.toString()}');
    }
  }

  /// Delete document metadata from database and the associated file from storage.
  /// This removes both the database record and the actual file.
  Future<void> deleteMedicalDocument(String documentId) async {
    try {
      print('[Delete] Starting deletion of document: $documentId');

      // STEP 1: Fetch document metadata to get fileId
      final doc = await _db.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionMedicalDocumentsId,
        documentId: documentId,
      );

      final fileId = (doc.data['fileId'] ?? '').toString();
      final fileName = (doc.data['fileName'] ?? '').toString();
      print('[Delete] Found document: $fileName (FileID: $fileId)');

      // STEP 2: Delete database document first (metadata)
      print('[Delete] Deleting database document...');
      await _db.deleteDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionMedicalDocumentsId,
        documentId: documentId,
      );
      print('[Delete] Database document deleted');

      // STEP 3: Delete storage file if fileId exists
      if (fileId.isNotEmpty) {
        print('[Delete] Deleting storage file: $fileId');
        try {
          await _storage.deleteFile(
            bucketId: AppwriteConfig.bucketMedicalDocsId,
            fileId: fileId,
          );
          print('[Delete] Storage file deleted');
        } catch (e) {
          print('[Delete WARNING] Failed to delete storage file: $e');
          // Don't throw - document is already deleted from DB
        }
      }

      print('[Delete] Document deletion complete');
    } on AppwriteException catch (e) {
      print('[Delete ERROR] Appwrite error: ${e.message}');
      throw Exception('Failed to delete document: ${e.message ?? 'Unknown error'}');
    } catch (e) {
      print('[Delete ERROR] Unexpected error: $e');
      throw Exception('Error deleting document: ${e.toString()}');
    }
  }

  String getDocumentType(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'pdf':
        return 'PDF Report';
      case 'jpg':
      case 'jpeg':
      case 'png':
        return 'Medical Image';
      case 'doc':
      case 'docx':
        return 'Document';
      default:
        return 'File';
    }
  }
}
