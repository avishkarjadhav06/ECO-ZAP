// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/services.dart';
// import 'firebase_options.dart';
// import 'package:petrol_pump_booking/core/theme/app_theme.dart';
// import 'package:petrol_pump_booking/features/auth/presentation/widgets/auth_gate.dart';

// /// Entry point of the application.
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

// // Enable edge-to-edge system UI
//   SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

// // Global status bar styling
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent, // removes black bar
//       statusBarIconBrightness: Brightness.dark,
//       statusBarBrightness: Brightness.light,
//     ),
//   );

//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );

//   runApp(const MyApp());
// }

// /// Root widget of the petrol pump booking application.
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.dark,
//       ),
//       child: MaterialApp(
//         title: 'Petrol Pump Booking',
//         debugShowCheckedModeBanner: false,
//         theme: AppTheme.lightTheme,
//         home: const AuthGate(),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
import 'package:petrol_pump_booking/core/theme/app_theme.dart';
import 'package:petrol_pump_booking/features/auth/presentation/widgets/auth_gate.dart';

/// Entry point of the application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

// Enable edge-to-edge system UI
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

// Global status bar styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, // removes black bar
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

/// Root widget of the petrol pump booking application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: MaterialApp(
        title: 'Petrol Pump Booking',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}
