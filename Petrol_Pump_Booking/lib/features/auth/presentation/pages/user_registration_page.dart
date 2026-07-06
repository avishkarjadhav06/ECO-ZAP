import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
//import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../../auth/presentation/pages/login_page.dart';

/// Registration screen for users to create an account.
class UserRegistrationPage extends StatefulWidget {
  const UserRegistrationPage({super.key});

  @override
  State<UserRegistrationPage> createState() => _UserRegistrationPageState();
}

/// State for user registration managing form inputs.
class _UserRegistrationPageState extends State<UserRegistrationPage> {
  bool showPassword = false;
  bool showConfirmPassword = false;
  bool isLoading = false;

  // Text editing controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Validates all form fields.
  String? _validateFields() {
    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    print('🔍 Validating fields...');
    print('Full Name length: ${fullName.length}');
    print('Email length: ${email.length}');
    print('Phone length: ${phone.length}');
    print('Password length: ${password.length}');

    if (fullName.isEmpty) {
      print('❌ Validation failed: Full name is empty');
      return 'Please enter your full name';
    }
    if (email.isEmpty) {
      print('❌ Validation failed: Email is empty');
      return 'Please enter your email';
    }
    // Basic email validation
    if (!email.contains('@') || !email.contains('.')) {
      print('❌ Validation failed: Invalid email format');
      return 'Please enter a valid email address';
    }
    if (phone.isEmpty) {
      print('❌ Validation failed: Phone is empty');
      return 'Please enter your phone number';
    }
    if (password.isEmpty) {
      print('❌ Validation failed: Password is empty');
      return 'Please enter a password';
    }
    if (password.length < 6) {
      print('❌ Validation failed: Password too short');
      return 'Password must be at least 6 characters';
    }
    if (confirmPassword.isEmpty) {
      print('❌ Validation failed: Confirm password is empty');
      return 'Please confirm your password';
    }
    if (password != confirmPassword) {
      print('❌ Validation failed: Passwords do not match');
      return 'Passwords do not match';
    }

    print('✅ All fields validated successfully');
    return null;
  }

  /// Shows a snackbar with the given message.
  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Handles the registration process.
  Future<void> _handleRegister() async {
    print('');
    print('═══════════════════════════════════════════════════════');
    print('🔘 REGISTER BUTTON CLICKED!');
    print('═══════════════════════════════════════════════════════');

    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    // Validate fields
    print('🔍 Step 1: Validating form fields...');
    final String? validationError = _validateFields();
    if (validationError != null) {
      print('❌ Validation failed: $validationError');
      _showSnackBar(validationError);
      return;
    }
    print('✅ Validation passed!');

    // Show loading
    print('🔵 Step 2: Setting loading state...');
    setState(() {
      isLoading = true;
    });
    print('✅ Loading state set to true');

    try {
      print('🔵 Step 3: Calling auth service...');
      print('📧 Email: ${_emailController.text.trim()}');
      print('👤 Name: ${_fullNameController.text.trim()}');

      // Register user
      final String uid = await _authService.registerUser(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
      );

      print('✅ Auth service returned UID: $uid');

      // Show success message
      if (mounted) {
        print('✅ Widget still mounted, showing success message');
        _showSnackBar('Registration successful! Redirecting to login...',
            isError: false);

        // Navigate to login page
        print('🔵 Waiting 1 second before navigation...');
        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          print('🔵 Navigating to Login Page...');
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
          );
          print('✅ Navigation complete');
        }
      }
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException in UI: ${e.code} - ${e.message}');
      if (mounted) {
        final errorMsg = _authService.getErrorMessage(e);
        print('❌ Showing error to user: $errorMsg');
        _showSnackBar(errorMsg);
      }
    } on FirebaseException catch (e) {
      print('❌ FirebaseException in UI: ${e.code} - ${e.message}');
      if (mounted) {
        final errorMsg = _authService.getErrorMessage(e);
        print('❌ Showing error to user: $errorMsg');
        _showSnackBar(errorMsg);
      }
    } catch (e) {
      print('❌ Unexpected error in UI: $e');
      print('❌ Error type: ${e.runtimeType}');
      if (mounted) {
        final errorMsg = _authService.getErrorMessage(e);
        print('❌ Showing error to user: $errorMsg');
        _showSnackBar(errorMsg);
      }
    } finally {
      // Hide loading
      print('🔵 Resetting loading state...');
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        print('✅ Loading state set to false');
      }
      print('═══════════════════════════════════════════════════════');
    }
  }

  /// Builds the user registration screen with form fields.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Register as User",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),

                    /// USER ICON + TITLE
                    const Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 42,
                            backgroundColor: Color(0xFFE3F2FD),
                            child: Icon(
                              Icons.person,
                              size: 42,
                              color: Colors.blue,
                            ),
                          ),
                          SizedBox(height: 12),
                          Text(
                            "User",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            "Book fuel and services easily",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// BASIC INFORMATION
                    const Text(
                      "Basic Information",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 12),

                    buildTextField(
                      hint: "Full Name",
                      icon: Icons.person_outline,
                      controller: _fullNameController,
                    ),
                    buildTextField(
                      hint: "Email",
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      controller: _emailController,
                    ),
                    buildTextField(
                      hint: "Phone Number",
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      controller: _phoneController,
                    ),

                    const SizedBox(height: 24),

                    /// SECURITY
                    const Text(
                      "Security",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 12),

                    buildPasswordField(
                      hint: "Password",
                      isVisible: showPassword,
                      controller: _passwordController,
                      onToggle: () {
                        setState(() {
                          showPassword = !showPassword;
                        });
                      },
                    ),
                    buildPasswordField(
                      hint: "Confirm Password",
                      isVisible: showConfirmPassword,
                      controller: _confirmPasswordController,
                      onToggle: () {
                        setState(() {
                          showConfirmPassword = !showConfirmPassword;
                        });
                      },
                    ),

                    // Extra space so the bottom button doesn't cover the last fields.
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            /// REGISTER BUTTON (fixed to bottom)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            print('🔘 Button onPressed callback triggered');
                            _handleRegister();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      disabledBackgroundColor: Colors.grey,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: isLoading ? 0 : 2,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            "Register",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a styled text input field with icon.
  Widget buildTextField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.28),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a password field with visibility toggle.
  Widget buildPasswordField({
    required String hint,
    required bool isVisible,
    required TextEditingController controller,
    required VoidCallback onToggle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.28),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          obscureText: !isVisible,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                isVisible ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: onToggle,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
}
