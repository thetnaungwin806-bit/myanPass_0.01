import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/graph_models.dart';

class GraphMetrics {
  const GraphMetrics._();

  static const double canvasWidth = 2400;
  static const double canvasHeight = 1600;
  static const double nodeWidth = 236;
  static const double nodeHeight = 112;
  static const double hGap = 64;
  static const double vGap = 96;
}

class HouseholdGroupFrame {
  const HouseholdGroupFrame({
    required this.serialNumber,
    required this.headerText,
    required this.rect,
  });

  final String serialNumber;
  final String headerText;
  final Rect rect;
}

/// Specific color mapping for kinship connector lines.
Color graphEdgeColor(String relationType) {
  final lower = relationType.toLowerCase();
  if (lower.contains('spouse') || lower.contains('married')) {
    return const Color(0xFF2563EB); // Double blue lines for married couples
  }
  if (lower.contains('father') || lower.contains('dad')) {
    return const Color(0xFF4F46E5); // Indigo
  }
  if (lower.contains('mother') || lower.contains('mom')) {
    return const Color(0xFFC026D3); // Magenta
  }
  if (lower.contains('son')) {
    return const Color(0xFF0D9488); // Teal
  }
  if (lower.contains('daughter')) {
    return const Color(0xFFE11D48); // Rose
  }
  if (lower.contains('sibling') ||
      lower.contains('brother') ||
      lower.contains('sister')) {
    return const Color(0xFFD97706); // Amber
  }
  if (lower.contains('grand')) {
    return const Color(0xFF7C3AED); // Violet
  }
  return const Color(0xFF64748B);
}

bool isSpouseDoubleLine(String relationType) {
  final lower = relationType.toLowerCase();
  return lower.contains('spouse') || lower.contains('married');
}

String displayRelationLabel(String relationType) {
  if (relationType.isEmpty) return 'Relative';
  final lower = relationType.toLowerCase();
  return lower[0].toUpperCase() + lower.substring(1);
}

/// Computes auto-resizing dashed container frames grouped by householdSerial.
List<HouseholdGroupFrame> computeHouseholdFrames(
  Map<String, ProgressiveGraphNode> nodesById,
  Map<String, Offset> positions,
) {
  final grouped = <String, List<ProgressiveGraphNode>>{};
  for (final n in nodesById.values) {
    if (!positions.containsKey(n.id)) continue;
    grouped.putIfAbsent(n.householdSerial, () => []).add(n);
  }

  const padL = 24.0;
  const padR = 24.0;
  const padT = 44.0;
  const padB = 24.0;

  final frames = <HouseholdGroupFrame>[];
  for (final entry in grouped.entries) {
    final members = entry.value;
    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (final m in members) {
      final pos = positions[m.id]!;
      minX = math.min(minX, pos.dx);
      minY = math.min(minY, pos.dy);
      maxX = math.max(maxX, pos.dx + GraphMetrics.nodeWidth);
      maxY = math.max(maxY, pos.dy + GraphMetrics.nodeHeight);
    }

    final first = members.first;
    final headerParts = [
      first.householdSerial,
      if (first.householdTownship.isNotEmpty) first.householdTownship,
      if (first.householdRegion.isNotEmpty) first.householdRegion,
    ];
    frames.add(
      HouseholdGroupFrame(
        serialNumber: first.householdSerial,
        headerText: headerParts.join(' · '),
        rect: Rect.fromLTRB(
          minX - padL,
          minY - padT,
          maxX + padR,
          maxY + padB,
        ),
      ),
    );
  }
  return frames;
}

/// Places newly expanded relatives cleanly relative to the source node.
Map<String, Offset> computeExpandedPositions(
  Offset sourcePos,
  String direction,
  List<ProgressiveGraphNode> newNodes,
) {
  final out = <String, Offset>{};
  if (newNodes.isEmpty) return out;
  const w = GraphMetrics.nodeWidth;
  const h = GraphMetrics.nodeHeight;
  final dir = direction.toUpperCase();

  if (dir == 'UP' || dir == 'DOWN') {
    final rowW = newNodes.length * w + (newNodes.length - 1) * GraphMetrics.hGap;
    final startX = sourcePos.dx + w / 2 - rowW / 2;
    final y = dir == 'UP'
        ? sourcePos.dy - h - GraphMetrics.vGap
        : sourcePos.dy + h + GraphMetrics.vGap;
    for (var i = 0; i < newNodes.length; i++) {
      out[newNodes[i].id] = _clamp(
        Offset(startX + i * (w + GraphMetrics.hGap), y),
      );
    }
  } else {
    final colH = newNodes.length * h + (newNodes.length - 1) * 44.0;
    final startY = sourcePos.dy + h / 2 - colH / 2;
    final x = dir == 'LEFT'
        ? sourcePos.dx - w - GraphMetrics.hGap - 20
        : sourcePos.dx + w + GraphMetrics.hGap + 20;
    for (var i = 0; i < newNodes.length; i++) {
      out[newNodes[i].id] = _clamp(
        Offset(x, startY + i * (h + 44.0)),
      );
    }
  }
  return out;
}

Offset _clamp(Offset p) => Offset(
      p.dx.clamp(40.0, GraphMetrics.canvasWidth - GraphMetrics.nodeWidth - 40.0),
      p.dy.clamp(60.0, GraphMetrics.canvasHeight - GraphMetrics.nodeHeight - 40.0),
    );

(Offset start, Offset end, bool verticalAxis) computeDynamicPorts(
  Rect src,
  Rect dst,
) {
  final dx = dst.center.dx - src.center.dx;
  final dy = dst.center.dy - src.center.dy;

  if (dy.abs() >= dx.abs() * 0.72) {
    return dy >= 0
        ? (src.bottomCenter, dst.topCenter, true)
        : (src.topCenter, dst.bottomCenter, true);
  }
  return dx >= 0
      ? (src.centerRight, dst.centerLeft, false)
      : (src.centerLeft, dst.centerRight, false);
}

Path buildConnectorPath(Offset start, Offset end, bool verticalAxis) {
  final path = Path()..moveTo(start.dx, start.dy);
  if (verticalAxis) {
    final midY = (start.dy + end.dy) / 2;
    path.cubicTo(start.dx, midY, end.dx, midY, end.dx, end.dy);
  } else {
    final midX = (start.dx + end.dx) / 2;
    path.cubicTo(midX, start.dy, midX, end.dy, end.dx, end.dy);
  }
  return path;
}
