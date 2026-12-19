import 'package:flutter/material.dart';

import '../models/citizen_case.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'ai_chat_screen.dart';
import 'case_queue_screen.dart';
import 'data_entry_screen.dart';
import 'verification_screen.dart';

/// Active operator role controlling whether verification decisions can be
/// committed in the UI.
enum OperatorRole {
  clerk(label: 'Clerk'),
  approvingOfficer(label: 'Approving Officer');

  const OperatorRole({required this.label});
  final String label;
}

/// AI Chat-first responsive shell for MyanPass:
/// - Mobile (`< 768px`): BottomNavigationBar + compact AppBar role toggle
/// - Desktop/Tablet (`>= 768px`): Deep navy sidebar + header role toggle
class DashboardShell extends StatefulWidget {
  const DashboardShell({
    super.key,
    this.apiService,
  });

  final MyanPassApiService? apiService;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  late final MyanPassApiService _apiService;

  int _selectedTabIndex = 0; // AI Chat is the default home screen
  OperatorRole _role = OperatorRole.approvingOfficer;
  List<CitizenCase> _cases = [];
  CitizenCase? _inspectingCase;
  bool _isLoading = true;
  bool _isUpdating = false;

  static const double _desktopBreakpoint = 768;

  static const List<_NavItem> _navItems = [
    _NavItem(
      label: 'AI Chat',
      icon: Icons.chat_bubble_outline,
      selectedIcon: Icons.chat_bubble,
    ),
    _NavItem(
      label: 'Add Record',
      icon: Icons.add_circle_outline,
      selectedIcon: Icons.add_circle,
    ),
    _NavItem(
      label: 'Review Queue',
      icon: Icons.fact_check_outlined,
      selectedIcon: Icons.fact_check,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? HttpApiService();
    _loadCases();
  }

  Future<void> _loadCases() async {
    setState(() => _isLoading = true);
    final loaded = await _apiService.fetchCases();
    if (!mounted) return;
    setState(() {
      _cases = loaded;
      _isLoading = false;
    });
  }

  void _openCaseInVerification(CitizenCase citizenCase) {
    setState(() {
      _inspectingCase = citizenCase;
      _selectedTabIndex = 2;
    });
  }

  Future<CitizenCase> _addCase(CitizenCase newCase) async {
    final saved = await _apiService.addCase(newCase);
    if (!mounted) return saved;
    setState(() {
      _cases = [saved, ..._cases];
    });
    return saved;
  }

  Future<void> _updateCaseStatus(
    String caseId,
    CaseStatus status, {
    String? note,
  }) async {
    setState(() => _isUpdating = true);
    try {
      final updated = await _apiService.updateCaseStatus(
        caseId,
        status,
        note: note,
      );
      if (!mounted) return;
      setState(() {
        _cases = _cases
            .map((c) => c.caseId == updated.caseId ? updated : c)
            .toList();
        if (_inspectingCase?.caseId == updated.caseId) {
          _inspectingCase = updated;
        }
        _isUpdating = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isUpdating = false);
    }
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedTabIndex = index;
      if (index != 2) {
        _inspectingCase = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= _desktopBreakpoint;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: isDesktop ? 20 : 12,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.accentTeal,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('MyanPass'),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade400.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: Text(
                      isDesktop ? 'DEMO FIXTURES ONLY' : 'DEMO ONLY',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: Colors.amber.shade200,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: EdgeInsets.only(right: isDesktop ? 14 : 8),
                child: isDesktop
                    ? _DesktopRoleToggle(
                        role: _role,
                        onChanged: (next) => setState(() => _role = next),
                      )
                    : _MobileRoleButton(
                        role: _role,
                        onToggle: () {
                          setState(() {
                            _role = _role == OperatorRole.approvingOfficer
                                ? OperatorRole.clerk
                                : OperatorRole.approvingOfficer;
                          });
                        },
                      ),
              ),
            ],
          ),
          body: Row(
            children: [
              if (isDesktop)
                _NavySidebar(
                  selectedIndex: _selectedTabIndex,
                  items: _navItems,
                  onSelect: _onTabSelected,
                ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _buildActiveScreen(),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : BottomNavigationBar(
                  currentIndex: _selectedTabIndex,
                  onTap: _onTabSelected,
                  selectedItemColor: AppTheme.accentTeal,
                  unselectedItemColor: AppTheme.textSecondary,
                  backgroundColor: AppTheme.surfaceWhite,
                  type: BottomNavigationBarType.fixed,
                  items: _navItems
                      .map(
                        (item) => BottomNavigationBarItem(
                          icon: Icon(item.icon),
                          activeIcon: Icon(item.selectedIcon),
                          label: item.label,
                        ),
                      )
                      .toList(),
                ),
        );
      },
    );
  }

  Widget _buildActiveScreen() {
    switch (_selectedTabIndex) {
      case 0:
        return AiChatScreen(
          cases: _cases,
          apiService: _apiService,
          isApprovingOfficer: _role == OperatorRole.approvingOfficer,
          onUpdateStatus: _updateCaseStatus,
          onAddCase: _addCase,
          onOpenCaseDetails: _openCaseInVerification,
        );
      case 1:
        return DataEntryScreen(
          existingCases: _cases,
          onSaveCase: _addCase,
          onViewInChat: () => _onTabSelected(0),
        );
      case 2:
      default:
        if (_inspectingCase != null) {
          return VerificationScreen(
            selectedCase: _inspectingCase!,
            allCases: _cases,
            isApprovingOfficer: _role == OperatorRole.approvingOfficer,
            isUpdating: _isUpdating,
            onSelectCase: (c) => setState(() => _inspectingCase = c),
            onUpdateStatus: _updateCaseStatus,
            onBackToQueue: () => setState(() => _inspectingCase = null),
          );
        }
        return CaseQueueScreen(
          cases: _cases,
          selectedCaseId: _inspectingCase?.caseId,
          onSelectCase: _openCaseInVerification,
        );
    }
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _NavySidebar extends StatelessWidget {
  const _NavySidebar({
    required this.selectedIndex,
    required this.items,
    required this.onSelect,
  });

  final int selectedIndex;
  final List<_NavItem> items;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.primaryNavy,
      child: SizedBox(
        width: 224,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 20, 18, 8),
            child: Text(
              'OFFICER WORKSPACE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: Colors.white54,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = index == selectedIndex;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: isSelected
                        ? AppTheme.accentTeal.withValues(alpha: 0.22)
                        : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: isSelected
                          ? BorderSide(
                              color: AppTheme.accentTeal.withValues(alpha: 0.7),
                            )
                          : BorderSide.none,
                    ),
                    child: ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      leading: Icon(
                        isSelected ? item.selectedIcon : item.icon,
                        color: isSelected ? Colors.white : Colors.white70,
                        size: 20,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 13.5,
                        ),
                      ),
                      onTap: () => onSelect(index),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'AI Innovation Challenge\n& Tech Showcase 2027',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.white54,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _DesktopRoleToggle extends StatelessWidget {
  const _DesktopRoleToggle({
    required this.role,
    required this.onChanged,
  });

  final OperatorRole role;
  final ValueChanged<OperatorRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryNavyLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 6, right: 8),
            child: Text(
              'Role:',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SegmentedButton<OperatorRole>(
            showSelectedIcon: false,
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppTheme.accentTeal;
                }
                return Colors.transparent;
              }),
              foregroundColor: WidgetStateProperty.all(Colors.white),
              side: WidgetStateProperty.all(BorderSide.none),
              textStyle: WidgetStateProperty.all(
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            segments: [
              ButtonSegment(
                value: OperatorRole.clerk,
                label: Text(OperatorRole.clerk.label),
              ),
              ButtonSegment(
                value: OperatorRole.approvingOfficer,
                label: Text(OperatorRole.approvingOfficer.label),
              ),
            ],
            selected: {role},
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty) {
                onChanged(selection.first);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _MobileRoleButton extends StatelessWidget {
  const _MobileRoleButton({
    required this.role,
    required this.onToggle,
  });

  final OperatorRole role;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isOfficer = role == OperatorRole.approvingOfficer;
    return Tooltip(
      message: 'Tap to switch role (Clerk / Approving Officer)',
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onToggle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isOfficer ? AppTheme.accentTeal : AppTheme.primaryNavyLight,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isOfficer ? Icons.verified_user : Icons.badge_outlined,
                size: 14,
                color: Colors.white,
              ),
              const SizedBox(width: 5),
              Text(
                isOfficer ? 'Officer' : 'Clerk',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.swap_horiz, size: 14, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}
