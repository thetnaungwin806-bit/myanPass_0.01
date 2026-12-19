import 'package:flutter/material.dart';

import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';

/// Interactive dynamic hierarchy diagram card rendered inside AI Chat bubbles
/// for Family Relation, Profession, City/Origin, or attribute-based views.
class HierarchyDiagramCard extends StatelessWidget {
  const HierarchyDiagramCard({
    super.key,
    required this.response,
  });

  final HierarchyResponse response;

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
    if (!response.found || response.nodes.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            response.summary,
            style: const TextStyle(color: AppTheme.textSecondary),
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
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.verifiedBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _dimensionIcon(response.dimension),
                    size: 16,
                    color: AppTheme.accentTeal,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    response.title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ),
                Chip(
                  label: Text('${response.degree}-Degree'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              response.summary,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.textSecondary,
              ),
            ),
            const Divider(height: 18),

            // Root Node
            Center(
              child: _HierarchyNodeTile(
                node: root,
                relationLabel: 'SUBJECT',
                isRoot: true,
              ),
            ),

            // 1-Degree Tier
            if (degree1.isNotEmpty) ...[
              const _TreeConnector(),
              const Center(
                child: Text(
                  '1-DEGREE CONNECTIONS',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppTheme.textSecondary,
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

            // 2-Degree Tier
            if (degree2.isNotEmpty) ...[
              const _TreeConnector(),
              const Center(
                child: Text(
                  '2-DEGREE CONNECTIONS',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppTheme.textSecondary,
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
          ],
        ),
      ),
    );
  }
}

class _TreeConnector extends StatelessWidget {
  const _TreeConnector();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Container(width: 2, height: 14, color: AppTheme.accentTeal),
            const Icon(Icons.arrow_drop_down, size: 18, color: AppTheme.accentTeal),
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
    return Container(
      width: 240,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isRoot ? AppTheme.primaryNavy : AppTheme.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isRoot ? AppTheme.primaryNavy : AppTheme.borderSlate,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isRoot ? AppTheme.accentTeal : AppTheme.verifiedBg,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  relationLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isRoot ? Colors.white : AppTheme.verifiedFg,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                node.nrc,
                style: TextStyle(
                  fontSize: 10.5,
                  color: isRoot ? Colors.white70 : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            node.nameMm,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: isRoot ? Colors.white : AppTheme.textPrimary,
            ),
          ),
          Text(
            node.nameEn,
            style: TextStyle(
              fontSize: 12,
              color: isRoot ? Colors.white70 : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isRoot
                  ? Colors.white.withValues(alpha: 0.14)
                  : AppTheme.surfaceWhite,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isRoot ? Colors.white24 : AppTheme.borderSlate,
              ),
            ),
            child: Text(
              node.badge,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isRoot ? Colors.white : AppTheme.primaryNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
