import 'package:flutter/material.dart';
import '../../../../core/constants/owner_colors.dart';

/// Fleet Wallet Page
/// Shows wallet balance and transaction history
class FleetWalletPage extends StatelessWidget {
  const FleetWalletPage({Key? key}) : super(key: key);

  // Dummy transaction data
  final List<Map<String, dynamic>> transactions = const [
    {
      'id': 'TXN001',
      'type': 'debit',
      'amount': 2500.00,
      'description': 'Fuel Payment - Tata Ace',
      'date': '2024-01-15',
      'status': 'completed',
    },
    {
      'id': 'TXN002',
      'type': 'credit',
      'amount': 10000.00,
      'description': 'Wallet Recharge',
      'date': '2024-01-14',
      'status': 'completed',
    },
    {
      'id': 'TXN003',
      'type': 'debit',
      'amount': 3200.00,
      'description': 'CNG Refill - Eeco',
      'date': '2024-01-13',
      'status': 'completed',
    },
    {
      'id': 'TXN004',
      'type': 'debit',
      'amount': 4500.00,
      'description': 'Diesel - Bolero Pickup',
      'date': '2024-01-12',
      'status': 'completed',
    },
    {
      'id': 'TXN005',
      'type': 'debit',
      'amount': 1800.00,
      'description': 'Petrol - Multiple Vehicles',
      'date': '2024-01-11',
      'status': 'pending',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.backgroundWhite,
      appBar: AppBar(
        title: const Text("Wallet & Payments"),
        elevation: 0,
        backgroundColor: OwnerColors.primaryGreen,
        foregroundColor: OwnerColors.textWhite,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(OwnerColors.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wallet Balance Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [OwnerColors.primaryGreen, OwnerColors.customerBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
                boxShadow: OwnerColors.standardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet,
                        color: OwnerColors.textWhite,
                        size: 32,
                      ),
                      SizedBox(width: 12),
                      Text(
                        "Wallet Balance",
                        style: TextStyle(
                          fontSize: 16,
                          color: OwnerColors.textWhite,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "₹ 45,750.00",
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: OwnerColors.textWhite,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.add),
                          label: const Text("Add Money"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: OwnerColors.textWhite,
                            foregroundColor: OwnerColors.primaryGreen,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  OwnerColors.buttonBorderRadius),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Transaction History
            const Text(
              "Recent Transactions",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: OwnerColors.textPrimary,
              ),
            ),
            const SizedBox(height: OwnerColors.sectionSpacing),

            // Transaction List
            ...transactions.map((txn) => _buildTransactionCard(txn)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    final bool isDebit = transaction['type'] == 'debit';
    final bool isPending = transaction['status'] == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(OwnerColors.cardPadding),
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        boxShadow: OwnerColors.standardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDebit
                  ? OwnerColors.errorRed.withOpacity(0.1)
                  : OwnerColors.successGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isDebit ? Icons.arrow_upward : Icons.arrow_downward,
              color: isDebit ? OwnerColors.errorRed : OwnerColors.successGreen,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction['description'] ?? 'Transaction',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: OwnerColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      transaction['date'] ?? 'N/A',
                      style: const TextStyle(
                        fontSize: 12,
                        color: OwnerColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "• ${transaction['id']}",
                      style: const TextStyle(
                        fontSize: 12,
                        color: OwnerColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${isDebit ? '-' : '+'} ₹${transaction['amount'].toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color:
                      isDebit ? OwnerColors.errorRed : OwnerColors.successGreen,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPending
                      ? OwnerColors.sosOrange.withOpacity(0.1)
                      : OwnerColors.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  transaction['status'].toString().toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isPending
                        ? OwnerColors.sosOrange
                        : OwnerColors.successGreen,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
