import 'package:flutter/material.dart';

import '../models/citizen_case.dart';
import '../theme/app_theme.dart';

/// Crisp, theme-aware status badge for both Light and Dark government themes.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
  });

  final CaseStatus status;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final (Color fg, Color bg, Color border, IconData icon) = switch (status) {
      CaseStatus.verified => (
          p.verifiedFg,
          p.verifiedBg,
          p.verifiedBorder,
          Icons.verified_outlined,
        ),
      CaseStatus.flagged => (
          p.flaggedFg,
          p.flaggedBg,
          p.flaggedBorder,
          Icons.flag_outlined,
        ),
      CaseStatus.submittedToOfficer => (
          p.infoFg,
          p.infoBg,
          p.infoBorder,
          Icons.send_outlined,
        ),
      CaseStatus.returnedForEdit => (
          p.pendingFg,
          p.pendingBg,
          p.pendingBorder,
          Icons.reply_outlined,
        ),
      CaseStatus.pending => (
          p.pendingFg,
          p.pendingBg,
          p.pendingBorder,
          Icons.schedule_outlined,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              status.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                height: 1.3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
