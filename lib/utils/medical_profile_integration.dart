/// Integration Guide for Medical Profile Feature
/// 
/// This file contains examples of how to integrate the Medical Profile feature
/// into your existing Smart Hospital application.

import 'package:flutter/material.dart';
import '../models/medical_profile_model.dart';
import '../screens/auth_screen_enhanced.dart';
import '../screens/medical_profile_screen.dart';
import '../services/auth_service_enhanced.dart';

/// Use this in your main.dart instead of the regular AuthScreen
/// to enable username registration with medical profile creation.
///
/// Example:
/// ```dart
/// void main() {
///   runApp(const MyApp());
/// }
///
/// class MyApp extends StatelessWidget {
///   const MyApp({Key? key}) : super(key: key);
///
///   @override
///   Widget build(BuildContext context) {
///     return MaterialApp(
///       title: 'Smart Hospital',
///       theme: AppTheme.lightTheme,
///       darkTheme: AppTheme.darkTheme,
///       themeMode: ThemeMode.system,
///       home: const AuthScreenEnhanced(),  // Use this instead of AuthScreen
///     );
///   }
/// }
/// ```

/// If you want to add Medical Profile as a navigation item in HomeScreen:
///
/// Example modification to home_screen.dart _pages list:
/// ```dart
/// final List<Widget> _pages = [
///   const _DashboardPage(),
///   const ClinicalDataScreen(),
///   const MedicalDocumentsScreen(),
///   const MedicalHistoryScreen(),
///   MedicalProfileScreen(userId: _userId),  // Add this
/// ];
///
/// // And add to navigation destinations:
/// NavigationRailDestination(
///   icon: const Icon(Icons.person_outline),
///   selectedIcon: const Icon(Icons.person),
///   label: const Text('My Profile'),
/// ),
/// ```

/// After user registers with username, redirect to medical profile:
/// This is already implemented in auth_screen_enhanced.dart
/// After successful registration, user is directed to:
/// Navigator.pushReplacement(
///   MaterialPageRoute(
///     builder: (_) => MedicalProfileScreen(userId: userId),
///   ),
/// );

/// Required dependencies to add to pubspec.yaml:
/// ```yaml
/// dependencies:
///   flutter:
///     sdk: flutter
///   appwrite: ^12.0.0
///   image_picker: ^1.0.0
///   intl: ^0.19.0
///   pdf: ^3.10.0
///   printing: ^5.11.0
///   qr_flutter: ^4.1.0
/// ```

/// Run this command to get dependencies:
/// flutter pub get

/// Firestore/Appwrite Collections required:
/// 1. 'users' collection with documents per user:
///    - userId (document ID)
///    - email
///    - username
///    - medicalProfile (object)
///    - photoUrl
///    - createdAt
///    - updatedAt

/// 2. Storage bucket 'profile_photos' for storing profile images

/// Usage examples:

/// Example 1: Save a medical profile
/// ```dart
/// final profileService = MedicalProfileService();
/// final profile = MedicalProfile(
///   fullName: 'John Doe',
///   birthDate: DateTime(1990, 5, 15),
///   gender: 'Male',
///   bloodGroup: 'O+',
///   height: 180,
///   weight: 75,
///   diseases: ['Diabetes', 'Hypertension'],
///   allergies: ['Penicillin'],
///   emergencyContact: '+1234567890',
/// );
/// await profileService.saveMedicalProfile(profile, photoFile: imageFile);
/// ```

/// Example 2: Load medical profile
/// ```dart
/// final profile = await profileService.getMedicalProfile();
/// if (profile != null) {
///   print('Profile loaded: ${profile.fullName}');
/// }
/// ```

/// Example 3: Generate QR Code
/// ```dart
/// final qrData = QRCodeService.generateQRCodeData(
///   userId: userId,
///   fullName: profile.fullName,
///   bloodGroup: profile.bloodGroup,
///   emergencyContact: profile.emergencyContact,
/// );
/// final qrString = QRCodeService.getQRCodeString(qrData);
/// // Use qrString with QrImage widget to display QR code
/// ```

/// Example 4: Export to PDF
/// ```dart
/// final pdfBytes = await PDFGenerationService.generateMedicalProfilePDF(
///   profile: profile,
///   userId: userId,
/// );
/// // Use pdfBytes to save or share the PDF
/// ```

/// Example 5: Enhanced Authentication
/// ```dart
/// final authService = AuthServiceEnhanced();
/// final error = await authService.signUpWithUsername(
///   'user@example.com',
///   'password123',
///   'john_doe',
/// );
/// if (error == null) {
///   print('Registration successful!');
/// }
/// ```

/// Firestore/Appwrite Database Rules:
/// The medical profile data is stored with proper permissions:
/// - Read: Only the user can read their own profile
/// - Write/Update: Only the user can modify their own profile
/// - Delete: User can delete their own profile

/// Error Handling:
/// All services include proper error handling with try-catch blocks.
/// Exceptions are thrown with descriptive messages for UI handling.

/// File Upload:
/// - Supports both File and Uint8List inputs
/// - Images are automatically compressed to 80% quality
/// - Files are stored in Appwrite Storage with public read permission
/// - File URLs are generated automatically and stored in Firestore

/// QR Code Details:
/// - Contains: userId, fullName, bloodGroup, emergencyContact
/// - Encoded as JSON string
/// - Error correction level: High (H)
/// - Can be decoded back to QRCodeData object

/// PDF Export Features:
/// - Full medical profile information
/// - QR code embedded in PDF
/// - Clean, medical-style formatting
/// - No styling/colors (plain text layout)
/// - Two versions: Full profile and Simple card format

class MedicalProfileIntegrationHelper {
  /// Check if user has completed medical profile setup
  static Future<bool> isMedicalProfileComplete(String userId) async {
    try {
      final authService = AuthServiceEnhanced();
      return await authService.hasMedicalProfile(userId);
    } catch (_) {
      return false;
    }
  }

  /// Get user's full profile data (user info + medical profile)
  static Future<Map<String, dynamic>?> getUserFullProfile(String userId) async {
    try {
      final authService = AuthServiceEnhanced();
      final userData = await authService.getUserData(userId);
      return userData;
    } catch (_) {
      return null;
    }
  }

  /// Validate medical profile completeness
  static bool validateMedicalProfile(MedicalProfile profile) {
    return profile.fullName.isNotEmpty &&
        profile.bloodGroup.isNotEmpty &&
        profile.emergencyContact.isNotEmpty &&
        profile.height > 0 &&
        profile.weight > 0;
  }
}
