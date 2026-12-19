import 'package:flutter/material.dart';

import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';

/// Minimal visual node diagram rendered inside AI Chat responses.
class HierarchyDiagramCard extends StatelessWidget {
  const HierarchyDiagramCard({
    super.key,
    required this.response,
    this.onViewDetails,
  });

  final HierarchyResponse response;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    if (!response.found || response.nodes.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            response.summary,
            style: TextStyle(color: p.textSecondary, fontSize: 13.5),
          ),
        ),
      );
    }

    final root = response.nodes.firstWhere(
      (n) => n.isRoot,
      orElse: () => response.nodes.first,
    );
    final linked = response.nodes.where((n) => !n.isRoot).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    response.title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${response.degree}-Degree',
                  style: TextStyle(fontSize: 12, color: p.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Center(child: _MiniNode(node: root, isRoot: true)),
            if (linked.isNotEmpty) ...[
              Center(
                child: Container(
                  width: 1,
                  height: 18,
                  color: p.border,
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: linked.map((n) => _MiniNode(node: n)).toList(),
              ),
            ],
            if (onViewDetails != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onViewDetails,
                  child: const Text('အသေးစိတ်ကြည့်ရန်'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniNode extends StatelessWidget {
  const _MiniNode({required this.node, this.isRoot = false});

  final HierarchyNode node;
  final bool isRoot;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      width: 176,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isRoot ? p.accentSoft : p.subtleSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isRoot ? p.accent : p.border,
          width: isRoot ? 1.2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            node.nameMm,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            node.badge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: isRoot ? p.accent : p.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
