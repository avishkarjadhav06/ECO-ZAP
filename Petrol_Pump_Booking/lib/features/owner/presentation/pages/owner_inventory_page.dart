import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Inventory management page for petrol pump owners with editable items
class OwnerInventoryPage extends StatefulWidget {
  const OwnerInventoryPage({Key? key}) : super(key: key);

  @override
  State<OwnerInventoryPage> createState() => _OwnerInventoryPageState();
}

class _OwnerInventoryPageState extends State<OwnerInventoryPage> {
  // Inventory data (ready for backend integration)
  String petrolQuantity = "5000";
  String dieselQuantity = "3000";
  String cngSlots = "2";
  String evChargerPower = "50";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colorScheme.surface,
        title: const Text(
          "Inventory",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {},
            tooltip: "Inventory History",
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildInventoryItem(
              colorScheme,
              title: "Petrol",
              quantity: "$petrolQuantity L",
              icon: Icons.local_gas_station,
              iconColor: Colors.orange,
              unit: "Liters",
              onEdit: () => _showEditBottomSheet(
                context,
                title: "Petrol",
                currentValue: petrolQuantity,
                unit: "Liters",
                onSave: (value) {
                  setState(() => petrolQuantity = value);
                },
              ),
            ),
            const SizedBox(height: 12),
            _buildInventoryItem(
              colorScheme,
              title: "Diesel",
              quantity: "$dieselQuantity L",
              icon: Icons.local_gas_station,
              iconColor: Colors.purple,
              unit: "Liters",
              onEdit: () => _showEditBottomSheet(
                context,
                title: "Diesel",
                currentValue: dieselQuantity,
                unit: "Liters",
                onSave: (value) {
                  setState(() => dieselQuantity = value);
                },
              ),
            ),
            const SizedBox(height: 12),
            _buildInventoryItem(
              colorScheme,
              title: "CNG",
              quantity: "$cngSlots Slots",
              icon: Icons.propane_tank,
              iconColor: Colors.blue,
              unit: "Slots",
              onEdit: () => _showEditBottomSheet(
                context,
                title: "CNG Slots",
                currentValue: cngSlots,
                unit: "Slots",
                onSave: (value) {
                  setState(() => cngSlots = value);
                },
              ),
            ),
            const SizedBox(height: 12),
            _buildInventoryItem(
              colorScheme,
              title: "EV Charger",
              quantity: "$evChargerPower kW Available",
              icon: Icons.ev_station,
              iconColor: Colors.green,
              unit: "kW",
              onEdit: () => _showEditBottomSheet(
                context,
                title: "EV Charger Power",
                currentValue: evChargerPower,
                unit: "kW",
                onSave: (value) {
                  setState(() => evChargerPower = value);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryItem(
    ColorScheme colorScheme, {
    required String title,
    required String quantity,
    required IconData icon,
    required Color iconColor,
    required String unit,
    required VoidCallback onEdit,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    quantity,
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurface.withOpacity(0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.edit_outlined,
                color: colorScheme.primary,
              ),
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );
  }

  void _showEditBottomSheet(
    BuildContext context, {
    required String title,
    required String currentValue,
    required String unit,
    required Function(String) onSave,
  }) {
    final controller = TextEditingController(text: currentValue);
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "Edit $title",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    labelText: unit,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    suffixText: unit,
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Cancel",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (controller.text.isNotEmpty) {
                            onSave(controller.text);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("$title updated successfully"),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Save",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
