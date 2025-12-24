import 'package:flutter/material.dart';
import 'screens/auth_screen_enhanced.dart';
import 'screens/home_screen.dart';
import 'screens/medical_profile_screen.dart';
import 'services/auth_service_enhanced.dart';
import 'services/medical_profile_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AuthServiceEnhanced _authService = AuthServiceEnhanced();
  final MedicalProfileService _profileService = MedicalProfileService();
  bool _loading = true;
  bool _authenticated = false;
  String? _userId;
  bool _hasMedicalProfile = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    try {
      final hasSession = await _authService.hasActiveSession();
      if (hasSession) {
        final userId = await _authService.getCurrentUserId();
        if (userId != null) {
          final hasMedicalProfile = await _profileService.hasMedicalProfile();
          setState(() {
            _authenticated = true;
            _userId = userId;
            _hasMedicalProfile = hasMedicalProfile;
            _loading = false;
          });
          return;
        }
      }
    } catch (e) {
      print('Error checking session: $e');
    }
    
    setState(() {
      _authenticated = false;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'Smart Hospital System',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: _authenticated
          ? _hasMedicalProfile
              ? const HomeScreen()
              : MedicalProfileScreen(userId: _userId ?? '')
          : const AuthScreenEnhanced(),
    );
  }
}
