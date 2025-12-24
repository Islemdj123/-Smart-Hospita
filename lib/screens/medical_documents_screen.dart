import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';
import 'dart:typed_data';
import '../models/medical_record.dart';
import '../services/firestore_service.dart';
import '../widgets/index.dart';

class MedicalDocumentsScreen extends StatefulWidget {
  const MedicalDocumentsScreen({Key? key}) : super(key: key);

  @override
  State<MedicalDocumentsScreen> createState() => _MedicalDocumentsScreenState();
}

class _MedicalDocumentsScreenState extends State<MedicalDocumentsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<MedicalDocument>> _documentsFuture;
  bool _isUploading = false;
  String? _debugMessage;

  @override
  void initState() {
    super.initState();
    _documentsFuture = _firestoreService.getMedicalDocuments();
  }

  /// Handles file picking and upload with comprehensive error handling
  /// After file upload to storage, automatically creates metadata in database
  Future<void> _pickAndUploadFile() async {
    try {
      print('[UI] Starting file picker...');
      
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
        withData: kIsWeb,  // Request bytes on web (critical for Flutter Web)
      );

      if (result == null) {
        print('[UI] File selection cancelled by user');
        return;
      }

      final fileName = result.files.single.name;
      print('[UI] File selected: $fileName (Size: ${result.files.single.size} bytes)');

      setState(() => _isUploading = true);

      // Handle both web and mobile platforms
      Uint8List bytes;
      if (kIsWeb) {
        // Flutter Web: Use bytes directly from FilePicker
        final pickedBytes = result.files.single.bytes;
        if (pickedBytes == null) {
          throw Exception('Failed to read file bytes on web. Ensure "withData: true" is set.');
        }
        bytes = pickedBytes;
        print('[UI] Using bytes from FilePicker (Web platform)');
      } else {
        // Mobile: Read bytes from file path
        final filePath = result.files.single.path;
        if (filePath == null) {
          throw Exception('File path not available on mobile platform');
        }
        final file = File(filePath);
        bytes = await file.readAsBytes();
        print('[UI] Read bytes from file path (Mobile platform)');
      }

      print('[UI] Uploading file: $fileName (${bytes.length} bytes)');

      // This function:
      // 1. Uploads file to Appwrite Storage
      // 2. Creates metadata document in Appwrite Database
      await _firestoreService.uploadMedicalDocument(fileName, bytes);

      print('[UI] Upload completed successfully');

      // Refresh the documents list to show the newly uploaded file
      // This fetches from the database collection "medical_documents"
      setState(() {
        _documentsFuture = _firestoreService.getMedicalDocuments();
        _isUploading = false;
        _debugMessage = 'Document uploaded and saved successfully!';
      });

      // Clear debug message after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() => _debugMessage = null);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✓ Document uploaded successfully'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('[UI ERROR] Upload failed: $e');
      setState(() {
        _isUploading = false;
        _debugMessage = 'Error: ${e.toString()}';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Deletes a document from both database and storage
  Future<void> _deleteDocument(String documentId) async {
    try {
      print('[UI] Deleting document: $documentId');
      
      await _firestoreService.deleteMedicalDocument(documentId);
      
      print('[UI] Document deleted successfully, refreshing list...');
      
      // Refresh the documents list
      setState(() {
        _documentsFuture = _firestoreService.getMedicalDocuments();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✓ Document deleted'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('[UI ERROR] Delete failed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delete failed: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Documents'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upload Documents',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Upload X-rays, reports, and other medical documents',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _isUploading ? null : _pickAndUploadFile,
                          icon: _isUploading
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Icon(Icons.cloud_upload_outlined),
                          label: Text(
                            _isUploading ? 'Uploading...' : 'Choose Document',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                        if (_debugMessage != null) ...[
                          const SizedBox(height: 12),
                          AlertBox(
                            message: _debugMessage!,
                            type: _debugMessage!.startsWith('Error')
                                ? AlertType.error
                                : AlertType.success,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<MedicalDocument>>(
              future: _documentsFuture,
              builder: (context, snapshot) {
                // Loading state
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading documents...'),
                      ],
                    ),
                  );
                }

                // Error state - show detailed error message
                if (snapshot.hasError) {
                  print('[UI ERROR] FutureBuilder error: ${snapshot.error}');
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Failed to load documents',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red.shade700,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                _documentsFuture = _firestoreService.getMedicalDocuments();
                              });
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Data received
                final documents = snapshot.data ?? [];

                // Empty state
                if (documents.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No documents uploaded yet',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Use the upload button above to add medical documents',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: documents.length,
                  itemBuilder: (context, index) {
                    final doc = documents[index];
                    final isImage = doc.type.contains('Image');
                    
                    print('[UI] Displaying document: ${doc.fileName} (FileID: ${doc.fileId})');

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        // Show image preview if it's an image, otherwise show document icon
                        leading: isImage && doc.storageUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: Image.network(
                                  doc.storageUrl,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, o, s) {
                                    print('[UI] Image preview failed for: ${doc.fileName}');
                                    return Icon(
                                      _getDocumentIcon(doc.type),
                                      size: 40,
                                    );
                                  },
                                  loadingBuilder: (c, w, p) {
                                    if (p == null) return w;
                                    return Container(
                                      width: 50,
                                      height: 50,
                                      color: Colors.grey.shade200,
                                      child: const Center(
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : Icon(_getDocumentIcon(doc.type), size: 40),
                        title: Text(
                          doc.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.type,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              _formatDate(doc.uploadedAt),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              child: const Row(
                                children: [
                                  Icon(Icons.delete, size: 20),
                                  SizedBox(width: 8),
                                  Text('Delete'),
                                ],
                              ),
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete Document'),
                                    content: Text(
                                      'Are you sure you want to delete "${doc.fileName}"?\n\nThis action cannot be undone.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _deleteDocument(doc.id);
                                        },
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.red,
                                        ),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Returns appropriate icon for document type
  IconData _getDocumentIcon(String type) {
    if (type.contains('PDF')) return Icons.picture_as_pdf;
    if (type.contains('Image')) return Icons.image;
    if (type.contains('Document')) return Icons.description;
    return Icons.insert_drive_file;
  }

  /// Formats DateTime to a readable string (e.g., "Dec 21, 2:30 PM")
  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final docDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    String dateStr;
    if (docDate == today) {
      dateStr = 'Today';
    } else if (docDate == yesterday) {
      dateStr = 'Yesterday';
    } else {
      dateStr = '${_monthName(dateTime.month)} ${dateTime.day}';
    }

    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour < 12 ? 'AM' : 'PM';

    return '$dateStr, $hour:$minute $period';
  }

  /// Returns short month name
  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}
