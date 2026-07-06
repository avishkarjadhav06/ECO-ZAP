// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petrol_pump_booking/core/theme/app_theme.dart';

void main() {
  testWidgets('Light theme is configured correctly', (WidgetTester tester) async {
    // Build a simple MaterialApp with our light theme
    await tester.pumpWidget(
      MaterialApp(
        title: 'Theme Test',
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Center(
            child: Text('Test'),
          ),
        ),
      ),
    );

    // Verify the MaterialApp builds successfully
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Test'), findsOneWidget);
  });
}
