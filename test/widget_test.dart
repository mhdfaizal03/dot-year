// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:delight/main.dart';
import 'package:delight/core/providers/theme_provider.dart';
import 'package:delight/core/providers/data_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('App builds successfully smoke test', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => DataProvider()),
        ],
        child: const MyApp(onboardingComplete: false),
      ),
    );

    // Verify if it builds without crashing (at least finds some text from onboarding or home)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
