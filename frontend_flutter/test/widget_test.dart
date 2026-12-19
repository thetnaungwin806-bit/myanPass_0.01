import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend_flutter/main.dart';

void main() {
  testWidgets(
      'Desktop (1280x800) renders 5 minimal panels, AI Chat home, and toggles theme',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyanPassApp());
    await tester.pumpAndSettle();

    expect(find.text('MyanPass'), findsOneWidget);
    expect(find.text('ဘာကူညီပေးရမလဲ?'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

    for (final label in [
      'Records',
      'Scan & Add',
      'Linkage Graph',
      'Cross-Check',
      'AI Chat',
    ]) {
      await tester.tap(find.text(label).first);
      await tester.pumpAndSettle();
    }
  });

  testWidgets(
      'Mobile (390x844) renders 5-tab BottomNavigationBar without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyanPassApp());
    await tester.pumpAndSettle();

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('ဘာကူညီပေးရမလဲ?'), findsOneWidget);

    for (final label in [
      'Records',
      'Scan & Add',
      'Linkage Graph',
      'Cross-Check',
      'AI Chat',
    ]) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }
  });
}
