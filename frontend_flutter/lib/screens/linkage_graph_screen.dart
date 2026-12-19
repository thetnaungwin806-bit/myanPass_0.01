import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';

class LinkageGraphScreen extends StatefulWidget {
  const LinkageGraphScreen({super.key, required this.controller});

  final ClerkAppController controller;

  @override
  State<LinkageGraphScreen> createState() => _LinkageGraphScreenState();
}

class _LinkageGraphScreenState extends State<LinkageGraphScreen> {
  final ValueNotifier<String> _target = ValueNotifier('HH-DEMO-1001');
  final ValueNotifier<String> _dim = ValueNotifier('family');
  final ValueNotifier<int> _degree = ValueNotifier(1);
  final ValueNotifier<HierarchyResponse?> _data = ValueNotifier(null);
  final ValueNotifier<bool> _loading = ValueNotifier(false);
  final ValueNotifier<HierarchyNode?> _selectedNode = ValueNotifier(null);

  static const _targets = [
    'HH-DEMO-1001',
    '12/MRK(N)123456',
    'HH-DEMO-90421',
    'HH-DEMO-3003',
    'HH-DEMO-4004',
  ];

  @override
  void initState() {
    super.initState();
    _target.value = widget.controller.graphTarget.value;
    widget.controller.graphTarget.addListener(_onExternal);
    _load();
  }

  void _onExternal() {
    final t = widget.controller.graphTarget.value;
    if (!_targets.contains(t)) {
      _target.value = 'HH-DEMO-1001';
    } else {
      _target.value = t;
    }
    _load();
  }

  @override
  void dispose() {
    widget.controller.graphTarget.removeListener(_onExternal);
    _target.dispose();
    _dim.dispose();
    _degree.dispose();
    _data.dispose();
    _loading.dispose();
    _selectedNode.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _loading.value = true;
    _selectedNode.value = null;
    final dimWord = switch (_dim.value) {
      'profession' => 'profession hierarchy',
      'city' => 'city hierarchy',
      _ => 'relation hierarchy',
    };
    final res = await widget.controller.apiService.nlHierarchy(
      'Show ${_degree.value}-degree $dimWord for ${_target.value}',
    );
    _data.value = res;
    _loading.value = false;
  }

  String _relationFor(HierarchyResponse res, HierarchyNode n) {
    if (n.isRoot) return 'Subject';
    for (final e in res.edges) {
      if (e.toId == n.id) return e.relationType;
    }
    return 'Relative';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      children: [
        // Clean Top Control Strip
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: p.surface,
            border: Border(bottom: BorderSide(color: p.border)),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ValueListenableBuilder<String>(
                valueListenable: _target,
                builder: (context, val, _) {
                  return SizedBox(
                    width: 210,
                    child: DropdownButtonFormField<String>(
                      initialValue: _targets.contains(val) ? val : _targets.first,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: _targets
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (next) {
                        if (next == null) return;
                        _target.value = next;
                        _load();
                      },
                    ),
                  );
                },
              ),
              ValueListenableBuilder<String>(
                valueListenable: _dim,
                builder: (context, d, _) {
                  return Wrap(
                    spacing: 6,
                    children: [
                      for (final item in const [
                        ('family', 'ဆွေစဉ်မျိုးဆက်'),
                        ('profession', 'အလုပ်အကိုင်'),
                        ('city', 'နေရပ်မြို့'),
                      ])
                        ChoiceChip(
                          label: Text(item.$2),
                          selected: d == item.$1,
                          onSelected: (_) {
                            _dim.value = item.$1;
                            _load();
                          },
                        ),
                    ],
                  );
                },
              ),
              ValueListenableBuilder<int>(
                valueListenable: _degree,
                builder: (context, deg, _) {
                  return Wrap(
                    spacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('1-Degree'),
                        selected: deg == 1,
                        onSelected: (_) {
                          _degree.value = 1;
                          _load();
                        },
                      ),
                      ChoiceChip(
                        label: const Text('2-Degree'),
                        selected: deg == 2,
                        onSelected: (_) {
                          _degree.value = 2;
                          _load();
                        },
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        // Interactive Pan & Zoom Canvas + Node Popover
        Expanded(
          child: Stack(
            children: [
              ListenableBuilder(
                listenable: Listenable.merge([_loading, _data, _selectedNode]),
                builder: (context, _) {
                  if (_loading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final res = _data.value;
                  if (res == null || !res.found || res.nodes.isEmpty) {
                    return Center(
                      child: Text(
                        'ဆက်နွှယ်မှု မတွေ့ပါ',
                        style: TextStyle(color: p.textSecondary),
                      ),
                    );
                  }

                  final root = res.nodes.firstWhere(
                    (n) => n.isRoot,
                    orElse: () => res.nodes.first,
                  );
                  final deg1 = res.nodes.where((n) => n.degree == 1).toList();
                  final deg2 = res.nodes.where((n) => n.degree >= 2).toList();
                  final selId = _selectedNode.value?.id;

                  return InteractiveViewer(
                    boundaryMargin: const EdgeInsets.all(200),
                    minScale: 0.6,
                    maxScale: 2.0,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _GraphNodeCard(
                              node: root,
                              isRoot: true,
                              selected: selId == root.id,
                              onTap: () => _selectedNode.value = root,
                            ),
                            if (deg1.isNotEmpty) ...[
                              Container(width: 1.5, height: 28, color: p.border),
                              Wrap(
                                spacing: 16,
                                runSpacing: 16,
                                alignment: WrapAlignment.center,
                                children: deg1
                                    .map(
                                      (n) => _GraphNodeCard(
                                        node: n,
                                        selected: selId == n.id,
                                        onTap: () => _selectedNode.value = n,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                            if (deg2.isNotEmpty) ...[
                              Container(width: 1.5, height: 28, color: p.border),
                              Wrap(
                                spacing: 16,
                                runSpacing: 16,
                                alignment: WrapAlignment.center,
                                children: deg2
                                    .map(
                                      (n) => _GraphNodeCard(
                                        node: n,
                                        selected: selId == n.id,
                                        onTap: () => _selectedNode.value = n,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              // Floating Node Popover
              ValueListenableBuilder<HierarchyNode?>(
                valueListenable: _selectedNode,
                builder: (context, node, _) {
                  final res = _data.value;
                  if (node == null || res == null) {
                    return const SizedBox.shrink();
                  }
                  return Positioned(
                    right: 16,
                    bottom: 16,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      node.nameMm,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => _selectedNode.value = null,
                                    icon: const Icon(Icons.close, size: 16),
                                  ),
                                ],
                              ),
                              Text(
                                node.nrc,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: p.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _relationFor(res, node),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: p.accent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () => widget.controller
                                      .openInCrossCheck(node.nrc),
                                  child: const Text('Cross-Check'),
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
            ],
          ),
        ),
      ],
    );
  }
}

class _GraphNodeCard extends StatelessWidget {
  const _GraphNodeCard({
    required this.node,
    required this.onTap,
    this.isRoot = false,
    this.selected = false,
  });

  final HierarchyNode node;
  final VoidCallback onTap;
  final bool isRoot;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Material(
      color: isRoot ? p.accentSoft : p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: (isRoot || selected) ? p.accent : p.border,
          width: (isRoot || selected) ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 190,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                node.nameMm,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                node.badge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  color: isRoot ? p.accent : p.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
