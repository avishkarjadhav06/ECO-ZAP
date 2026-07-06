import 'package:flutter/material.dart';
import 'package:petrol_pump_booking/features/auth/presentation/pages/admin_registration_page.dart';
import 'package:petrol_pump_booking/features/auth/presentation/pages/fleet_owner_registration_page.dart';
import 'package:petrol_pump_booking/features/auth/presentation/pages/pump_owner_registration_page.dart';
import 'package:petrol_pump_booking/features/auth/presentation/pages/user_registration_page.dart';

/// Screen for selecting user role before registration.
class ChooseRolePage extends StatefulWidget {
  const ChooseRolePage({super.key});

  @override
  State<ChooseRolePage> createState() => _ChooseRolePageState();
}

/// State for role selection page managing user's role choice.
class _ChooseRolePageState extends State<ChooseRolePage> {
  String? selectedRole;

  /// Builds the role selection screen with grid of role cards.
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
          "Choose Your Role",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      /// 🔹 TAP OUTSIDE TO DESELECT
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          setState(() {
            selectedRole = null;
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 30),
              const Text(
                "Select your role to get started",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              /// 🔹 GRID (absorbs taps so selection is not cancelled)
              GestureDetector(
                onTap: () {}, // absorbs tap
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.95,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    roleCard(
                      roleKey: 'user',
                      icon: Icons.person,
                      iconBg: const Color(0xFFE3F2FD),
                      iconColor: Colors.blue,
                      title: "User",
                      subtitle: "Book fuel & services",
                    ),
                    roleCard(
                      roleKey: 'pumpOwner',
                      icon: Icons.local_gas_station,
                      iconBg: const Color(0xFFE8F5E9),
                      iconColor: Colors.green,
                      title: "Pump Owner",
                      subtitle: "Manage your station",
                    ),
                    roleCard(
                      roleKey: 'fleetOwner',
                      icon: Icons.local_shipping,
                      iconBg: const Color(0xFFFFF3E0),
                      iconColor: Colors.orange,
                      title: "Fleet Owner",
                      subtitle: "Manage fleet bookings",
                    ),
                    roleCard(
                      roleKey: 'admin',
                      icon: Icons.admin_panel_settings,
                      iconBg: const Color(0xFFFCE4EC),
                      iconColor: Colors.red,
                      title: "Admin",
                      subtitle: "System administration",
                    ),
                  ],
                ),
              ),

              const Spacer(),

              /// 🔹 CONFIRM BUTTON
              if (selectedRole != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // UI/layout unchanged. Only route the selected role.
                      if (selectedRole == 'user') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const UserRegistrationPage(),
                          ),
                        );
                        return;
                      }

                      if (selectedRole == 'admin') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AdminRegisterScreen(),
                          ),
                        );
                        return;
                      }

                      if (selectedRole == 'fleetOwner') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FleetOwnerRegisterScreen(),
                          ),
                        );
                        return;
                      }

                      if (selectedRole == 'pumpOwner') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PumpOwnerRegisterScreen(),
                          ),
                        );
                        return;
                      }

                      // Other roles: keep existing/placeholder navigation.
                      Navigator.pushNamed(context, '/$selectedRole');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Confirm",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              /// 🔹 LOGIN TEXT
              GestureDetector(
                onTap: () {
                  Navigator.pop(context); // or navigate to login page
                },
                child: const Text(
                  "Already have an account? Login",
                  style: TextStyle(
                    color: Color(0xFF2E7D32),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a selectable role card with icon and description.
  Widget roleCard({
    required String roleKey,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    final bool isSelected = selectedRole == roleKey;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRole = roleKey;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green.shade100 : const Color(0xFFF7F8EE),
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? Border.all(color: Colors.green, width: 2) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.32),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: iconBg,
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.green : Colors.black,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color:
                      isSelected ? Colors.green.shade700 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
