import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend_flutter/main.dart';

void main() {
  testWidgets('Desktop viewport (>= 768px) renders sidebar and AI Chat home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyanPassApp());
    await tester.pumpAndSettle();

    expect(find.text('MyanPass'), findsOneWidget);
    expect(find.text('DEMO FIXTURES ONLY'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.text('AI Chat'), findsOneWidget);
    expect(find.text('Add Record'), findsOneWidget);
    expect(find.text('Review Queue'), findsOneWidget);
  });

  testWidgets('Mobile viewport (< 768px) renders BottomNavigationBar without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyanPassApp());
    await tester.pumpAndSettle();

    expect(find.text('MyanPass'), findsOneWidget);
    expect(find.text('DEMO ONLY'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsOneWidget);

    // Navigate to Add Record tab on mobile
    await tester.tap(find.text('Add Record'));
    await tester.pumpAndSettle();
    expect(find.text('Save & Verify with AI'), findsOneWidget);

    // Navigate to Review Queue tab and open a case in Mobile TabBar view
    await tester.tap(find.text('Review Queue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MP-DEMO-2027-001'));
    await tester.pumpAndSettle();

    expect(find.byType(TabBar), findsOneWidget);
    expect(find.text('Document'), findsOneWidget);
    expect(find.text('Extracted & Flags'), findsOneWidget);
    expect(find.text('Family Tree'), findsOneWidget);
  });
}
