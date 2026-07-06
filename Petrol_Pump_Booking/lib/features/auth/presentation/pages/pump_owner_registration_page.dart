import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../../auth/presentation/pages/login_page.dart';

/// Registration screen for pump owners to register their fuel stations.
class PumpOwnerRegisterScreen extends StatefulWidget {
  const PumpOwnerRegisterScreen({super.key});

  @override
  State<PumpOwnerRegisterScreen> createState() =>
      _PumpOwnerRegisterScreenState();
}

/// State for pump owner registration managing form inputs.
class _PumpOwnerRegisterScreenState extends State<PumpOwnerRegisterScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool isLoading = false;

  final Color primaryGreen = const Color(0xFF2E7D32);
  final Color lightBackground = const Color(0xFFEDEEE8);

  // Text editing controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _stationNameController = TextEditingController();
  final TextEditingController _licenseNumberController =
      TextEditingController();
  final TextEditingController _stationAddressController =
      TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _stationNameController.dispose();
    _licenseNumberController.dispose();
    _stationAddressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Validates all form fields.
  String? _validateFields() {
    if (_fullNameController.text.trim().isEmpty) {
      return 'Please enter your full name';
    }
    if (_emailController.text.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (_phoneController.text.trim().isEmpty) {
      return 'Please enter your phone number';
    }
    if (_stationNameController.text.trim().isEmpty) {
      return 'Please enter your station name';
    }
    if (_licenseNumberController.text.trim().isEmpty) {
      return 'Please enter your license number';
    }
    if (_stationAddressController.text.trim().isEmpty) {
      return 'Please enter your station address';
    }
    if (_passwordController.text.isEmpty) {
      return 'Please enter a password';
    }
    if (_confirmPasswordController.text.isEmpty) {
      return 'Please confirm your password';
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      return 'Passwords do not match';
    }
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
    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    // Validate fields
    final String? validationError = _validateFields();
    if (validationError != null) {
      _showSnackBar(validationError);
      return;
    }

    // Show loading
    setState(() {
      isLoading = true;
    });

    try {
      print('================ PUMP OWNER REGISTRATION ================');
      
      // Register pump owner - station data will be stored in users/{uid} document by AuthService
      final String uid = await _authService.registerPumpOwner(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        stationName: _stationNameController.text.trim(),
        licenseNumber: _licenseNumberController.text.trim(),
        stationAddress: _stationAddressController.text.trim(),
        password: _passwordController.text,
      );

      print('✅ Pump Owner registered with UID: $uid');
      print('📝 Station data stored in users/$uid document');
      print('=========================================================');

      // Show success message
      if (mounted) {
        _showSnackBar(
            'Registration successful! Redirecting to login...',
            isError: false);

        // Navigate to login page
        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      print('==================================================');
      print('❌ REGISTRATION ERROR: Pump Owner');
      print('Error Code: ${e.code}');
      print('Error Message: ${e.message}');
      print('==================================================');
      if (mounted) {
        _showSnackBar(_authService.getErrorMessage(e));
      }
    } on FirebaseException catch (e) {
      print('==================================================');
      print('❌ FIREBASE ERROR: Pump Owner Registration');
      print('Error Code: ${e.code}');
      print('Error Message: ${e.message}');
      print('==================================================');
      if (mounted) {
        _showSnackBar(_authService.getErrorMessage(e));
      }
    } catch (e) {
      print('==================================================');
      print('❌ UNEXPECTED ERROR: Pump Owner Registration');
      print('Error: ${e.toString()}');
      print('==================================================');
      if (mounted) {
        _showSnackBar(_authService.getErrorMessage(e));
      }
    } finally {
      // Hide loading
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  /// Builds the pump owner registration screen with form fields.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                /// Back + Title
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 15),
                    const Text(
                      "Register as Pump Owner",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                /// Icon + Title
                Center(
                  child: Column(
                    children: [
                      Container(
                        height: 110,
                        width: 110,
                        decoration: const BoxDecoration(
                          color: Color(0xFFDDE6D8),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.local_gas_station,
                          color: primaryGreen,
                          size: 50,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        "Pump Owner",
                        style: TextStyle(
                          fontSize: 28,
                          color: primaryGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Manage your fuel station and serve customers",
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black54,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                /// Basic Information
                Text(
                  "Basic Information",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 15),
                _buildTextField("Full Name", Icons.person, _fullNameController),
                const SizedBox(height: 15),
                _buildTextField("Email", Icons.email, _emailController),
                const SizedBox(height: 15),
                _buildTextField("Phone Number", Icons.phone, _phoneController),

                const SizedBox(height: 25),

                /// Pump Owner Information
                Text(
                  "Pump Owner Information",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 15),
                _buildTextField(
                    "Station Name", Icons.business, _stationNameController),
                const SizedBox(height: 15),
                _buildTextField(
                    "License Number", Icons.badge, _licenseNumberController),
                const SizedBox(height: 15),
                _buildTextField(
                  "Station Address",
                  Icons.location_on,
                  _stationAddressController,
                  maxLines: 3,
                ),

                const SizedBox(height: 25),

                /// Security
                Text(
                  "Security",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 15),
                _buildPasswordField(
                  "Password",
                  _obscurePassword,
                  _passwordController,
                  () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                const SizedBox(height: 15),
                _buildPasswordField(
                  "Confirm Password",
                  _obscureConfirmPassword,
                  _confirmPasswordController,
                  () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),

                const SizedBox(height: 30),

                /// Register Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: isLoading ? null : _handleRegister,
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
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a styled text input field with icon and optional multiline support.
  Widget _buildTextField(
    String hint,
    IconData icon,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return Container(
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
        maxLines: maxLines,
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
    );
  }

  /// Builds a password field with visibility toggle.
  Widget _buildPasswordField(String hint, bool obscure,
      TextEditingController controller, VoidCallback toggle) {
    return Container(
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
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            icon: Icon(
              obscure ? Icons.visibility_off : Icons.visibility,
            ),
            onPressed: toggle,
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
    );
  }
}
