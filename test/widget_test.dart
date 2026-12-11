// Basic smoke test for the Study Planner app.
//
// The app opens on the Home tab and shows a bottom navigation bar with
// 4 tabs (Home, Courses, Tasks, Exams). This test just checks that the
// app builds without crashing and that the navigation bar is present.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_project/main.dart';

void main() {
  testWidgets('App launches and shows all 4 tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Courses'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Exams'), findsOneWidget);

    // The Home tab's welcome message should be showing by default.
    expect(find.text('Welcome to Study Planner!'), findsOneWidget);
  });
}
