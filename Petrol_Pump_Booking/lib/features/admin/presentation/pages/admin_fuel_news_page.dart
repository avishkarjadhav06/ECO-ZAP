import 'package:flutter/material.dart';
import '../../../../core/constants/owner_colors.dart';

/// Admin fuel news management page.
/// 
/// Design System: Uses centralized OwnerColors for consistency.
class AdminFuelNewsPage extends StatelessWidget {
  const AdminFuelNewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Static news data - ready for dynamic integration
    final newsList = [
      {
        "title": "Petrol Price Update",
        "description": "Latest petrol price updates across India",
        "date": "2 hours ago",
        "category": "Price Update",
      },
      {
        "title": "CNG Price Hike",
        "description": "Recent CNG price changes in major cities",
        "date": "5 hours ago",
        "category": "Price Update",
      },
      {
        "title": "Diesel Price Update",
        "description": "Daily diesel price revision news",
        "date": "1 day ago",
        "category": "Price Update",
      },
      {
        "title": "Electric Vehicle News",
        "description": "Latest EV launches and policy updates",
        "date": "2 days ago",
        "category": "EV News",
      },
      {
        "title": "Fuel Policy & Taxes",
        "description": "Government decisions affecting fuel prices",
        "date": "3 days ago",
        "category": "Policy",
      },
    ];

    return Scaffold(
      backgroundColor: OwnerColors.backgroundLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: OwnerColors.backgroundWhite,
        title: const Text(
          "Fuel News",
          style: TextStyle(
            color: OwnerColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: OwnerColors.iconPrimary),
            onPressed: () {
              // TODO: Add new news article
            },
          ),
        ],
      ),
      body: newsList.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(OwnerColors.pagePadding),
              itemCount: newsList.length,
              itemBuilder: (context, index) {
                final news = newsList[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: OwnerColors.sectionSpacing),
                  child: _NewsCard(
                    title: news["title"]!,
                    description: news["description"]!,
                    date: news["date"]!,
                    category: news["category"]!,
                    onEdit: () {
                      // TODO: Edit news article
                    },
                    onDelete: () {
                      // TODO: Delete news article
                    },
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.newspaper,
            size: 80,
            color: OwnerColors.iconSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            "No News Articles",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: OwnerColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Add your first news article",
            style: TextStyle(
              fontSize: 14,
              color: OwnerColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// News card widget
class _NewsCard extends StatelessWidget {
  final String title;
  final String description;
  final String date;
  final String category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _NewsCard({
    required this.title,
    required this.description,
    required this.date,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  Color _getCategoryColor() {
    switch (category.toLowerCase()) {
      case 'price update':
        return OwnerColors.sosOrange;
      case 'ev news':
        return OwnerColors.customerBlue;
      case 'policy':
        return OwnerColors.primaryGreen;
      default:
        return OwnerColors.iconSecondary;
    }
  }

  IconData _getCategoryIcon() {
    switch (category.toLowerCase()) {
      case 'price update':
        return Icons.trending_up;
      case 'ev news':
        return Icons.electric_car;
      case 'policy':
        return Icons.policy;
      default:
        return Icons.article;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor();
    
    return Container(
      decoration: BoxDecoration(
        color: OwnerColors.backgroundWhite,
        borderRadius: BorderRadius.circular(OwnerColors.cardBorderRadius),
        boxShadow: OwnerColors.standardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with category badge
          Container(
            padding: const EdgeInsets.all(OwnerColors.cardPadding),
            decoration: BoxDecoration(
              color: OwnerColors.lightGreen,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(OwnerColors.cardBorderRadius),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(OwnerColors.buttonBorderRadius),
                  ),
                  child: Icon(
                    _getCategoryIcon(),
                    color: categoryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: OwnerColors.elementSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: categoryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(OwnerColors.smallBorderRadius),
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: categoryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 12,
                            color: OwnerColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            date,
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
              ],
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.all(OwnerColors.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: OwnerColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: OwnerColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          
          // Actions
          const Divider(height: 1, color: OwnerColors.borderLight),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text("Edit"),
                  style: TextButton.styleFrom(
                    foregroundColor: OwnerColors.primaryGreen,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, size: 18),
                  label: const Text("Delete"),
                  style: TextButton.styleFrom(
                    foregroundColor: OwnerColors.errorRed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
