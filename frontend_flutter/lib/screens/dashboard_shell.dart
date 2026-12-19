import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../theme/app_theme.dart';
import 'ai_chat_screen.dart';
import 'citizen_directory_screen.dart';
import 'clerk_dashboard_screen.dart';
import 'data_entry_screen.dart';
import 'family_tree_screen.dart';
import 'handoff_log_screen.dart';
import 'precheck_center_screen.dart';
import 'scan_station_screen.dart';

class _PanelDef {
  const _PanelDef({
    required this.index,
    required this.labelMm,
    required this.subtitleEn,
    required this.icon,
    required this.activeIcon,
  });

  final int index;
  final String labelMm;
  final String subtitleEn;
  final IconData icon;
  final IconData activeIcon;
}

class _SectionDef {
  const _SectionDef({required this.title, required this.items});
  final String title;
  final List<_PanelDef> items;
}

/// Complete 8-panel Myanmar Immigration Department (လဝက) Clerk Portal shell.
/// - Desktop (`>= 900px`): 268px grouped left sidebar
/// - Mobile (`< 900px`): 4-tab BottomNavigationBar + full 8-panel Drawer
class DashboardShell extends StatefulWidget {
  const DashboardShell({
    super.key,
    required this.controller,
  });

  final ClerkAppController controller;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  static const double _desktopBreakpoint = 900;

  static const List<_SectionDef> _sections = [
    _SectionDef(
      title: 'အပိုင်း ၁ — နေ့စဉ်လုပ်ငန်းခွင် (Daily)',
      items: [
        _PanelDef(
          index: 0,
          labelMm: 'မူလစာမျက်နှာ',
          subtitleEn: 'Overview Dashboard',
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard,
        ),
        _PanelDef(
          index: 1,
          labelMm: 'AI လက်ထောက်',
          subtitleEn: 'AI Assistant Chat',
          icon: Icons.chat_bubble_outline,
          activeIcon: Icons.chat_bubble,
        ),
        _PanelDef(
          index: 2,
          labelMm: 'စာရွက်စာတမ်း စကင်ဖတ်ရန်',
          subtitleEn: 'OCR & Scan Station',
          icon: Icons.document_scanner_outlined,
          activeIcon: Icons.document_scanner,
        ),
        _PanelDef(
          index: 3,
          labelMm: 'မှတ်တမ်းအသစ်သွင်းရန်',
          subtitleEn: 'Intake & Forms',
          icon: Icons.note_add_outlined,
          activeIcon: Icons.note_add,
        ),
      ],
    ),
    _SectionDef(
      title: 'အပိုင်း ၂ — စိစစ်ရေးနှင့် ရှာဖွေရေး (Verify)',
      items: [
        _PanelDef(
          index: 4,
          labelMm: 'ပြည်သူ့မှတ်တမ်း ရှာဖွေရန်',
          subtitleEn: 'Citizen Directory',
          icon: Icons.people_outline,
          activeIcon: Icons.people,
        ),
        _PanelDef(
          index: 5,
          labelMm: 'အိမ်ထောင်စု ဆက်နွှယ်မှု',
          subtitleEn: 'Hierarchy Explorer',
          icon: Icons.account_tree_outlined,
          activeIcon: Icons.account_tree,
        ),
        _PanelDef(
          index: 6,
          labelMm: 'ကွဲလွဲချက် စစ်ဆေးရန်',
          subtitleEn: 'Pre-Check & Anomalies',
          icon: Icons.warning_amber_outlined,
          activeIcon: Icons.warning_amber,
        ),
      ],
    ),
    _SectionDef(
      title: 'အပိုင်း ၃ — တင်ပြမှုနှင့် မှတ်တမ်း (Handoff)',
      items: [
        _PanelDef(
          index: 7,
          labelMm: 'မူကြမ်းနှင့် အရာရှိထံ တင်ပြမှု',
          subtitleEn: 'Drafts & Handoff',
          icon: Icons.outbox_outlined,
          activeIcon: Icons.outbox,
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    widget.controller.initialize();
  }

  // Map 8-panel index to 4-tab mobile BottomNavigationBar
  int _bottomNavIndexFor(int panelIndex) {
    return switch (panelIndex) {
      0 => 0,
      1 => 1,
      2 || 3 => 2,
      _ => 3,
    };
  }

  void _onBottomNavTap(int navIndex) {
    final targetPanel = switch (navIndex) {
      0 => 0,
      1 => 1,
      2 => 2,
      _ => 6,
    };
    widget.controller.navigateToPanel(targetPanel);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= _desktopBreakpoint;

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 62,
            titleSpacing: isDesktop ? 16 : 8,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(2),
              child: Container(height: 2, color: p.goldAccent),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: p.goldAccent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.account_balance,
                    size: 18,
                    color: p.sidebarBg,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    isDesktop
                        ? 'MyanPass — စာရေးလုပ်ငန်းခွင် (Clerk Portal)'
                        : 'MyanPass (လဝက စာရေး)',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (isDesktop) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: p.sidebarActiveBg,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: p.goldAccent),
                    ),
                    child: Text(
                      'DEMO FIXTURES',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: p.goldAccent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              // Backend Status Indicator
              ValueListenableBuilder<bool>(
                valueListenable: widget.controller.isBackendLive,
                builder: (context, isLive, _) {
                  final dotColor = isLive ? p.verifiedFg : p.pendingFg;
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: p.sidebarActiveBg,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: p.sidebarBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        if (isDesktop) ...[
                          const SizedBox(width: 6),
                          Text(
                            isLive ? 'Live API' : 'Offline Demo',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.sidebarText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),

              // Dark / Light Theme Toggle
              ValueListenableBuilder<ThemeMode>(
                valueListenable: widget.controller.themeMode,
                builder: (context, mode, _) {
                  final isDark = mode == ThemeMode.dark;
                  return IconButton(
                    tooltip: isDark
                        ? 'နေ့ခင်းမြင်ကွင်း (Light Mode)'
                        : 'ညဘက်မြင်ကွင်း (Dark Mode)',
                    onPressed: widget.controller.toggleThemeMode,
                    icon: Icon(
                      isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    ),
                  );
                },
              ),

              // Clerk Counter Badge (Desktop)
              if (isDesktop)
                Container(
                  margin: const EdgeInsets.only(right: 14, left: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: p.sidebarActiveBg,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: p.sidebarBorder),
                  ),
                  child: Text(
                    'စာရေး-၀၁ | ကောင်တာ ၃',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: p.sidebarText,
                    ),
                  ),
                ),
            ],
          ),
          drawer: isDesktop
              ? null
              : Drawer(
                  child: SafeArea(
                    child: _SidebarContent(
                      controller: widget.controller,
                      sections: _sections,
                      closeDrawerOnTap: true,
                    ),
                  ),
                ),
          body: Row(
            children: [
              if (isDesktop)
                SizedBox(
                  width: 268,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: p.sidebarBg,
                      border: Border(right: BorderSide(color: p.sidebarBorder)),
                    ),
                    child: _SidebarContent(
                      controller: widget.controller,
                      sections: _sections,
                      closeDrawerOnTap: false,
                    ),
                  ),
                ),
              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: widget.controller.isLoading,
                  builder: (context, loading, _) {
                    if (loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return ValueListenableBuilder<int>(
                      valueListenable: widget.controller.selectedPanelIndex,
                      builder: (context, panelIndex, _) {
                        return _buildPanel(panelIndex);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : ValueListenableBuilder<int>(
                  valueListenable: widget.controller.selectedPanelIndex,
                  builder: (context, panelIndex, _) {
                    return BottomNavigationBar(
                      currentIndex: _bottomNavIndexFor(panelIndex),
                      onTap: _onBottomNavTap,
                      items: const [
                        BottomNavigationBarItem(
                          icon: Icon(Icons.dashboard_outlined),
                          activeIcon: Icon(Icons.dashboard),
                          label: 'မူလ',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.chat_bubble_outline),
                          activeIcon: Icon(Icons.chat_bubble),
                          label: 'AI',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.document_scanner_outlined),
                          activeIcon: Icon(Icons.document_scanner),
                          label: 'စကင်/သွင်း',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.fact_check_outlined),
                          activeIcon: Icon(Icons.fact_check),
                          label: 'စိစစ်ရန်',
                        ),
                      ],
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _buildPanel(int index) {
    return switch (index) {
      0 => ClerkDashboardScreen(controller: widget.controller),
      1 => AiChatScreen(controller: widget.controller),
      2 => ScanStationScreen(controller: widget.controller),
      3 => DataEntryScreen(controller: widget.controller),
      4 => CitizenDirectoryScreen(controller: widget.controller),
      5 => FamilyTreeScreen(controller: widget.controller),
      6 => PreCheckCenterScreen(controller: widget.controller),
      _ => HandoffLogScreen(controller: widget.controller),
    };
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.controller,
    required this.sections,
    required this.closeDrawerOnTap,
  });

  final ClerkAppController controller;
  final List<_SectionDef> sections;
  final bool closeDrawerOnTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.selectedPanelIndex,
        controller.cases,
        controller.drafts,
      ]),
      builder: (context, _) {
        final selectedIndex = controller.selectedPanelIndex.value;
        final flaggedCount = controller.cases.value
            .where((c) => c.status == CaseStatus.flagged)
            .length;
        final draftCount = controller.drafts.value.length;

        return Material(
          color: p.sidebarBg,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  children: [
                    for (final section in sections) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
                        child: Text(
                          section.title,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: p.sidebarTextMuted,
                          ),
                        ),
                      ),
                      for (final item in section.items)
                        _SidebarItem(
                          item: item,
                          isSelected: item.index == selectedIndex,
                          badgeCount: item.index == 6
                              ? flaggedCount
                              : (item.index == 7 ? draftCount : 0),
                          badgeIsAlert: item.index == 6,
                          onTap: () {
                            controller.navigateToPanel(item.index);
                            if (closeDrawerOnTap) Navigator.pop(context);
                          },
                        ),
                    ],
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: p.sidebarBorder)),
                ),
                child: Text(
                  'စမ်းသပ်နမူနာဒေတာများသာ\n(DEMO FIXTURES ONLY)',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    color: p.sidebarTextMuted,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.item,
    required this.isSelected,
    required this.badgeCount,
    required this.badgeIsAlert,
    required this.onTap,
  });

  final _PanelDef item;
  final bool isSelected;
  final int badgeCount;
  final bool badgeIsAlert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: isSelected ? p.sidebarActiveBg : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: isSelected
              ? BorderSide(color: p.goldAccent, width: 1.2)
              : BorderSide.none,
        ),
        child: ListTile(
          dense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          leading: Icon(
            isSelected ? item.activeIcon : item.icon,
            size: 20,
            color: isSelected ? p.goldAccent : p.sidebarTextMuted,
          ),
          title: Text(
            item.labelMm,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? p.sidebarText : p.sidebarTextMuted,
            ),
          ),
          subtitle: Text(
            item.subtitleEn,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: p.sidebarTextMuted),
          ),
          trailing: badgeCount > 0
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeIsAlert ? p.flaggedFg : p.pendingFg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeCount.toString(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ),
                )
              : null,
          onTap: onTap,
        ),
      ),
    );
  }
}
