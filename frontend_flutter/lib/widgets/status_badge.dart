import 'package:flutter/material.dart';

import '../models/citizen_case.dart';
import '../theme/app_theme.dart';

/// Quiet subtle status dot + short single-line label.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
  });

  final CaseStatus status;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final (Color fg, Color bg, String text) = switch (status) {
      CaseStatus.verified => (p.successFg, p.successBg, 'အတည်ပြုပြီး'),
      CaseStatus.flagged => (p.dangerFg, p.dangerBg, 'ကွဲလွဲချက်ရှိ'),
      CaseStatus.submittedToOfficer => (p.accent, p.accentSoft, 'တင်ပြပြီး'),
      CaseStatus.returnedForEdit => (p.warningFg, p.warningBg, 'ပြင်ဆင်ရန်'),
      CaseStatus.pending => (p.warningFg, p.warningBg, 'စိစစ်ဆဲ'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
