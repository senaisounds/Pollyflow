// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polyflow/main.dart';

void main() {
  testWidgets('App starts smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We pass false for Firebase configured as it's a simple widget test
    await tester.pumpWidget(const PolyflowApp(isFirebaseConfigured: false));

    // Verify that we see some initial UI (like the brand logo or a loading indicator)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
