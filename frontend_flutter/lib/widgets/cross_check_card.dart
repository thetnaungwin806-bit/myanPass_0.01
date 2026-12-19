import 'package:flutter/material.dart';

import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';

/// Theme-aware multi-degree cross-document verification alert card.
class CrossCheckCard extends StatelessWidget {
  const CrossCheckCard({
    super.key,
    required this.response,
    this.onSaveDraft,
  });

  final CrossCheckResponse response;
  final VoidCallback? onSaveDraft;

  String _categoryLabel(String category) {
    switch (category) {
      case 'fraud_anomaly':
        return 'မသင်္ကာဖွယ် (Fraud)';
      case 'spelling_error':
        return 'စာလုံးပေါင်းမှား';
      case 'mismatch':
      default:
        return 'မကိုက်ညီမှု';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.fact_check_outlined, size: 18, color: p.textPrimary),
                Text(
                  '${response.degree}-ဆင့် တိုက်ဆိုင်စစ်ဆေးချက်',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                Chip(
                  label: Text('${response.checkedPersons} ဦး စစ်ဆေးပြီး'),
                  visualDensity: VisualDensity.compact,
                ),
                if (response.householdSerial != null)
                  Chip(
                    label: Text(response.householdSerial!),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              response.summary,
              style: TextStyle(fontSize: 13.5, color: p.textSecondary),
            ),
            const SizedBox(height: 10),
            if (response.flags.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.verifiedBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: p.verifiedBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_outlined, size: 16, color: p.verifiedFg),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ဆက်နွှယ်သူအားလုံး စာရွက်စာတမ်း ကိုက်ညီပါသည်။',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: p.verifiedFg,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...response.flags.map((flag) {
                final isSpelling = flag.category == 'spelling_error';
                final fg = isSpelling ? p.pendingFg : p.flaggedFg;
                final bg = isSpelling ? p.pendingBg : p.flaggedBg;
                final border = isSpelling ? p.pendingBorder : p.flaggedBorder;

                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: fg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _categoryLabel(flag.category),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.surface,
                              ),
                            ),
                          ),
                          Text(
                            flag.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: fg,
                            ),
                          ),
                          Text(
                            '(${flag.degree}-ဆင့်)',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${flag.personName} • ${flag.personNrc}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        flag.detail,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            if (onSaveDraft != null) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: onSaveDraft,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                  label: const Text('မူကြမ်းအဖြစ်သိမ်းရန်'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
