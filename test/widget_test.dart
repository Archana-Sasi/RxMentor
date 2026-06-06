import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:therap_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app builds and shows the arrival screen (or whatever is first)
    // We just check for one known widget type or text to ensure it didn't crash on startup.
    // For now, just checking we don't have a red screen of death.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
