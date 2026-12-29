
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app2_unit_converter/main.dart';

void main() {
  testWidgets('Unit converter screen displays correctly', (tester) async {
    await tester.pumpWidget(const SmartCalculatorApp());

    expect(find.text('Unit Converter'), findsWidgets);
    expect(find.text('CGPA Calculator'), findsOneWidget);
    expect(find.text('Convert'), findsOneWidget);
  });

  testWidgets('Converts metres to kilometres', (tester) async {
    await tester.pumpWidget(const SmartCalculatorApp());

    await tester.enterText(find.byType(TextField).first, '2000');

    await tester.ensureVisible(find.text('Convert'));
    await tester.tap(find.text('Convert'));
    await tester.pumpAndSettle();

    expect(find.textContaining('2.00'), findsOneWidget);
  });

  testWidgets('Calculates CGPA', (tester) async {
    await tester.pumpWidget(const SmartCalculatorApp());

    await tester.tap(find.text('CGPA Calculator'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);

    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'CSC307');

    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), '3');

    await tester.ensureVisible(find.text('Calculate CGPA'));
    await tester.tap(find.text('Calculate CGPA'));
    await tester.pumpAndSettle();

    expect(find.textContaining('5.00'), findsOneWidget);
  });

  testWidgets('Displays an error for an empty course code', (tester) async {
    await tester.pumpWidget(const SmartCalculatorApp());

    await tester.tap(find.text('CGPA Calculator'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Calculate CGPA'));
    await tester.tap(find.text('Calculate CGPA'));
    await tester.pumpAndSettle();

    expect(
      find.text('Enter the course code for Course 1.'),
      findsOneWidget,
    );
  });
}
