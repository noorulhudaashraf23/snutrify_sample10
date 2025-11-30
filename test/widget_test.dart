import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:snutrify/main.dart';

void main() {
  testWidgets('Onboarding shows Snutrify title', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SnutrifyApp());

    // Verify that "Snutrify" text is found.
    expect(find.text('Snutrify'), findsOneWidget);

    // Verify that Next button exists.
    expect(find.text('Next'), findsOneWidget);
  });
}
