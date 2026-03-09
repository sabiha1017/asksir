// AskSir App Widget Test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:douts/main.dart';

void main() {
  testWidgets('AskSir app launches with splash screen', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame
    await tester.pumpWidget(const AskSirApp());

    // Verify splash screen elements
    expect(find.text('AskSir'), findsOneWidget);
    expect(find.text('Doubt? Ask Sir! 🎓'), findsOneWidget);
    expect(find.text('Loading...'), findsOneWidget);

    // Verify logo image exists
    expect(find.byType(Image), findsOneWidget);

    // Verify loading indicator
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
