import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/graph_models.dart';
import '../theme/app_theme.dart';
import '../widgets/graph_layout.dart';

class LinkageGraphScreen extends StatefulWidget {
  const LinkageGraphScreen({super.key, required this.controller});

  final ClerkAppController controller;

  @override
  State<LinkageGraphScreen> createState() => _LinkageGraphScreenState();
}

class _LinkageGraphScreenState extends State<LinkageGraphScreen> {
  final TransformationController _transformCtrl = TransformationController();
  final ValueNotifier<String> _searchTarget = ValueNotifier('HH-102');
  final ValueNotifier<String> _dimension = ValueNotifier('family');
  final ValueNotifier<bool> _loading = ValueNotifier(false);
  final ValueNotifier<Map<String, ProgressiveGraphNode>> _nodes =
      ValueNotifier(const {});
  final ValueNotifier<List<ProgressiveGraphEdge>> _edges =
      ValueNotifier(const []);
  final ValueNotifier<Map<String, Offset>> _positions =
      ValueNotifier(const {});
  final ValueNotifier<String?> _activeNodeId = ValueNotifier(null);
  final ValueNotifier<Set<String>> _expandedKeys = ValueNotifier(const {});

  Size _viewportSize = Size.zero;

  static const _quickTargets = [
    ('HH-102', 'HH-102 · U Kyaw Zin'),
    ('12/TaMaNa(N)142856', 'U Kyaw Zin (NRC)'),
    ('HH-101', 'HH-101 · U Aung Min'),
  ];

  @override
  void initState() {
    super.initState();
    _loadFocalNode(_searchTarget.value);
  }

  @override
  void dispose() {
    _transformCtrl.dispose();
    _searchTarget.dispose();
    _dimension.dispose();
    _loading.dispose();
    _nodes.dispose();
    _edges.dispose();
    _positions.dispose();
    _activeNodeId.dispose();
    _expandedKeys.dispose();
    super.dispose();
  }

  void _centerOn(Offset canvasPoint, {double scale = 1.0}) {
    if (_viewportSize == Size.zero) return;
    final tx = _viewportSize.width / 2 - canvasPoint.dx * scale;
    final ty = _viewportSize.height / 2 - canvasPoint.dy * scale;
    final m = Matrix4.identity()
      ..setEntry(0, 3, tx)
      ..setEntry(1, 3, ty)
      ..setEntry(0, 0, scale)
      ..setEntry(1, 1, scale);
    _transformCtrl.value = m;
  }

  void _zoomBy(double factor) {
    final cur = _transformCtrl.value.clone();
    final curScale = cur.getMaxScaleOnAxis();
    final nextScale = (curScale * factor).clamp(0.45, 2.0);
    final ratio = nextScale / curScale;
    final focal = Offset(_viewportSize.width / 2, _viewportSize.height / 2);
    final mat = Matrix4.identity()
      ..setEntry(0, 3, focal.dx * (1 - ratio))
      ..setEntry(1, 3, focal.dy * (1 - ratio))
      ..setEntry(0, 0, ratio)
      ..setEntry(1, 1, ratio);
    _transformCtrl.value = mat * cur;
  }

  Future<void> _loadFocalNode(String idOrNrc) async {
    _loading.value = true;
    final focal = await widget.controller.apiService.fetchGraphNode(idOrNrc);
    if (focal == null) {
      _nodes.value = const {};
      _edges.value = const [];
      _positions.value = const {};
      _activeNodeId.value = null;
      _expandedKeys.value = const {};
      _loading.value = false;
      return;
    }

    const center = Offset(
      GraphMetrics.canvasWidth / 2,
      GraphMetrics.canvasHeight / 2,
    );
    _nodes.value = {focal.id: focal};
    _edges.value = const [];
    _positions.value = {
      focal.id: Offset(
        center.dx - GraphMetrics.nodeWidth / 2,
        center.dy - GraphMetrics.nodeHeight / 2,
      ),
    };
    _activeNodeId.value = focal.id;
    _expandedKeys.value = const {};
    _loading.value = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerOn(center));
  }

  Future<void> _toggleDirection(String nodeId, String direction) async {
    final dir = direction.toUpperCase();
    final key = '$nodeId:$dir';
    final currentExpanded = Set<String>.from(_expandedKeys.value);

    if (currentExpanded.contains(key)) {
      // Collapse this branch cleanly
      final remainingEdges = _edges.value
          .where((e) => !(e.sourceId == nodeId && e.direction == dir))
          .toList();
      final stillReferenced = <String>{_activeNodeId.value ?? nodeId};
      // Keep the root node even if different from active
      if (_nodes.value.isNotEmpty) {
        stillReferenced.add(_nodes.value.keys.first);
      }
      for (final e in remainingEdges) {
        stillReferenced.add(e.sourceId);
        stillReferenced.add(e.targetId);
      }
      final nextNodes = <String, ProgressiveGraphNode>{
        for (final entry in _nodes.value.entries)
          if (stillReferenced.contains(entry.key)) entry.key: entry.value,
      };
      final nextPos = <String, Offset>{
        for (final entry in _positions.value.entries)
          if (stillReferenced.contains(entry.key)) entry.key: entry.value,
      };
      currentExpanded.remove(key);
      _expandedKeys.value = currentExpanded;
      _edges.value = remainingEdges;
      _nodes.value = nextNodes;
      _positions.value = nextPos;
      return;
    }

    // Expand via Spring Boot / MockApiService
    final resp = await widget.controller.apiService
        .expandGraphDirection(nodeId, dir);
    if (resp.nodes.isEmpty) return;

    final nextNodes = Map<String, ProgressiveGraphNode>.from(_nodes.value);
    final nextPos = Map<String, Offset>.from(_positions.value);
    final newNodesOnly = <ProgressiveGraphNode>[];
    for (final n in resp.nodes) {
      if (!nextNodes.containsKey(n.id)) {
        nextNodes[n.id] = n;
        newNodesOnly.add(n);
      }
    }

    final sourcePos = nextPos[nodeId] ??
        const Offset(
          GraphMetrics.canvasWidth / 2,
          GraphMetrics.canvasHeight / 2,
        );
    final placed = computeExpandedPositions(sourcePos, dir, newNodesOnly);
    nextPos.addAll(placed);

    final nextEdges = List<ProgressiveGraphEdge>.from(_edges.value);
    for (final e in resp.edges) {
      final exists = nextEdges.any(
        (x) =>
            x.sourceId == e.sourceId &&
            x.targetId == e.targetId &&
            x.relationType == e.relationType,
      );
      if (!exists) nextEdges.add(e);
    }

    currentExpanded.add(key);
    _nodes.value = nextNodes;
    _positions.value = nextPos;
    _edges.value = nextEdges;
    _expandedKeys.value = currentExpanded;
  }

  Future<void> _expandAllOneDegree() async {
    final activeId = _activeNodeId.value;
    if (activeId == null) return;
    final node = _nodes.value[activeId];
    if (node == null) return;
    for (final dir in const ['UP', 'DOWN', 'LEFT', 'RIGHT']) {
      if (node.hasDirection(dir) &&
          !_expandedKeys.value.contains('$activeId:$dir')) {
        await _toggleDirection(activeId, dir);
      }
    }
  }

  void _moveNode(String nodeId, Offset delta) {
    final scale = _transformCtrl.value.getMaxScaleOnAxis();
    final adjusted = delta / (scale == 0 ? 1.0 : scale);
    final cur = Map<String, Offset>.from(_positions.value);
    final prev = cur[nodeId];
    if (prev == null) return;
    cur[nodeId] = Offset(
      (prev.dx + adjusted.dx).clamp(
        32.0,
        GraphMetrics.canvasWidth - GraphMetrics.nodeWidth - 32.0,
      ),
      (prev.dy + adjusted.dy).clamp(
        56.0,
        GraphMetrics.canvasHeight - GraphMetrics.nodeHeight - 32.0,
      ),
    );
    _positions.value = cur;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      children: [
        // Top Control Strip
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                valueListenable: _searchTarget,
                builder: (context, val, _) => SizedBox(
                  width: 230,
                  child: DropdownButtonFormField<String>(
                    initialValue: val,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    items: _quickTargets
                        .map(
                          (t) => DropdownMenuItem(
                            value: t.$1,
                            child: Text(t.$2, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (next) {
                      if (next == null) return;
                      _searchTarget.value = next;
                      _loadFocalNode(next);
                    },
                  ),
                ),
              ),
              ValueListenableBuilder<String>(
                valueListenable: _dimension,
                builder: (context, d, _) => Wrap(
                  spacing: 6,
                  children: [
                    for (final item in const [
                      ('family', 'Family'),
                      ('profession', 'Profession'),
                      ('city', 'City'),
                    ])
                      ChoiceChip(
                        label: Text(item.$2),
                        selected: d == item.$1,
                        onSelected: (_) => _dimension.value = item.$1,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Progressive Canvas
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              _viewportSize = Size(constraints.maxWidth, constraints.maxHeight);

              return Stack(
                children: [
                  ListenableBuilder(
                    listenable: Listenable.merge([
                      _loading,
                      _nodes,
                      _edges,
                      _positions,
                      _activeNodeId,
                      _expandedKeys,
                      _dimension,
                    ]),
                    builder: (context, _) {
                      if (_loading.value) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final nodeMap = _nodes.value;
                      final posMap = _positions.value;
                      final edgeList = _edges.value;
                      final activeId = _activeNodeId.value;
                      final expanded = _expandedKeys.value;
                      final dim = _dimension.value;

                      if (nodeMap.isEmpty) {
                        return Center(
                          child: Text(
                            'No citizen found',
                            style: TextStyle(color: p.textSecondary),
                          ),
                        );
                      }

                      final frames = computeHouseholdFrames(nodeMap, posMap);

                      return InteractiveViewer(
                        transformationController: _transformCtrl,
                        constrained: false,
                        boundaryMargin: const EdgeInsets.all(800),
                        minScale: 0.45,
                        maxScale: 2.0,
                        child: SizedBox(
                          width: GraphMetrics.canvasWidth,
                          height: GraphMetrics.canvasHeight,
                          child: Stack(
                            children: [
                              // Dot-grid background
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _DotGridPainter(dotColor: p.border),
                                ),
                              ),
                              // Auto-resizing Dashed Household Frames
                              for (final frame in frames)
                                Positioned.fromRect(
                                  rect: frame.rect,
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: _DashedFramePainter(
                                        borderColor: p.border,
                                        fillColor: p.subtleSurface
                                            .withValues(alpha: 0.35),
                                      ),
                                      child: Align(
                                        alignment: Alignment.topLeft,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          child: Text(
                                            frame.headerText,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: p.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              // Live Curved Bezier Kinship Connectors
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    painter: _ConnectorsPainter(
                                      edges: edgeList,
                                      positions: posMap,
                                      labelBg: p.surface,
                                    ),
                                  ),
                                ),
                              ),
                              // Draggable Progressive Cards + 4-Way Chevrons
                              for (final node in nodeMap.values)
                                if (posMap.containsKey(node.id))
                                  Positioned(
                                    left: posMap[node.id]!.dx - 18,
                                    top: posMap[node.id]!.dy - 18,
                                    child: _NodeWithChevrons(
                                      node: node,
                                      dimension: dim,
                                      isActive: node.id == activeId,
                                      expandedKeys: expanded,
                                      onSelect: () =>
                                          _activeNodeId.value = node.id,
                                      onDrag: (d) => _moveNode(node.id, d),
                                      onExpand: (dir) =>
                                          _toggleDirection(node.id, dir),
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Subtle Floating Action Strip for Active Node (Bottom-left)
                  ValueListenableBuilder<String?>(
                    valueListenable: _activeNodeId,
                    builder: (context, activeId, _) {
                      final active =
                          activeId != null ? _nodes.value[activeId] : null;
                      if (active == null) return const SizedBox.shrink();
                      return Positioned(
                        left: 16,
                        bottom: 16,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      _loadFocalNode(active.id),
                                  child: const Text('Focus Here'),
                                ),
                                TextButton(
                                  onPressed: () => widget.controller
                                      .openInCrossCheck(
                                    active.nrc ?? active.householdSerial,
                                  ),
                                  child: const Text('Cross-Check'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Floating Bottom-Right Toolbar
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: Card(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Zoom Out',
                            onPressed: () => _zoomBy(0.85),
                            icon: const Icon(Icons.remove, size: 18),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Fit / Reset',
                            onPressed: () => _loadFocalNode(_searchTarget.value),
                            icon: const Icon(Icons.center_focus_strong, size: 18),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Expand All 1-Deg',
                            onPressed: _expandAllOneDegree,
                            icon: const Icon(Icons.unfold_more, size: 18),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Zoom In',
                            onPressed: () => _zoomBy(1.18),
                            icon: const Icon(Icons.add, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _NodeWithChevrons extends StatelessWidget {
  const _NodeWithChevrons({
    required this.node,
    required this.dimension,
    required this.isActive,
    required this.expandedKeys,
    required this.onSelect,
    required this.onDrag,
    required this.onExpand,
  });

  final ProgressiveGraphNode node;
  final String dimension;
  final bool isActive;
  final Set<String> expandedKeys;
  final VoidCallback onSelect;
  final ValueChanged<Offset> onDrag;
  final ValueChanged<String> onExpand;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const pad = 18.0;
    const w = GraphMetrics.nodeWidth;
    const h = GraphMetrics.nodeHeight;

    final isMale = node.gender.toUpperCase() == 'M';
    final genderColor =
        isMale ? const Color(0xFF2563EB) : const Color(0xFFE11D48);

    return SizedBox(
      width: w + pad * 2,
      height: h + pad * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          GestureDetector(
            onTap: onSelect,
            onPanUpdate: (d) => onDrag(d.delta),
            child: Container(
              width: w,
              height: h,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isActive ? p.accent : p.border,
                  width: isActive ? 1.6 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top row: HH-102 · Head  +  NO NRC / Flagged badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${node.householdSerial} · ${node.roleInHousehold}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: p.textSecondary,
                          ),
                        ),
                      ),
                      if (!node.hasNrc)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: p.subtleSurface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'NO NRC',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: p.textSecondary,
                            ),
                          ),
                        )
                      else if (node.flagged)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: p.dangerBg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Flagged',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: p.dangerFg,
                            ),
                          ),
                        ),
                    ],
                  ),
                  // Middle: Bold English + Burmese name
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        node.nameEn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        node.nameMm,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  // Bottom: Gender icon + NRC/DOB + optional dimension pill
                  Row(
                    children: [
                      Icon(
                        isMale ? Icons.male : Icons.female,
                        size: 14,
                        color: genderColor,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          node.hasNrc ? (node.nrc ?? '-') : node.dob,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: p.textSecondary,
                          ),
                        ),
                      ),
                      if (dimension != 'family')
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: p.accentSoft,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            node.dimensionTag(dimension),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: p.accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 4-Way Directional Expand / Collapse Chevrons
          Positioned(
            top: 4,
            child: _ChevronButton(
              icon: Icons.keyboard_arrow_up,
              hasMore: node.hasUp && !expandedKeys.contains('${node.id}:UP'),
              isExpanded: expandedKeys.contains('${node.id}:UP'),
              onTap: () => onExpand('UP'),
            ),
          ),
          Positioned(
            bottom: 4,
            child: _ChevronButton(
              icon: Icons.keyboard_arrow_down,
              hasMore:
                  node.hasDown && !expandedKeys.contains('${node.id}:DOWN'),
              isExpanded: expandedKeys.contains('${node.id}:DOWN'),
              onTap: () => onExpand('DOWN'),
            ),
          ),
          Positioned(
            left: 4,
            child: _ChevronButton(
              icon: Icons.keyboard_arrow_left,
              hasMore:
                  node.hasLeft && !expandedKeys.contains('${node.id}:LEFT'),
              isExpanded: expandedKeys.contains('${node.id}:LEFT'),
              onTap: () => onExpand('LEFT'),
            ),
          ),
          Positioned(
            right: 4,
            child: _ChevronButton(
              icon: Icons.keyboard_arrow_right,
              hasMore:
                  node.hasRight && !expandedKeys.contains('${node.id}:RIGHT'),
              isExpanded: expandedKeys.contains('${node.id}:RIGHT'),
              onTap: () => onExpand('RIGHT'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChevronButton extends StatelessWidget {
  const _ChevronButton({
    required this.icon,
    required this.hasMore,
    required this.isExpanded,
    required this.onTap,
  });

  final IconData icon;
  final bool hasMore;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (!hasMore && !isExpanded) return const SizedBox.shrink();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: isExpanded ? p.accentSoft : p.surface,
          shape: CircleBorder(
            side: BorderSide(color: isExpanded ? p.accent : p.border),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 24,
              height: 24,
              child: Icon(
                icon,
                size: 16,
                color: isExpanded ? p.accent : p.textSecondary,
              ),
            ),
          ),
        ),
        if (hasMore)
          Positioned(
            right: -1,
            top: -1,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: p.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  _DotGridPainter({required this.dotColor});
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dotColor.withValues(alpha: 0.5);
    const step = 28.0;
    for (double x = step; x < size.width; x += step) {
      for (double y = step; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter old) => old.dotColor != dotColor;
}

class _DashedFramePainter extends CustomPainter {
  _DashedFramePainter({required this.borderColor, required this.fillColor});
  final Color borderColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    canvas.drawRRect(rrect, Paint()..color = fillColor);

    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    const dash = 7.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + dash, metric.length)),
          paint,
        );
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedFramePainter old) =>
      old.borderColor != borderColor || old.fillColor != fillColor;
}

class _ConnectorsPainter extends CustomPainter {
  _ConnectorsPainter({
    required this.edges,
    required this.positions,
    required this.labelBg,
  });

  final List<ProgressiveGraphEdge> edges;
  final Map<String, Offset> positions;
  final Color labelBg;

  @override
  void paint(Canvas canvas, Size size) {
    final drawnPairs = <String>{};

    for (final edge in edges) {
      final pairKey = (edge.sourceId.compareTo(edge.targetId) <= 0)
          ? '${edge.sourceId}-${edge.targetId}'
          : '${edge.targetId}-${edge.sourceId}';
      if (isSpouseDoubleLine(edge.relationType) &&
          !drawnPairs.add('spouse-$pairKey')) {
        continue;
      }

      final srcPos = positions[edge.sourceId];
      final dstPos = positions[edge.targetId];
      if (srcPos == null || dstPos == null) continue;

      final srcRect = Rect.fromLTWH(
        srcPos.dx,
        srcPos.dy,
        GraphMetrics.nodeWidth,
        GraphMetrics.nodeHeight,
      );
      final dstRect = Rect.fromLTWH(
        dstPos.dx,
        dstPos.dy,
        GraphMetrics.nodeWidth,
        GraphMetrics.nodeHeight,
      );
      final (start, end, verticalAxis) = computeDynamicPorts(srcRect, dstRect);
      final color = graphEdgeColor(edge.relationType);

      final paint = Paint()
        ..color = color
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;

      Offset labelCenter;
      if (isSpouseDoubleLine(edge.relationType)) {
        final vec = verticalAxis ? const Offset(3.5, 0) : const Offset(0, 3.5);
        canvas.drawPath(
          buildConnectorPath(start - vec, end - vec, verticalAxis),
          paint,
        );
        canvas.drawPath(
          buildConnectorPath(start + vec, end + vec, verticalAxis),
          paint,
        );
        labelCenter = (start + end) / 2;
      } else {
        final path = buildConnectorPath(start, end, verticalAxis);
        canvas.drawPath(path, paint);
        final metrics = path.computeMetrics().toList();
        labelCenter = metrics.isNotEmpty
            ? (metrics.first
                    .getTangentForOffset(metrics.first.length / 2)
                    ?.position ??
                (start + end) / 2)
            : (start + end) / 2;

        // Subtle arrowhead at end
        final tangent = metrics.isNotEmpty
            ? metrics.first.getTangentForOffset(metrics.first.length)
            : null;
        if (tangent != null) {
          final angle = math.atan2(tangent.vector.dy, tangent.vector.dx);
          const arrowLen = 8.0;
          final p1 = Offset(
            end.dx - arrowLen * math.cos(angle - 0.45),
            end.dy - arrowLen * math.sin(angle - 0.45),
          );
          final p2 = Offset(
            end.dx - arrowLen * math.cos(angle + 0.45),
            end.dy - arrowLen * math.sin(angle + 0.45),
          );
          canvas.drawPath(
            Path()
              ..moveTo(p1.dx, p1.dy)
              ..lineTo(end.dx, end.dy)
              ..lineTo(p2.dx, p2.dy),
            paint,
          );
        }
      }

      // Midpoint label pill
      final label = displayRelationLabel(edge.relationType);
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final rect = Rect.fromCenter(
        center: labelCenter,
        width: tp.width + 12,
        height: tp.height + 5,
      );
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(999));
      canvas.drawRRect(rrect, Paint()..color = labelBg);
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = color.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      tp.paint(
        canvas,
        Offset(labelCenter.dx - tp.width / 2, labelCenter.dy - tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConnectorsPainter old) => true;
}
