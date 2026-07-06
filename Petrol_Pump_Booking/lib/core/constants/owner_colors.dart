import 'package:flutter/material.dart';

/// Centralized color palette for Owner and Admin modules.
/// 
/// This ensures visual consistency across the application.
/// All colors are extracted from the Dashboard design system.
class OwnerColors {
  // Private constructor to prevent instantiation
  OwnerColors._();

  // ========================================
  // PRIMARY BRAND COLORS
  // ========================================
  
  /// Primary green color - Main brand color
  static const Color primaryGreen = Color(0xFF2E7D32);
  
  /// Light green background - Subtle backgrounds
  static const Color lightGreen = Color(0xFFE6F2E8);
  
  /// Dark green - For darker variants
  static const Color darkGreen = Color(0xFF1B5E20);

  // ========================================
  // ACCENT COLORS
  // ========================================
  
  /// Customer/Info accent - Blue theme
  static const Color customerBlue = Colors.blue;
  
  /// SOS/Alert accent - Orange/Warning theme
  static const Color sosOrange = Colors.orange;
  
  /// Success indicator - Bright green
  static const Color successGreen = Color(0xFF4CAF50);
  
  /// Error/Danger - Red theme
  static const Color errorRed = Colors.red;

  // ========================================
  // BACKGROUND COLORS
  // ========================================
  
  /// Pure white background
  static const Color backgroundWhite = Colors.white;
  
  /// Light grey background
  static const Color backgroundLight = Color(0xFFF2F4EF);
  
  /// Very light grey for subtle backgrounds
  static const Color backgroundGrey = Color(0xFFFAFAFA);

  // ========================================
  // TEXT COLORS
  // ========================================
  
  /// Primary text - Dark/Black
  static const Color textPrimary = Colors.black87;
  
  /// Secondary text - Grey
  static const Color textSecondary = Colors.grey;
  
  /// Light text - For subtle information
  static const Color textLight = Color(0xFF9E9E9E);
  
  /// White text - For dark backgrounds
  static const Color textWhite = Colors.white;

  // ========================================
  // SHADOW COLORS
  // ========================================
  
  /// Light shadow for standard cards
  static const Color shadowLight = Colors.black12;
  
  /// Medium shadow for elevated cards
  static const Color shadowMedium = Colors.black26;
  
  /// Strong shadow for modals/dialogs
  static const Color shadowStrong = Colors.black38;

  // ========================================
  // ICON COLORS
  // ========================================
  
  /// Primary icon color
  static const Color iconPrimary = primaryGreen;
  
  /// Secondary icon color
  static const Color iconSecondary = Colors.grey;
  
  /// Light icon color
  static const Color iconLight = Color(0xFFBDBDBD);

  // ========================================
  // BORDER COLORS
  // ========================================
  
  /// Light border
  static const Color borderLight = Color(0xFFE0E0E0);
  
  /// Medium border
  static const Color borderMedium = Color(0xFFBDBDBD);

  // ========================================
  // GRADIENT COLORS
  // ========================================
  
  /// Revenue gradient start
  static const Color gradientGreenStart = Color(0xFF66BB6A);
  
  /// Revenue gradient end
  static const Color gradientGreenEnd = Color(0xFF2E7D32);

  // ========================================
  // DESIGN SYSTEM CONSTANTS
  // ========================================
  
  /// Standard card border radius
  static const double cardBorderRadius = 18.0;
  
  /// Button border radius
  static const double buttonBorderRadius = 12.0;
  
  /// Small border radius
  static const double smallBorderRadius = 8.0;
  
  /// Standard card padding
  static const double cardPadding = 20.0;
  
  /// Page padding
  static const double pagePadding = 20.0;
  
  /// Section spacing
  static const double sectionSpacing = 16.0;
  
  /// Element spacing
  static const double elementSpacing = 12.0;
  
  /// Small spacing
  static const double smallSpacing = 8.0;

  // ========================================
  // SHADOW DEFINITIONS
  // ========================================
  
  /// Standard shadow for cards
  static List<BoxShadow> get standardShadow => [
    const BoxShadow(
      color: shadowLight,
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];
  
  /// Enhanced shadow for elevated elements
  static List<BoxShadow> get enhancedShadow => [
    const BoxShadow(
      color: shadowMedium,
      blurRadius: 12,
      offset: Offset(0, 6),
    ),
  ];
  
  /// Soft shadow for subtle elevation
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: shadowLight.withOpacity(0.5),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];
}
