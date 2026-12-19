import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../theme/app_theme.dart';
import 'ai_chat_screen.dart';
import 'cross_check_screen.dart';
import 'linkage_graph_screen.dart';
import 'records_screen.dart';
import 'scan_add_screen.dart';

class _NavDef {
  const _NavDef({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key, required this.controller});

  final ClerkAppController controller;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  static const _items = [
    _NavDef(
      label: 'AI Chat',
      icon: Icons.chat_bubble_outline,
      activeIcon: Icons.chat_bubble,
    ),
    _NavDef(
      label: 'Records',
      icon: Icons.folder_outlined,
      activeIcon: Icons.folder,
    ),
    _NavDef(
      label: 'Scan & Add',
      icon: Icons.add_box_outlined,
      activeIcon: Icons.add_box,
    ),
    _NavDef(
      label: 'Linkage Graph',
      icon: Icons.account_tree_outlined,
      activeIcon: Icons.account_tree,
    ),
    _NavDef(
      label: 'Cross-Check',
      icon: Icons.fact_check_outlined,
      activeIcon: Icons.fact_check,
    ),
  ];

  @override
  void initState() {
    super.initState();
    widget.controller.initialize();
  }

  Widget _buildBody(int index) {
    return switch (index) {
      0 => AiChatScreen(controller: widget.controller),
      1 => RecordsScreen(controller: widget.controller),
      2 => ScanAddScreen(controller: widget.controller),
      3 => LinkageGraphScreen(controller: widget.controller),
      _ => CrossCheckScreen(controller: widget.controller),
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 768;

        return Scaffold(
          body: Row(
            children: [
              // Desktop Left Sidebar (220px)
              if (isDesktop)
                ValueListenableBuilder<int>(
                  valueListenable: widget.controller.selectedPanelIndex,
                  builder: (context, selIdx, _) {
                    return Container(
                      width: 220,
                      decoration: BoxDecoration(
                        color: p.sidebarBg,
                        border: Border(right: BorderSide(color: p.border)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                            child: Text(
                              'MyanPass',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              itemCount: _items.length,
                              itemBuilder: (context, i) {
                                final item = _items[i];
                                final active = i == selIdx;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Material(
                                    color: active
                                        ? p.accentSoft
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: () =>
                                          widget.controller.goToPanel(i),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              active
                                                  ? item.activeIcon
                                                  : item.icon,
                                              size: 18,
                                              color: active
                                                  ? p.accent
                                                  : p.textSecondary,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                item.label,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: active
                                                      ? FontWeight.w600
                                                      : FontWeight.w500,
                                                  color: active
                                                      ? p.textPrimary
                                                      : p.textSecondary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

              // Main Column (Slim 52px Top Bar + Active Screen)
              Expanded(
                child: Column(
                  children: [
                    SafeArea(
                      bottom: false,
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: p.canvasBg,
                          border: Border(bottom: BorderSide(color: p.border)),
                        ),
                        child: Row(
                          children: [
                            ValueListenableBuilder<int>(
                              valueListenable:
                                  widget.controller.selectedPanelIndex,
                              builder: (context, idx, _) {
                                return Text(
                                  _items[idx].label,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                    color: p.textPrimary,
                                  ),
                                );
                              },
                            ),
                            const Spacer(),
                            ValueListenableBuilder<bool>(
                              valueListenable: widget.controller.isBackendLive,
                              builder: (context, live, _) {
                                return Tooltip(
                                  message: live ? 'API Online' : 'Demo Mode',
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: live ? p.successFg : p.warningFg,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            ValueListenableBuilder<ThemeMode>(
                              valueListenable: widget.controller.themeMode,
                              builder: (context, mode, _) {
                                final isDark = mode == ThemeMode.dark;
                                return IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: isDark ? 'Light Mode' : 'Dark Mode',
                                  onPressed: widget.controller.toggleThemeMode,
                                  icon: Icon(
                                    isDark
                                        ? Icons.light_mode_outlined
                                        : Icons.dark_mode_outlined,
                                    size: 19,
                                    color: p.textSecondary,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ValueListenableBuilder<bool>(
                        valueListenable: widget.controller.isLoading,
                        builder: (context, loading, _) {
                          if (loading) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          return ValueListenableBuilder<int>(
                            valueListenable:
                                widget.controller.selectedPanelIndex,
                            builder: (context, idx, _) => _buildBody(idx),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : ValueListenableBuilder<int>(
                  valueListenable: widget.controller.selectedPanelIndex,
                  builder: (context, idx, _) {
                    return Container(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: p.border)),
                      ),
                      child: BottomNavigationBar(
                        currentIndex: idx,
                        onTap: widget.controller.goToPanel,
                        items: _items
                            .map(
                              (item) => BottomNavigationBarItem(
                                icon: Icon(item.icon, size: 20),
                                activeIcon: Icon(item.activeIcon, size: 20),
                                label: item.label,
                              ),
                            )
                            .toList(),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
