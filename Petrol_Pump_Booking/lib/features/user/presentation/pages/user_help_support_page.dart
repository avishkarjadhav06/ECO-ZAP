import 'package:flutter/material.dart';

/// Page displaying help and support information.
class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFF2F4EF);
    const Color greenColor = Color(0xFF2E7D32);
    const Color lightGreen = Color(0xFFE6F2E8);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          "Help & Support",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSection(
                title: "Contact Us",
                icon: Icons.contact_support,
                iconColor: greenColor,
                iconBg: lightGreen,
                children: [
                  _buildInfoTile(
                    Icons.email,
                    "Email",
                    "support@petrolfuel.com",
                  ),
                  const SizedBox(height: 12),
                  _buildInfoTile(
                    Icons.phone,
                    "Phone",
                    "+91 1800 123 4567",
                  ),
                  const SizedBox(height: 12),
                  _buildInfoTile(
                    Icons.schedule,
                    "Working Hours",
                    "Mon - Sat: 9:00 AM - 6:00 PM",
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildSection(
                title: "Frequently Asked Questions",
                icon: Icons.help_outline,
                iconColor: greenColor,
                iconBg: lightGreen,
                children: [
                  _buildFAQTile(
                    "How do I book a CNG slot?",
                    "Navigate to the 'Book CNG' section from the dashboard and select your preferred station.",
                  ),
                  const Divider(height: 24),
                  _buildFAQTile(
                    "How do I cancel my booking?",
                    "Go to 'My Bookings' and tap on the booking you want to cancel.",
                  ),
                  const Divider(height: 24),
                  _buildFAQTile(
                    "What payment methods are accepted?",
                    "We accept UPI, Credit/Debit Cards, Net Banking, and Wallet payments.",
                  ),
                  const Divider(height: 24),
                  _buildFAQTile(
                    "How do I find nearby stations?",
                    "Use the 'Find Stations' feature to view all nearby petrol, CNG, and EV charging stations.",
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildSection(
                title: "About App",
                icon: Icons.info_outline,
                iconColor: greenColor,
                iconBg: lightGreen,
                children: [
                  const Text(
                    "Petrol Pump Booking",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Version 1.0.0",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Your all-in-one solution for booking fuel stations, finding nearby CNG and EV charging points, and managing your bookings efficiently.",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.black54, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFAQTile(String question, String answer) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          answer,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
