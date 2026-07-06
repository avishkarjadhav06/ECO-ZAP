// import 'package:flutter/material.dart';

// /// Centralized theme configuration for the app.
// class AppTheme {
//   // Brand Colors
//   static const Color primaryGreen = Color(0xFF2E7D32);
//   static const Color lightGreen = Color(0xFFE6F2E8);
//   static const Color darkGreen = Color(0xFF1B5E20);

//   // Light Theme Colors
//   static const Color lightBackground = Color(0xFFF2F4EF);
//   static const Color lightSurface = Colors.white;
//   static const Color lightText = Colors.black;
//   static const Color lightTextSecondary = Colors.black54;

//   /// Light theme configuration
//   static ThemeData get lightTheme {
//     return ThemeData(
//       useMaterial3: true,
//       brightness: Brightness.light,

//       // Color Scheme
//       colorScheme: ColorScheme.fromSeed(
//         seedColor: primaryGreen,
//         brightness: Brightness.light,
//         primary: primaryGreen,
//         secondary: primaryGreen,
//         surface: lightSurface,
//         background: lightBackground,
//       ),

//       // Scaffold
//       scaffoldBackgroundColor: lightBackground,

//       // AppBar
//       appBarTheme: const AppBarTheme(
//         backgroundColor: lightSurface,
//         foregroundColor: lightText,
//         elevation: 0,
//         iconTheme: IconThemeData(color: lightText),
//         titleTextStyle: TextStyle(
//           color: lightText,
//           fontSize: 22,
//           fontWeight: FontWeight.w600,
//         ),
//         centerTitle: true,
//       ),

//       // Card
//       cardTheme: CardThemeData(
//         color: lightSurface,
//         elevation: 4,
//         shadowColor: Colors.black12,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(18),
//         ),
//       ),

//       // Bottom Navigation
//       bottomNavigationBarTheme: const BottomNavigationBarThemeData(
//         backgroundColor: lightSurface,
//         selectedItemColor: primaryGreen,
//         unselectedItemColor: Colors.grey,
//         type: BottomNavigationBarType.fixed,
//         showUnselectedLabels: true,
//       ),

//       // Text Theme
//       textTheme: const TextTheme(
//         bodyLarge: TextStyle(color: lightText),
//         bodyMedium: TextStyle(color: lightText),
//         bodySmall: TextStyle(color: lightTextSecondary),
//         titleLarge: TextStyle(color: lightText, fontWeight: FontWeight.w600),
//         titleMedium: TextStyle(color: lightText, fontWeight: FontWeight.w600),
//         titleSmall: TextStyle(color: lightText, fontWeight: FontWeight.w600),
//       ),

//       // Icon Theme
//       iconTheme: const IconThemeData(color: lightText),

//       // Divider
//       dividerTheme: const DividerThemeData(
//         color: Colors.black12,
//         thickness: 1,
//       ),

//       // Switch
//       switchTheme: SwitchThemeData(
//         thumbColor: MaterialStateProperty.resolveWith((states) {
//           if (states.contains(MaterialState.selected)) {
//             return lightSurface;
//           }
//           return null;
//         }),
//         trackColor: MaterialStateProperty.resolveWith((states) {
//           if (states.contains(MaterialState.selected)) {
//             return primaryGreen;
//           }
//           return null;
//         }),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Centralized theme configuration for the app.
class AppTheme {
  // Brand Colors
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFE6F2E8);
  static const Color darkGreen = Color(0xFF1B5E20);

  // Light Theme Colors
  static const Color lightBackground = Color(0xFFF2F4EF);
  static const Color lightSurface = Colors.white;
  static const Color lightText = Colors.black;
  static const Color lightTextSecondary = Colors.black54;

  /// Light theme configuration
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      // Color Scheme
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen,
        brightness: Brightness.light,
        primary: primaryGreen,
        secondary: primaryGreen,
        surface: lightSurface,
        background: lightBackground,
      ),

      // Scaffold
      scaffoldBackgroundColor: lightBackground,

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: lightSurface,
        foregroundColor: lightText,
        elevation: 0,

        /// Fix for black status bar
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),

        iconTheme: IconThemeData(color: lightText),
        titleTextStyle: TextStyle(
          color: lightText,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
        centerTitle: true,
      ),

      // Card
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 4,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),

      // Bottom Navigation
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: lightSurface,
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
      ),

      // Text Theme
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: lightText),
        bodyMedium: TextStyle(color: lightText),
        bodySmall: TextStyle(color: lightTextSecondary),
        titleLarge: TextStyle(color: lightText, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(color: lightText, fontWeight: FontWeight.w600),
        titleSmall: TextStyle(color: lightText, fontWeight: FontWeight.w600),
      ),

      // Icon Theme
      iconTheme: const IconThemeData(color: lightText),

      // Divider
      dividerTheme: const DividerThemeData(
        color: Colors.black12,
        thickness: 1,
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return lightSurface;
          }
          return null;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryGreen;
          }
          return null;
        }),
      ),
    );
  }
}
