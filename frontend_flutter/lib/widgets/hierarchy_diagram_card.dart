import 'package:flutter/material.dart';

import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';

/// Theme-aware bordered hierarchy diagram card for Family, Profession,
/// and City/Origin views. Uses flat colors & 1px borders for zero lag.
class HierarchyDiagramCard extends StatelessWidget {
  const HierarchyDiagramCard({
    super.key,
    required this.response,
    this.onInspectHousehold,
  });

  final HierarchyResponse response;
  final VoidCallback? onInspectHousehold;

  IconData _dimensionIcon(String dim) {
    switch (dim) {
      case 'profession':
        return Icons.work_outline;
      case 'city':
        return Icons.location_city_outlined;
      case 'education':
        return Icons.school_outlined;
      default:
        return Icons.account_tree_outlined;
    }
  }

  String _relationForNode(String nodeId, String rootId) {
    for (final e in response.edges) {
      if (e.fromId == rootId && e.toId == nodeId) {
        return e.relationType.toUpperCase();
      }
      if (e.toId == nodeId) {
        return e.relationType.toUpperCase();
      }
    }
    return 'LINKED';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cs = Theme.of(context).colorScheme;

    if (!response.found || response.nodes.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            response.summary,
            style: TextStyle(color: p.textSecondary),
          ),
        ),
      );
    }

    final root = response.nodes.firstWhere(
      (n) => n.isRoot,
      orElse: () => response.nodes.first,
    );
    final degree1 = response.nodes.where((n) => n.degree == 1).toList();
    final degree2 = response.nodes.where((n) => n.degree >= 2).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: p.goldSoftBg,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: p.goldAccent),
                  ),
                  child: Icon(
                    _dimensionIcon(response.dimension),
                    size: 18,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    response.title,
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.subtleSurface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: p.border),
                  ),
                  child: Text(
                    '${response.degree}-ဆင့်',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              response.summary,
              style: TextStyle(fontSize: 13, color: p.textSecondary),
            ),
            const Divider(height: 20),
            Center(
              child: _HierarchyNodeTile(
                node: root,
                relationLabel: 'SUBJECT',
                isRoot: true,
              ),
            ),
            if (degree1.isNotEmpty) ...[
              _TreeConnector(color: p.goldAccent),
              Center(
                child: Text(
                  '၁-ဆင့် ဆက်နွှယ်သူများ (1-DEGREE)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: p.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: degree1
                    .map(
                      (n) => _HierarchyNodeTile(
                        node: n,
                        relationLabel: _relationForNode(n.id, root.id),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (degree2.isNotEmpty) ...[
              _TreeConnector(color: p.goldAccent),
              Center(
                child: Text(
                  '၂-ဆင့် ဆက်နွှယ်သူများ (2-DEGREE)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: p.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: degree2
                    .map(
                      (n) => _HierarchyNodeTile(
                        node: n,
                        relationLabel: _relationForNode(n.id, root.id),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (onInspectHousehold != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: onInspectHousehold,
                  icon: const Icon(Icons.fact_check_outlined, size: 16),
                  label: const Text('ကွဲလွဲချက် စစ်ဆေးမည်'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TreeConnector extends StatelessWidget {
  const _TreeConnector({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Container(width: 2, height: 14, color: color),
            Icon(Icons.arrow_drop_down, size: 18, color: color),
          ],
        ),
      ),
    );
  }
}

class _HierarchyNodeTile extends StatelessWidget {
  const _HierarchyNodeTile({
    required this.node,
    required this.relationLabel,
    this.isRoot = false,
  });

  final HierarchyNode node;
  final String relationLabel;
  final bool isRoot;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cs = Theme.of(context).colorScheme;

    final bg = isRoot ? p.sidebarBg : p.subtleSurface;
    final fg = isRoot ? p.sidebarText : p.textPrimary;
    final fgMuted = isRoot ? p.sidebarTextMuted : p.textSecondary;
    final borderCol = isRoot ? p.goldAccent : p.border;

    return Container(
      width: 256,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderCol, width: isRoot ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isRoot ? p.goldAccent : p.goldSoftBg,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: isRoot ? p.goldAccent : p.border),
                ),
                child: Text(
                  relationLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: isRoot ? p.sidebarBg : p.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  node.nrc,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 11, color: fgMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            node.nameMm,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.4,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          Text(
            node.nameEn,
            style: TextStyle(fontSize: 12.5, height: 1.35, color: fgMuted),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: isRoot ? p.sidebarActiveBg : cs.surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: isRoot ? p.sidebarBorder : p.border),
            ),
            child: Text(
              node.badge,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
