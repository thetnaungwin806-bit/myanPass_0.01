import 'package:flutter/material.dart';

import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';

/// Minimal discrepancy card rendered inside AI Chat responses.
class CrossCheckCard extends StatelessWidget {
  const CrossCheckCard({
    super.key,
    required this.response,
    this.onViewDetails,
  });

  final CrossCheckResponse response;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final clean = response.flags.isEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  clean
                      ? Icons.check_circle_outline
                      : Icons.error_outline,
                  size: 18,
                  color: clean ? p.successFg : p.dangerFg,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    response.summary,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (!clean) ...[
              const SizedBox(height: 12),
              ...response.flags.map(
                (flag) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: flag.category == 'spelling_error'
                        ? p.warningBg
                        : p.dangerBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${flag.title} · ${flag.personName}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: flag.category == 'spelling_error'
                              ? p.warningFg
                              : p.dangerFg,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        flag.detail,
                        style: TextStyle(fontSize: 12.5, color: p.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (onViewDetails != null) ...[
              const SizedBox(height: 4),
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
