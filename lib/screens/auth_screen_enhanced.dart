import 'package:flutter/material.dart';
import '../services/auth_service_enhanced.dart';
import '../services/medical_profile_service.dart';
import '../widgets/index.dart';
import 'home_screen.dart';
import 'medical_profile_screen.dart';

class AuthScreenEnhanced extends StatefulWidget {
  const AuthScreenEnhanced({super.key});

  @override
  State<AuthScreenEnhanced> createState() => _AuthScreenEnhancedState();
}

class _AuthScreenEnhancedState extends State<AuthScreenEnhanced> {
  final AuthServiceEnhanced _authService = AuthServiceEnhanced();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSignUp = false;
  bool _isLoading = false;
  String? _errorMessage;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final email = _emailController.text.trim();
      final username = _usernameController.text.trim();
      final password = _passwordController.text;
      final confirmPassword = _confirmPasswordController.text;

      // Validation
      if (email.isEmpty || username.isEmpty || password.isEmpty) {
        setState(() {
          _errorMessage = 'All fields are required';
          _isLoading = false;
        });
        return;
      }

      if (!email.contains('@')) {
        setState(() {
          _errorMessage = 'Please enter a valid email';
          _isLoading = false;
        });
        return;
      }

      if (password != confirmPassword) {
        setState(() {
          _errorMessage = 'Passwords do not match';
          _isLoading = false;
        });
        return;
      }

      if (username.length < 3) {
        setState(() {
          _errorMessage = 'Username must be at least 3 characters';
          _isLoading = false;
        });
        return;
      }

      final error = await _authService.signUpWithUsername(email, password, username);

      if (error != null) {
        setState(() {
          _errorMessage = error;
          _isLoading = false;
        });
      } else {
        final userId = await _authService.getCurrentUserId();
        if (mounted && userId != null) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => MedicalProfileScreen(userId: userId),
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSignIn() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      if (email.isEmpty || password.isEmpty) {
        setState(() {
          _errorMessage = 'Please fill in all fields';
          _isLoading = false;
        });
        return;
      }

      final error = await _authService.signIn(email, password);

      if (error != null) {
        setState(() {
          _errorMessage = error;
          _isLoading = false;
        });
      } else {
        final userId = await _authService.getCurrentUserId();
        if (mounted && userId != null) {
          final medicalProfileService = MedicalProfileService();
          final hasMedicalProfile = await medicalProfileService.hasMedicalProfile();
          
          Widget nextScreen = hasMedicalProfile
              ? const HomeScreen()
              : MedicalProfileScreen(userId: userId);
          
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => nextScreen),
          );
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleAnonymousAuth() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final error = await _authService.signInAnonymously();
      if (error != null) {
        setState(() {
          _errorMessage = error;
          _isLoading = false;
        });
      } else {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Scaffold(
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: _isSignUp ? 'Creating account...' : 'Signing in...',
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 24 : 48,
                vertical: 32,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.local_hospital,
                          size: 64,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Smart Hospital',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'AI-Powered Medical Diagnosis System',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    Text(
                      _isSignUp ? 'Create Account' : 'Welcome Back',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isSignUp ? 'Sign up to get started' : 'Sign in to your account',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                    const SizedBox(height: 32),
                    if (_errorMessage != null) ...[
                      AlertBox(
                        message: _errorMessage!,
                        type: AlertType.error,
                      ),
                      const SizedBox(height: 16),
                    ],
                    FormFieldWrapper(
                      label: 'Email Address',
                      hint: 'your@email.com',
                      controller: _emailController,
                      icon: Icons.email_outlined,
                    ),
                    const SizedBox(height: 12),
                    if (_isSignUp) ...[
                      FormFieldWrapper(
                        label: 'Username',
                        hint: 'Choose a username',
                        controller: _usernameController,
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 12),
                    ],
                    FormFieldWrapper(
                      label: 'Password',
                      hint: 'At least 8 characters',
                      controller: _passwordController,
                      icon: Icons.lock_outline,
                      isPassword: true,
                    ),
                    const SizedBox(height: 12),
                    if (_isSignUp)
                      FormFieldWrapper(
                        label: 'Confirm Password',
                        hint: 'Re-enter your password',
                        controller: _confirmPasswordController,
                        icon: Icons.lock_outline,
                        isPassword: true,
                      ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : (_isSignUp ? _handleSignUp : _handleSignIn),
                      icon: Icon(_isSignUp ? Icons.person_add_outlined : Icons.login_outlined),
                      label: Text(_isSignUp ? 'Create Account' : 'Sign In'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _isLoading ? null : _handleAnonymousAuth,
                      icon: const Icon(Icons.visibility_off_outlined),
                      label: const Text('Continue Anonymously'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isSignUp ? 'Already have an account? ' : 'Don\'t have an account? ',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isSignUp = !_isSignUp;
                              _errorMessage = null;
                              _emailController.clear();
                              _usernameController.clear();
                              _passwordController.clear();
                              _confirmPasswordController.clear();
                            });
                          },
                          child: Text(
                            _isSignUp ? 'Sign In' : 'Sign Up',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
