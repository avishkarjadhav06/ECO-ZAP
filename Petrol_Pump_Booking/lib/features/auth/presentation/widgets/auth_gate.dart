import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../pages/login_page.dart';
import '../../../user/presentation/pages/user_main_page.dart';
import '../../../owner/presentation/pages/owner_main_page.dart';
import '../../../fleet/presentation/pages/fleet_main_page.dart';
import '../../../admin/presentation/pages/admin_main_page.dart';

/// Authentication gate that handles persistent login and role-based navigation.
///
/// This widget:
/// - Listens to Firebase Auth state changes
/// - Automatically redirects to LoginPage if user is not authenticated
/// - Fetches user role from Firestore when authenticated
/// - Navigates to appropriate dashboard based on user role
/// - Shows loading indicator during authentication state check
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show loading indicator while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // User is not logged in - show LoginPage
        if (!snapshot.hasData || snapshot.data == null) {
          return const LoginPage();
        }

        // User is logged in - fetch role and navigate to appropriate dashboard
        return _RoleBasedNavigator(user: snapshot.data!);
      },
    );
  }
}

/// Internal widget that fetches user role from Firestore and navigates accordingly.
class _RoleBasedNavigator extends StatelessWidget {
  final User user;

  const _RoleBasedNavigator({required this.user});

  /// Fetches the user's role from Firestore.
  ///
  /// Returns the role string from the user's Firestore document.
  /// Throws an exception if the user document doesn't exist or role is missing.
  Future<String> _getUserRole() async {
    try {
      final DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        // User document doesn't exist - sign out and show login
        await FirebaseAuth.instance.signOut();
        throw Exception('User profile not found');
      }

      final Map<String, dynamic> userData =
          userDoc.data() as Map<String, dynamic>;
      final String role = userData['role'] ?? '';
      final String status = (userData['status'] ?? '').toString().toLowerCase();

      if (role.isEmpty) {
        // Role is missing - sign out and show login
        await FirebaseAuth.instance.signOut();
        throw Exception('User role not found');
      }

      // Prevent unapproved pump/fleet owners from accessing dashboards
      if ((role == 'pump_owner' || role == 'fleet_owner') &&
          status != 'approved') {
        await FirebaseAuth.instance.signOut();
        throw Exception('ACCOUNT_PENDING_APPROVAL');
      }

      return role;
    } catch (e) {
      // On any error, sign out the user
      await FirebaseAuth.instance.signOut();
      rethrow;
    }
  }

  /// Returns the appropriate dashboard widget based on user role.
  ///
  /// Role mapping:
  /// - 'user' -> UserMainPage
  /// - 'pump_owner' -> OwnerMainPage
  /// - 'fleet_owner' -> FleetMainPage
  /// - 'admin' -> AdminMainPage
  ///
  /// If role doesn't match any known role, signs out and shows login.
  Widget _getPageForRole(String role) {
    switch (role) {
      case 'user':
        return const UserMainPage();
      case 'pump_owner':
        return const OwnerMainPage();
      case 'fleet_owner':
        return const FleetMainPage();
      case 'admin':
        return const AdminMainPage();
      default:
        // Unknown role - sign out and show login
        FirebaseAuth.instance.signOut();
        return const LoginPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _getUserRole(),
      builder: (context, snapshot) {
        // Show loading indicator while fetching role
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading...',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          );
        }

        // Error occurred while fetching role
        if (snapshot.hasError) {
          final err = snapshot.error.toString();
          if (err.contains('ACCOUNT_PENDING_APPROVAL')) {
            // show simple pending screen
            return _PendingApprovalScreen();
          }
          // other errors - return to login page on error
          return const LoginPage();
        }

        // Successfully fetched role - navigate to appropriate dashboard
        if (snapshot.hasData) {
          final String role = snapshot.data!;
          return _getPageForRole(role);
        }

        // Fallback to login page
        return const LoginPage();
      },
    );
  }
}

// ---------------------------------------------
// helper widget for pending approval message
// ---------------------------------------------

class _PendingApprovalScreen extends StatelessWidget {
  const _PendingApprovalScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.hourglass_empty, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              const Text(
                'Account Pending Approval',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Your account is awaiting admin approval. Please check back later.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                },
                child: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
