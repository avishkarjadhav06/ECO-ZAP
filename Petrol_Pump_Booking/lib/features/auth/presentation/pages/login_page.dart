import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:petrol_pump_booking/features/auth/presentation/pages/choose_role_page.dart';
import '../../services/auth_service.dart';
import '../../../owner/presentation/pages/owner_main_page.dart';
import '../../../fleet/presentation/pages/fleet_main_page.dart';
import '../../../admin/presentation/pages/admin_main_page.dart';
import '../../../user/presentation/pages/user_main_page.dart';

/// Login screen for users to authenticate with email and password.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

/// State for login page managing form validation and authentication.
class _LoginPageState extends State<LoginPage> {
  // Role selection
  // 0=User, 1=Pump Owner, 2=Fleet Owner, 3=Admin
  int selectedRole = 0;

  // Form + controllers
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordObscured = true;
  bool _isLoading = false;

  final AuthService _authService = AuthService();

  // Role mapping
  final List<String> _roleNames = [
    'user',
    'pump_owner',
    'fleet_owner',
    'admin'
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Validates email format using regex pattern.
  bool _isValidEmail(String value) {
    // Simple email validation (beginner-friendly)
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailRegex.hasMatch(value);
  }

  /// Handles login button press and navigates to appropriate screen.
  Future<void> _onLoginPressed() async {
    print('🔘 Login button pressed');

    // Validate form
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      print('❌ Form validation failed');
      return;
    }

    // Get form values
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final selectedRoleName = _roleNames[selectedRole];

    print('📧 Email: $email');
    print('🎭 Selected Role: $selectedRoleName');

    // Validate fields
    if (email.isEmpty) {
      _showErrorSnackBar('Please enter your email');
      return;
    }

    if (password.isEmpty) {
      _showErrorSnackBar('Please enter your password');
      return;
    }

    // Set loading state
    setState(() {
      _isLoading = true;
    });

    try {
      print('🔵 Calling AuthService.loginUser()...');

      // Step 1: Authenticate with Firebase and get role from Firestore
      final String userRole = await _authService.loginUser(
        email: email,
        password: password,
      );

      print('✅ Login successful! User role from Firestore: $userRole');

      // Step 2: Validate role matches selected role
      if (userRole != selectedRoleName) {
        print('❌ Role mismatch!');
        print('   Selected: $selectedRoleName');
        print('   Actual: $userRole');

        // Sign out user
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;
        _showErrorDialog(
          'Incorrect Role Selected',
          'You selected "$selectedRoleName" but your account is registered as "$userRole". Please select the correct role.',
        );
        return;
      }

      print('✅ Role validation passed!');

      // Step 3: Navigate based on role
      if (!mounted) return;
      _navigateToRoleBasedPage(userRole);
    } on FirebaseAuthException catch (e) {
      print('❌ FirebaseAuthException: ${e.code}');

      if (!mounted) return;

      // Handle specific auth errors with dialogs
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        _showErrorDialog(
          'Account Not Found',
          'No account found with this email. Please register first.',
        );
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        _showErrorDialog(
          'Incorrect Password',
          'The password you entered is incorrect. Please try again.',
        );
      } else if (e.code == 'invalid-email') {
        _showErrorSnackBar('Invalid email format');
      } else if (e.code == 'too-many-requests') {
        _showErrorDialog(
          'Too Many Attempts',
          'Too many failed login attempts. Please try again later.',
        );
      } else {
        _showErrorSnackBar(_authService.getErrorMessage(e));
      }
    } on FirebaseException catch (e) {
      print('❌ FirebaseException: ${e.code}');

      if (!mounted) return;
      _showErrorSnackBar(_authService.getErrorMessage(e));
    } catch (e) {
      print('❌ Unexpected error: $e');

      if (!mounted) return;

      // Handle user profile not found
      if (e.toString().contains('USER_PROFILE_NOT_FOUND')) {
        _showErrorDialog(
          'Profile Not Found',
          'User profile not found in database. Please register first.',
        );
      } else if (e.toString().contains('ACCOUNT_PENDING_APPROVAL')) {
        _showErrorDialog(
          'Account Pending Approval',
          'Your account has not yet been approved by the administrator. Please try again later.',
        );
      } else {
        _showErrorSnackBar('An unexpected error occurred. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Shows an error message in a SnackBar.
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Shows an error dialog with title and message.
  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Navigates to the appropriate page based on user role.
  void _navigateToRoleBasedPage(String role) {
    print('🚀 Navigating to $role page...');

    Widget destinationPage;

    switch (role) {
      case 'user':
        destinationPage = const UserMainPage();
        break;
      case 'pump_owner':
        destinationPage = const OwnerMainPage();
        break;
      case 'fleet_owner':
        destinationPage = const FleetMainPage();
        break;
      case 'admin':
        destinationPage = const AdminMainPage();
        break;
      default:
        print('❌ Unknown role: $role');
        _showErrorSnackBar('Unknown user role');
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destinationPage),
    );

    print('✅ Navigation completed!');
  }

  /// Builds the login screen UI with form fields and role selection.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF2E7D32),
                Color(0xFF66BB6A),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),

                // Top Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_gas_station,
                    size: 40,
                    color: Color(0xFF2E7D32),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Welcome Back',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Login to continue',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 30),

                // Bottom Card
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Select Role',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                roleButton(
                                  index: 0,
                                  icon: Icons.directions_car,
                                  label: 'User',
                                  isBold: true,
                                  iconColor: Colors.blue,
                                ),
                                const SizedBox(width: 10),
                                roleButton(
                                  index: 1,
                                  icon: Icons.local_gas_station,
                                  label: 'Pump Owner',
                                  isBold: true,
                                  iconColor: Colors.green,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                roleButton(
                                  index: 2,
                                  icon: Icons.local_shipping,
                                  label: 'Fleet Owner',
                                  isBold: true,
                                  iconColor: Colors.orange,
                                ),
                                const SizedBox(width: 10),
                                roleButton(
                                  index: 3,
                                  icon: Icons.admin_panel_settings,
                                  label: 'Admin',
                                  isBold: true,
                                  iconColor: Colors.purple,
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                            inputField(
                              controller: _emailController,
                              icon: Icons.email,
                              hint: 'Email',
                              obscure: false,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                final v = (value ?? '').trim();
                                if (v.isEmpty) return 'Email is required';
                                if (!_isValidEmail(v)) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            inputField(
                              controller: _passwordController,
                              icon: Icons.lock,
                              hint: 'Password',
                              obscure: _isPasswordObscured,
                              showObscureToggle: true,
                              onToggleObscure: () {
                                setState(() {
                                  _isPasswordObscured = !_isPasswordObscured;
                                });
                              },
                              validator: (value) {
                                final v = (value ?? '');
                                if (v.isEmpty) return 'Password is required';
                                if (v.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 28),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2E7D32),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: _isLoading ? null : _onLoginPressed,
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Text(
                                        'Login',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Center(
                              child: RichText(
                                text: TextSpan(
                                  text: "Don't have an account? ",
                                  style: const TextStyle(color: Colors.grey),
                                  children: [
                                    TextSpan(
                                      text: 'Register',
                                      style: const TextStyle(
                                        color: Color(0xFF2E7D32),
                                        fontWeight: FontWeight.bold,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          // 👉 Your onClick action here
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const ChooseRolePage(),
                                            ),
                                          );
                                        },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a selectable role button widget.
  Widget roleButton({
    required int index,
    required IconData icon,
    required String label,
    bool isBold = false,
    Color? iconColor,
    double height = 70,
  }) {
    final isSelected = selectedRole == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedRole = index;
          });
        },
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF2E7D32) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? Colors.transparent : const Color(0xFFE0E0E0),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : (iconColor ?? Colors.black),
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a styled input field with icon and validation.
  Widget inputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required bool obscure,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool showObscureToggle = false,
    VoidCallback? onToggleObscure,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      validator: validator,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF2F3430),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: Colors.green),
        suffixIcon: showObscureToggle
            ? IconButton(
                onPressed: onToggleObscure,
                icon: Icon(
                  obscure ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey,
                ),
              )
            : null,
      ),
    );
  }
}
