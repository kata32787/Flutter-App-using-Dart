import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:measures_converter/main.dart';

void main() {
  testWidgets('shows default meter to feet conversion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MeasuresConverterApp());

    expect(find.text('Measures Converter'), findsOneWidget);
    expect(find.text('Value'), findsOneWidget);
    expect(find.text('From'), findsOneWidget);
    expect(find.text('To'), findsOneWidget);
    expect(find.text('100.0 meters are 328.084 feet'), findsOneWidget);
  });

  testWidgets('converts typed values when convert is tapped', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MeasuresConverterApp());

    await tester.enterText(find.byType(TextField), '2');
    await tester.tap(find.text('Convert'));
    await tester.pumpAndSettle();

    expect(find.text('2.0 meters are 6.562 feet'), findsOneWidget);
  });
}
