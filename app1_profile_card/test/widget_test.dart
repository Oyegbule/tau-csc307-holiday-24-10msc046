
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/main.dart';

void main() {
  // Test 1: Check that the profile sections appear.
  testWidgets('Student profile displays its information',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StudentProfileApp());

    expect(find.text('Student Digital ID'), findsOneWidget);
    expect(find.text('Academic Information'), findsOneWidget);
    expect(find.text('Matric Number'), findsOneWidget);
    expect(find.text('Department'), findsOneWidget);
    expect(find.text('Bio'), findsOneWidget);
    expect(find.text('Contact Information'), findsOneWidget);
  });

  // Test 2: Check that Light and Dark modes work.
  testWidgets('Theme button switches between light and dark mode',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StudentProfileApp());

    expect(find.byIcon(Icons.dark_mode), findsOneWidget);

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode), findsOneWidget);

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
  });

  // Test 3: Check that the page can scroll.
  testWidgets('Profile page scrolls to contact information',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StudentProfileApp());

    final contactHeading = find.text('Contact Information');

    await tester.ensureVisible(contactHeading);
    await tester.pumpAndSettle();

    expect(contactHeading, findsOneWidget);
  });
}
