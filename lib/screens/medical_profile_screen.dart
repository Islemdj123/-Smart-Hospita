import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:printing/printing.dart';
import '../models/medical_profile_model.dart';
import '../services/medical_profile_service.dart';
import '../services/qr_code_service.dart';
import '../services/pdf_generation_service.dart';
import '../widgets/index.dart';
import 'home_screen.dart';

class MedicalProfileScreen extends StatefulWidget {
  final String userId;
  const MedicalProfileScreen({
    super.key,
    required this.userId,
  });

  @override
  State<MedicalProfileScreen> createState() => _MedicalProfileScreenState();
}

class _MedicalProfileScreenState extends State<MedicalProfileScreen> {
  final MedicalProfileService _profileService = MedicalProfileService();
  final ImagePicker _imagePicker = ImagePicker();

  late TextEditingController _fullNameController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _diseasesController;
  late TextEditingController _allergiesController;
  late TextEditingController _emergencyContactController;

  DateTime? _selectedBirthDate;
  String _selectedGender = 'Male';
  String _selectedBloodGroup = 'O+';
  Uint8List? _selectedImageBytes;
  bool _isLoading = false;
  String? _errorMessage;
  MedicalProfile? _existingProfile;
  QRCodeData? _qrCodeData;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _bloodGroups = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadExistingProfile();
  }

  void _initializeControllers() {
    _fullNameController = TextEditingController();
    _heightController = TextEditingController();
    _weightController = TextEditingController();
    _diseasesController = TextEditingController();
    _allergiesController = TextEditingController();
    _emergencyContactController = TextEditingController();
  }

  Future<void> _loadExistingProfile() async {
    try {
      final profile = await _profileService.getMedicalProfile();
      if (profile != null && mounted) {
        setState(() {
          _existingProfile = profile;
          _fullNameController.text = profile.fullName;
          _selectedBirthDate = profile.birthDate;
          _selectedGender = profile.gender;
          _selectedBloodGroup = profile.bloodGroup;
          _heightController.text = profile.height.toString();
          _weightController.text = profile.weight.toString();
          _diseasesController.text = profile.diseases.join(', ');
          _allergiesController.text = profile.allergies.join(', ');
          _emergencyContactController.text = profile.emergencyContact;
          _generateQRCode(profile);
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading profile: $e';
      });
    }
  }

  void _generateQRCode(MedicalProfile profile) {
    final qrData = QRCodeService.generateQRCodeData(
      userId: widget.userId,
      fullName: profile.fullName,
      bloodGroup: profile.bloodGroup,
      emergencyContact: profile.emergencyContact,
    );
    setState(() {
      _qrCodeData = qrData;
    });
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
        });
      }
    } catch (e) {
      _showErrorDialog('Error picking image: $e');
    }
  }

  Future<void> _selectBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedBirthDate = picked;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_validateForm()) return;

    setState(() => _isLoading = true);

    try {
      final profile = MedicalProfile(
        fullName: _fullNameController.text.trim(),
        birthDate: _selectedBirthDate!,
        gender: _selectedGender,
        bloodGroup: _selectedBloodGroup,
        height: double.parse(_heightController.text),
        weight: double.parse(_weightController.text),
        diseases: _diseasesController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        allergies: _allergiesController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        emergencyContact: _emergencyContactController.text.trim(),
        photoUrl: _existingProfile?.photoUrl,
      );

      if (_existingProfile != null) {
        await _profileService.updateMedicalProfile(
          profile,
          photoBytes: _selectedImageBytes,
        );
      } else {
        await _profileService.saveMedicalProfile(
          profile,
          photoBytes: _selectedImageBytes,
        );
      }

      _generateQRCode(profile);

      if (mounted) {
        _showSuccessMessage('Profile saved successfully!');
        
        await Future.delayed(const Duration(seconds: 1));
        
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error saving profile: $e');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _exportPDF() async {
    if (_existingProfile == null) {
      _showErrorDialog('Please save your profile first');
      return;
    }

    try {
      setState(() => _isLoading = true);

      Uint8List? profilePhotoBytes = _selectedImageBytes;
      
      // If no new image selected but we have a photo URL, fetch it
      if (profilePhotoBytes == null && _existingProfile!.photoUrl != null) {
        try {
          final response = await http.get(Uri.parse(_existingProfile!.photoUrl!));
          if (response.statusCode == 200) {
            profilePhotoBytes = response.bodyBytes;
          }
        } catch (e) {
          debugPrint('Error fetching profile photo for PDF: $e');
        }
      }

      // Generate QR Code bytes for PDF
      Uint8List? qrBytes;
      if (_qrCodeData != null) {
        try {
          final qrPainter = QrPainter(
            data: _qrCodeData!.toString(),
            version: QrVersions.auto,
            gapless: false,
            color: const Color(0xFF000000),
            emptyColor: const Color(0xFFFFFFFF),
          );
          final ui.Image qrImage = await qrPainter.toImage(300);
          final ByteData? byteData = await qrImage.toByteData(format: ui.ImageByteFormat.png);
          if (byteData != null) {
            qrBytes = byteData.buffer.asUint8List();
          }
        } catch (e) {
          debugPrint('Error generating QR bytes for PDF: $e');
        }
      }

      final pdfBytes = await PDFGenerationService.generateMedicalProfilePDF(
        profile: _existingProfile!,
        userId: widget.userId,
        profilePhotoBytes: profilePhotoBytes,
        qrImageBytes: qrBytes,
      );

      if (mounted) {
        _showPDFPreview(pdfBytes);
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error generating PDF: $e');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showPDFPreview(Uint8List pdfBytes) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('PDF Generated'),
        content: const Text('Medical profile PDF has been generated. You can download or print it now.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await Printing.layoutPdf(
                onLayout: (format) async => pdfBytes,
                name: 'Medical_Profile_${widget.userId}.pdf',
              );
            },
            icon: const Icon(Icons.download),
            label: const Text('Download / Print'),
          ),
        ],
      ),
    );
  }

  bool _validateForm() {
    if (_fullNameController.text.isEmpty) {
      _showErrorDialog('Please enter your full name');
      return false;
    }
    if (_selectedBirthDate == null) {
      _showErrorDialog('Please select your date of birth');
      return false;
    }
    if (_heightController.text.isEmpty || double.tryParse(_heightController.text) == null) {
      _showErrorDialog('Please enter a valid height');
      return false;
    }
    if (_weightController.text.isEmpty || double.tryParse(_weightController.text) == null) {
      _showErrorDialog('Please enter a valid weight');
      return false;
    }
    if (_emergencyContactController.text.isEmpty) {
      _showErrorDialog('Please enter emergency contact number');
      return false;
    }
    return true;
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _diseasesController.dispose();
    _allergiesController.dispose();
    _emergencyContactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Profile'),
        elevation: 0,
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: 'Processing...',
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errorMessage != null) ...[
                  AlertBox(
                    message: _errorMessage!,
                    type: AlertType.error,
                  ),
                  const SizedBox(height: 16),
                ],
                _buildProfilePhotoSection(),
                const SizedBox(height: 24),
                _buildFormSection(),
                const SizedBox(height: 24),
                if (_qrCodeData != null) _buildQRCodeSection(),
                const SizedBox(height: 24),
                _buildActionButtons(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePhotoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: _selectedImageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _selectedImageBytes!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : _existingProfile?.photoUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            _existingProfile!.photoUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(Icons.person, size: 60),
                          ),
                        )
                      : const Icon(Icons.camera_alt_outlined, size: 60),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.image_outlined),
              label: const Text('Change Photo'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Personal Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            FormFieldWrapper(
              label: 'Full Name',
              hint: 'Enter your full name',
              controller: _fullNameController,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _selectBirthDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Date of Birth',
                          style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedBirthDate != null
                              ? DateFormat('dd/MM/yyyy').format(_selectedBirthDate!)
                              : 'Select date',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    const Icon(Icons.calendar_today_outlined),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gender',
                        style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedGender,
                        items: _genders
                            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedGender = value);
                          }
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Blood Group',
                        style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedBloodGroup,
                        items: _bloodGroups
                            .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedBloodGroup = value);
                          }
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FormFieldWrapper(
                    label: 'Height',
                    hint: '170',
                    controller: _heightController,
                    icon: Icons.straighten_outlined,
                    suffix: 'cm',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FormFieldWrapper(
                    label: 'Weight',
                    hint: '70',
                    controller: _weightController,
                    icon: Icons.balance_outlined,
                    suffix: 'kg',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Medical Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            FormFieldWrapper(
              label: 'Known Diseases',
              hint: 'Comma-separated list (e.g., Diabetes, Hypertension)',
              controller: _diseasesController,
              icon: Icons.medical_information_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            FormFieldWrapper(
              label: 'Allergies',
              hint: 'Comma-separated list (e.g., Penicillin, Nuts)',
              controller: _allergiesController,
              icon: Icons.warning_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            FormFieldWrapper(
              label: 'Emergency Contact',
              hint: '+1234567890',
              controller: _emergencyContactController,
              icon: Icons.phone_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQRCodeSection() {
    if (_qrCodeData == null) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Medical ID QR Code',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            Container(
              width: 280,
              height: 280,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child:Center(
               child: QrImageView(
               data: _qrCodeData!.toString(),
               size: 250,
               backgroundColor: Colors.white,
              ),
             ),
            ),
            const SizedBox(height: 12),
            Text(
              'Scan with a QR code reader to view emergency information',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _saveProfile,
          icon: const Icon(Icons.save_outlined),
          label: const Text('Save Profile'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        const SizedBox(height: 12),
        if (_existingProfile != null)
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _exportPDF,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Export as PDF'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
      ],
    );
  }
}
