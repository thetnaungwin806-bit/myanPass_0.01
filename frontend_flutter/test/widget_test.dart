import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend_flutter/main.dart';

void main() {
  testWidgets(
      'Desktop (1280x800) switches across all 8 Clerk panels and toggles Dark/Light mode',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyanPassApp());
    await tester.pumpAndSettle();

    // Verify Clerk header & NO Role Toggle
    expect(
      find.text('MyanPass — စာရေးလုပ်ငန်းခွင် (Clerk Portal)'),
      findsOneWidget,
    );
    expect(find.text('DEMO FIXTURES'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);

    // Toggle Dark Mode and back to Light Mode
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();

    // Cycle through all 8 panels
    const panelLabels = [
      'AI လက်ထောက်',
      'စာရွက်စာတမ်း စကင်ဖတ်ရန်',
      'မှတ်တမ်းအသစ်သွင်းရန်',
      'ပြည်သူ့မှတ်တမ်း ရှာဖွေရန်',
      'အိမ်ထောင်စု ဆက်နွှယ်မှု',
      'ကွဲလွဲချက် စစ်ဆေးရန်',
      'မူကြမ်းနှင့် အရာရှိထံ တင်ပြမှု',
      'မူလစာမျက်နှာ',
    ];
    for (final label in panelLabels) {
      final target = find.text(label, skipOffstage: false).first;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
  });

  testWidgets(
      'Mobile (390x844) renders 4-tab BottomNavigationBar and 8-panel Drawer without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyanPassApp());
    await tester.pumpAndSettle();

    expect(find.byType(BottomNavigationBar), findsOneWidget);

    // Open Drawer and confirm grouped sections exist
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('အပိုင်း ၁ — နေ့စဉ်လုပ်ငန်းခွင် (Daily)'), findsOneWidget);
    expect(find.text('အပိုင်း ၂ — စိစစ်ရေးနှင့် ရှာဖွေရေး (Verify)'),
        findsOneWidget);
    expect(find.text('အပိုင်း ၃ — တင်ပြမှုနှင့် မှတ်တမ်း (Handoff)'),
        findsOneWidget);

    // Jump to Pre-Check via Drawer
    await tester.tap(find.text('ကွဲလွဲချက် စစ်ဆေးရန်').last);
    await tester.pumpAndSettle();
    expect(find.byType(TabBar), findsOneWidget);
  });
}
