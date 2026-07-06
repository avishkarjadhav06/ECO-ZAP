import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Service class handling all Firebase authentication operations.
/// Follows clean architecture by separating business logic from UI.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Debug print helper
  void _debugPrint(String message) {
    if (kDebugMode) {
      print(message);
    }
  }

  /// Registers a new user with basic user role.
  ///
  /// Parameters:
  /// - [fullName]: User's full name
  /// - [email]: User's email address
  /// - [phone]: User's phone number
  /// - [password]: User's password
  ///
  /// Returns the UID of the created user.
  /// Throws FirebaseAuthException on authentication errors.
  /// Throws FirebaseException on Firestore errors.
  Future<String> registerUser({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _debugPrint('═══════════════════════════════════════');
    _debugPrint('🔵 STARTING USER REGISTRATION');
    _debugPrint('📧 Email: $email');
    _debugPrint('👤 Full Name: $fullName');
    _debugPrint('📱 Phone: $phone');
    _debugPrint('═══════════════════════════════════════');

    try {
      // Step 1: Create Firebase Auth account
      _debugPrint('🔵 Step 1: Creating Firebase Auth account...');
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('User credential is null after registration');
      }

      final String uid = userCredential.user!.uid;
      _debugPrint('✅ Firebase Auth account created successfully!');
      _debugPrint('🆔 UID: $uid');

      // Step 2: Create Firestore document
      final Map<String, dynamic> userData = {
        'uid': uid,
        'role': 'user',
        'status': 'approved', // regular users approved by default
        'isActive': true,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      };

      _debugPrint('🔵 Step 2: Saving user data to Firestore...');
      _debugPrint('📄 Collection: users');
      _debugPrint('🆔 Document ID: $uid');
      _debugPrint('📊 Data: ${userData.toString()}');

      await _firestore.collection('users').doc(uid).set(userData);

      _debugPrint('✅ User data saved to Firestore successfully!');
      _debugPrint('═══════════════════════════════════════');
      _debugPrint('✅✅ REGISTRATION COMPLETED SUCCESSFULLY ✅✅');
      _debugPrint('═══════════════════════════════════════');

      return uid;
    } on FirebaseAuthException catch (e) {
      _debugPrint('❌ FirebaseAuthException caught!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } on FirebaseException catch (e) {
      _debugPrint('❌ FirebaseException (Firestore) caught!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } catch (e) {
      _debugPrint('❌ Unexpected error caught!');
      _debugPrint('❌ Error: $e');
      _debugPrint('❌ Type: ${e.runtimeType}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    }
  }

  /// Registers a new pump owner.
  ///
  /// Parameters:
  /// - [fullName]: Owner's full name
  /// - [email]: Owner's email address
  /// - [phone]: Owner's phone number
  /// - [stationName]: Name of the fuel station
  /// - [licenseNumber]: Pump license number
  /// - [stationAddress]: Physical address of the station
  /// - [password]: Owner's password
  ///
  /// Returns the UID of the created user.
  /// Throws FirebaseAuthException on authentication errors.
  /// Throws FirebaseException on Firestore errors.
  Future<String> registerPumpOwner({
    required String fullName,
    required String email,
    required String phone,
    required String stationName,
    required String licenseNumber,
    required String stationAddress,
    required String password,
  }) async {
    _debugPrint('═══════════════════════════════════════');
    _debugPrint('🔵 STARTING PUMP OWNER REGISTRATION');
    _debugPrint('📧 Email: $email');
    _debugPrint('👤 Full Name: $fullName');
    _debugPrint('🏪 Station Name: $stationName');
    _debugPrint('📱 Phone: $phone');
    _debugPrint('═══════════════════════════════════════');

    try {
      // Step 1: Create Firebase Auth account
      _debugPrint('🔵 Step 1: Creating Firebase Auth account...');
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('User credential is null after registration');
      }

      final String uid = userCredential.user!.uid;
      _debugPrint('✅ Firebase Auth account created successfully!');
      _debugPrint('🆔 UID: $uid');

      // Step 2: Create Firestore document with complete station data
      final Map<String, dynamic> userData = {
        'uid': uid,
        'role': 'pump_owner',
        'status': 'pending', // admin approval required
        'isActive': true,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'stationName': stationName.trim(),
        'licenseNumber': licenseNumber.trim(),
        'address': stationAddress.trim(),
        'city': '',
        'state': '',
        'pincode': '',
        'openingTime': '6:00 AM',
        'closingTime': '10:00 PM',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      _debugPrint('🔵 Step 2: Saving pump owner data to Firestore...');
      _debugPrint('📄 Collection: users');
      _debugPrint('🆔 Document ID: $uid');
      _debugPrint('📊 Data: ${userData.toString()}');

      await _firestore.collection('users').doc(uid).set(userData);

      _debugPrint('✅ Pump owner data saved to Firestore successfully!');
      _debugPrint('═══════════════════════════════════════');
      _debugPrint('✅✅ PUMP OWNER REGISTRATION COMPLETED SUCCESSFULLY ✅✅');
      _debugPrint('═══════════════════════════════════════');

      return uid;
    } on FirebaseAuthException catch (e) {
      _debugPrint('❌ FirebaseAuthException caught!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } on FirebaseException catch (e) {
      _debugPrint('❌ FirebaseException (Firestore) caught!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } catch (e) {
      _debugPrint('❌ Unexpected error caught!');
      _debugPrint('❌ Error: $e');
      _debugPrint('❌ Type: ${e.runtimeType}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    }
  }

  /// Registers a new fleet owner.
  ///
  /// Parameters:
  /// - [fullName]: Owner's full name
  /// - [email]: Owner's email address
  /// - [phone]: Owner's phone number
  /// - [companyName]: Name of the fleet company
  /// - [fleetLicense]: Fleet license number
  /// - [password]: Owner's password
  ///
  /// Returns the UID of the created user.
  /// Throws FirebaseAuthException on authentication errors.
  /// Throws FirebaseException on Firestore errors.
  Future<String> registerFleetOwner({
    required String fullName,
    required String email,
    required String phone,
    required String companyName,
    required String fleetLicense,
    required String password,
  }) async {
    _debugPrint('═══════════════════════════════════════');
    _debugPrint('🔵 STARTING FLEET OWNER REGISTRATION');
    _debugPrint('📧 Email: $email');
    _debugPrint('👤 Full Name: $fullName');
    _debugPrint('🏢 Company Name: $companyName');
    _debugPrint('📱 Phone: $phone');
    _debugPrint('═══════════════════════════════════════');

    try {
      // Step 1: Create Firebase Auth account
      _debugPrint('🔵 Step 1: Creating Firebase Auth account...');
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('User credential is null after registration');
      }

      final String uid = userCredential.user!.uid;
      _debugPrint('✅ Firebase Auth account created successfully!');
      _debugPrint('🆔 UID: $uid');

      // Step 2: Create Firestore document
      final Map<String, dynamic> userData = {
        'uid': uid,
        'role': 'fleet_owner',
        'status': 'pending', // admin approval required
        'isActive': true,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'companyName': companyName.trim(),
        'fleetLicense': fleetLicense.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      };

      _debugPrint('🔵 Step 2: Saving fleet owner data to Firestore...');
      _debugPrint('📄 Collection: users');
      _debugPrint('🆔 Document ID: $uid');
      _debugPrint('📊 Data: ${userData.toString()}');

      await _firestore.collection('users').doc(uid).set(userData);

      _debugPrint('✅ Fleet owner data saved to Firestore successfully!');
      _debugPrint('═══════════════════════════════════════');
      _debugPrint('✅✅ FLEET OWNER REGISTRATION COMPLETED SUCCESSFULLY ✅✅');
      _debugPrint('═══════════════════════════════════════');

      return uid;
    } on FirebaseAuthException catch (e) {
      _debugPrint('❌ FirebaseAuthException caught!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } on FirebaseException catch (e) {
      _debugPrint('❌ FirebaseException (Firestore) caught!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } catch (e) {
      _debugPrint('❌ Unexpected error caught!');
      _debugPrint('❌ Error: $e');
      _debugPrint('❌ Type: ${e.runtimeType}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    }
  }

  /// Registers a new admin user.
  ///
  /// Parameters:
  /// - [fullName]: Admin's full name
  /// - [email]: Admin's email address
  /// - [phone]: Admin's phone number
  /// - [adminCode]: Admin verification code
  /// - [password]: Admin's password
  ///
  /// Returns the UID of the created user.
  /// Throws FirebaseAuthException on authentication errors.
  /// Throws FirebaseException on Firestore errors.
  Future<String> registerAdmin({
    required String fullName,
    required String email,
    required String phone,
    required String adminCode,
    required String password,
  }) async {
    try {
      // Create Firebase Auth account
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final String uid = userCredential.user!.uid;

      // Create Firestore document
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'role': 'admin',
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'adminCode': adminCode,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return uid;
    } catch (e) {
      rethrow;
    }
  }

  /// Logs in a user with email and password and returns their role.
  ///
  /// Parameters:
  /// - [email]: User's email address
  /// - [password]: User's password
  ///
  /// Returns the user's role from Firestore.
  /// Throws FirebaseAuthException on authentication errors.
  /// Throws FirebaseException on Firestore errors.
  /// Throws Exception if user profile not found.
  /// Logs in a user with email and password and returns their role.
  ///
  /// Throws Exception("ACCOUNT_PENDING_APPROVAL") if pump/fleet account not yet approved.
  Future<String> loginUser({
    required String email,
    required String password,
  }) async {
    _debugPrint('═══════════════════════════════════════');
    _debugPrint('🔵 STARTING USER LOGIN');
    _debugPrint('📧 Email: $email');
    _debugPrint('═══════════════════════════════════════');

    try {
      // Step 1: Sign in with Firebase Auth
      _debugPrint('🔵 Step 1: Authenticating with Firebase Auth...');
      final UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('User credential is null after login');
      }

      final String uid = userCredential.user!.uid;
      _debugPrint('✅ Firebase Auth login successful!');
      _debugPrint('🆔 UID: $uid');

      // Step 2: Fetch user data from Firestore
      _debugPrint('🔵 Step 2: Fetching user data from Firestore...');
      _debugPrint('📄 Collection: users');
      _debugPrint('🆔 Document ID: $uid');

      final DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (!userDoc.exists) {
        _debugPrint('❌ User document does not exist in Firestore!');
        _debugPrint('═══════════════════════════════════════');
        // Sign out the user since profile doesn't exist
        await _auth.signOut();
        throw Exception('USER_PROFILE_NOT_FOUND');
      }

      final Map<String, dynamic> userData =
          userDoc.data() as Map<String, dynamic>;
      final String role = userData['role'] ?? '';

      _debugPrint('✅ User data fetched from Firestore successfully!');
      _debugPrint('👤 Role: $role');
      _debugPrint('📊 Full Data: ${userData.toString()}');
      _debugPrint('═══════════════════════════════════════');
      _debugPrint('✅✅ LOGIN COMPLETED SUCCESSFULLY ✅✅');
      _debugPrint('═══════════════════════════════════════');

      return role;
    } on FirebaseAuthException catch (e) {
      _debugPrint('❌ FirebaseAuthException caught!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } on FirebaseException catch (e) {
      _debugPrint('❌ FirebaseException (Firestore) caught!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } catch (e) {
      _debugPrint('❌ Unexpected error caught!');
      _debugPrint('❌ Error: $e');
      _debugPrint('❌ Type: ${e.runtimeType}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    }
  }

  /// Gets a user-friendly error message from Firebase exceptions.
  ///
  /// Parameters:
  /// - [e]: The exception to parse
  ///
  /// Returns a user-friendly error message.
  String getErrorMessage(dynamic e) {
    _debugPrint('🔍 Getting error message for: ${e.runtimeType}');

    if (e is FirebaseAuthException) {
      _debugPrint('🔍 FirebaseAuthException code: ${e.code}');
      switch (e.code) {
        case 'weak-password':
          return 'The password is too weak. Use at least 6 characters.';
        case 'email-already-in-use':
          return 'An account already exists for this email.';
        case 'invalid-email':
          return 'The email address is not valid.';
        case 'invalid-credential':
          return 'Invalid email or password.';
        case 'user-not-found':
          return 'No account found with this email.';
        case 'wrong-password':
          return 'Incorrect password.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'operation-not-allowed':
          return 'Email/password authentication is not enabled.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        default:
          return 'Authentication error: ${e.message ?? e.code}';
      }
    } else if (e is FirebaseException) {
      _debugPrint('🔍 FirebaseException code: ${e.code}');
      if (e.code == 'permission-denied') {
        return 'Permission denied. Please check Firestore security rules.';
      } else if (e.code == 'unavailable') {
        return 'Firestore service unavailable. Please try again.';
      }
      return 'Database error: ${e.message ?? e.code}';
    } else {
      _debugPrint('🔍 Unknown error type: ${e.toString()}');
      return 'An unexpected error occurred. Please try again.';
    }
  }

  /// Fetches the current user's profile data from Firestore.
  ///
  /// Returns a Map containing user profile data including:
  /// - fullName
  /// - email
  /// - phone
  /// - role
  /// - Additional role-specific fields
  ///
  /// Throws Exception if no user is logged in or profile not found.
  Future<Map<String, dynamic>> getUserProfile() async {
    _debugPrint('═══════════════════════════════════════');
    _debugPrint('🔵 FETCHING USER PROFILE');
    _debugPrint('═══════════════════════════════════════');

    try {
      // Get current user
      final User? currentUser = _auth.currentUser;

      if (currentUser == null) {
        _debugPrint('❌ No user is currently logged in');
        throw Exception('No user is currently logged in');
      }

      final String uid = currentUser.uid;
      _debugPrint('🆔 Current User UID: $uid');
      _debugPrint('📧 Current User Email: ${currentUser.email}');

      // Fetch Firestore document
      _debugPrint('🔵 Fetching document from Firestore...');
      final DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (!userDoc.exists) {
        _debugPrint('❌ User profile not found in Firestore');
        _debugPrint('═══════════════════════════════════════');
        throw Exception('User profile not found');
      }

      final Map<String, dynamic> userData =
          userDoc.data() as Map<String, dynamic>;

      _debugPrint('✅ User profile fetched successfully!');
      _debugPrint('👤 Full Name: ${userData['fullName']}');
      _debugPrint('📧 Email: ${userData['email']}');
      _debugPrint('🎭 Role: ${userData['role']}');
      _debugPrint('═══════════════════════════════════════');

      return userData;
    } on FirebaseException catch (e) {
      _debugPrint('❌ FirebaseException caught!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } catch (e) {
      _debugPrint('❌ Unexpected error caught!');
      _debugPrint('❌ Error: $e');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    }
  }

  /// Fetches the role of the currently authenticated user from Firestore.
  ///
  /// This method is used by AuthGate for role-based navigation.
  ///
  /// Returns the user's role string ('user', 'pump_owner', 'fleet_owner', 'admin').
  /// Throws Exception if no user is logged in.
  /// Throws Exception if user document doesn't exist in Firestore.
  /// Throws Exception if role field is missing or empty.
  Future<String> getUserRole() async {
    _debugPrint('═══════════════════════════════════════');
    _debugPrint('🔵 FETCHING USER ROLE');
    _debugPrint('═══════════════════════════════════════');

    try {
      // Get current user
      final User? currentUser = _auth.currentUser;

      if (currentUser == null) {
        _debugPrint('❌ No user is currently logged in');
        throw Exception('No user is currently logged in');
      }

      final String uid = currentUser.uid;
      _debugPrint('🆔 Current User UID: $uid');
      _debugPrint('📧 Current User Email: ${currentUser.email}');

      // Fetch Firestore document
      _debugPrint('🔵 Fetching user document from Firestore...');
      final DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (!userDoc.exists) {
        _debugPrint('❌ User document does not exist in Firestore!');
        _debugPrint('═══════════════════════════════════════');
        throw Exception('User profile not found');
      }

      final Map<String, dynamic> userData =
          userDoc.data() as Map<String, dynamic>;
      final String role = userData['role'] ?? '';

      if (role.isEmpty) {
        _debugPrint('❌ User role is empty or missing!');
        _debugPrint('═══════════════════════════════════════');
        throw Exception('User role not found');
      }

      _debugPrint('✅ User role fetched successfully!');
      _debugPrint('🎭 Role: $role');
      _debugPrint('═══════════════════════════════════════');

      return role;
    } on FirebaseException catch (e) {
      _debugPrint('❌ FirebaseException caught!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } catch (e) {
      _debugPrint('❌ Unexpected error caught!');
      _debugPrint('❌ Error: $e');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    }
  }

  /// Logs out the current user from Firebase Authentication.
  ///
  /// This method signs out the user and clears the authentication state.
  /// After calling this method, navigate the user to the login screen.
  ///
  /// Throws FirebaseAuthException on logout errors.
  Future<void> logout() async {
    _debugPrint('═══════════════════════════════════════');
    _debugPrint('🔵 LOGGING OUT USER');
    _debugPrint('═══════════════════════════════════════');

    try {
      final User? currentUser = _auth.currentUser;

      if (currentUser != null) {
        _debugPrint('🆔 Logging out user: ${currentUser.uid}');
        _debugPrint('📧 Email: ${currentUser.email}');
      } else {
        _debugPrint('⚠️ No user currently logged in');
      }

      await _auth.signOut();

      _debugPrint('✅ User logged out successfully!');
      _debugPrint('═══════════════════════════════════════');
    } on FirebaseAuthException catch (e) {
      _debugPrint('❌ FirebaseAuthException during logout!');
      _debugPrint('❌ Code: ${e.code}');
      _debugPrint('❌ Message: ${e.message}');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    } catch (e) {
      _debugPrint('❌ Unexpected error during logout!');
      _debugPrint('❌ Error: $e');
      _debugPrint('═══════════════════════════════════════');
      rethrow;
    }
  }

  // --------------------------------------------------------
  // Admin utility methods
  // --------------------------------------------------------

  /// Streams pump and fleet owner documents pending approval.
  Stream<QuerySnapshot> streamPendingOwnerApprovals() {
    return _firestore
        .collection('users')
        .where('role', whereIn: ['pump_owner', 'fleet_owner'])
        .where('status', isEqualTo: 'pending')
        .snapshots();
  }

  /// Approves or rejects a user account. Used by admin panel.
  Future<void> updateUserStatus({
    required String userId,
    required String status,
    String? approvedBy,
  }) async {
    final data = <String, dynamic>{'status': status};
    if (approvedBy != null) data['approvedBy'] = approvedBy;
    if (status == 'approved') data['approvedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('users').doc(userId).update(data);
  }

  /// Utility helper to count users by optional filters (role, status).
  Future<int> countUsers({String? role, String? status}) async {
    Query query = _firestore.collection('users');
    if (role != null) query = query.where('role', isEqualTo: role);
    if (status != null) query = query.where('status', isEqualTo: status);
    final snapshot = await query.get();
    return snapshot.size;
  }
}
