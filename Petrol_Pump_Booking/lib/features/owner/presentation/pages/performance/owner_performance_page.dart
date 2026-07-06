import 'package:flutter/material.dart';
import 'revenue_tab.dart';
import 'customers_tab.dart';
import 'services_tab.dart';

/// Performance reports page with tabbed interface for revenue, customers, and services.
/// 
/// Design System (matching Dashboard):
/// - Background: Colors.white
/// - Primary color: Color(0xFF2E7D32) - Green
/// - Tab indicator: Green
/// - Font: Title 22px w600, Tabs 15px w600
class OwnerPerformancePage extends StatefulWidget {
  const OwnerPerformancePage({Key? key}) : super(key: key);

  @override
  State<OwnerPerformancePage> createState() => _OwnerPerformancePageState();
}

class _OwnerPerformancePageState extends State<OwnerPerformancePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Dashboard design tokens
  static const Color greenColor = Color(0xFF2E7D32);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Performance Reports",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 22,
            color: Colors.black,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text("Downloading report..."),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              );
            },
            tooltip: "Download Report",
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: greenColor,
          labelColor: greenColor,
          unselectedLabelColor: Colors.grey,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          tabs: const [
            Tab(text: "Revenue"),
            Tab(text: "Customers"),
            Tab(text: "Services"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          RevenueTab(),
          CustomersTab(),
          ServicesTab(),
        ],
      ),
    );
  }
}
