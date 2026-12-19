import 'package:flutter/material.dart';

import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';

/// Displays multi-degree cross-document verification flags (Mismatch,
/// Spelling Error, Possible Fraud Anomaly) directly inside AI Chat.
class CrossCheckCard extends StatelessWidget {
  const CrossCheckCard({
    super.key,
    required this.response,
  });

  final CrossCheckResponse response;

  String _categoryLabel(String category) {
    switch (category) {
      case 'fraud_anomaly':
        return 'Possible Fraud';
      case 'spelling_error':
        return 'Spelling Variance';
      case 'mismatch':
      default:
        return 'Mismatch';
    }
  }

  Color _categoryFg(String category) {
    if (category == 'spelling_error') return AppTheme.pendingFg;
    return AppTheme.flaggedFg;
  }

  Color _categoryBg(String category) {
    if (category == 'spelling_error') return AppTheme.pendingBg;
    return AppTheme.flaggedBg;
  }

  @override
  Widget build(BuildContext context) {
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
                const Icon(
                  Icons.fact_check_outlined,
                  size: 18,
                  color: AppTheme.primaryNavy,
                ),
                Text(
                  '${response.degree}-Degree Cross-Check',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                Chip(
                  label: Text('${response.checkedPersons} persons'),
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
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            if (response.flags.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.verifiedBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.verifiedBorder),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 16,
                      color: AppTheme.verifiedFg,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'All traversed records passed cross-document verification.',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.verifiedFg,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...response.flags.map(
                (flag) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _categoryBg(flag.category).withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _categoryFg(flag.category).withValues(alpha: 0.35),
                    ),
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
                              color: _categoryFg(flag.category),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _categoryLabel(flag.category),
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            flag.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _categoryFg(flag.category),
                            ),
                          ),
                          Text(
                            '(${flag.degree}-deg)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${flag.personName} • ${flag.personNrc}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        flag.detail,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
