import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

/// Panel 1: မူလစာမျက်နှာ (Clerk Overview Dashboard).
class ClerkDashboardScreen extends StatelessWidget {
  const ClerkDashboardScreen({
    super.key,
    required this.controller,
  });

  final ClerkAppController controller;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'မူလစာမျက်နှာ — စာရေးလုပ်ငန်းခွင် အကျဉ်းချုပ်',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          'နေ့စဉ် မှတ်တမ်းသွင်းယူမှု၊ OCR စကင်ဖတ်မှုနှင့် အရာရှိထံ တင်ပြရန်အသင့်ဖြစ်နေသော စာရင်းများ',
          style: TextStyle(fontSize: 14, color: p.textSecondary),
        ),
        const SizedBox(height: 18),

        // 4 Compact KPI Cards (granular rebuild on cases / drafts only)
        ListenableBuilder(
          listenable: Listenable.merge([controller.cases, controller.drafts]),
          builder: (context, _) {
            final allCases = controller.cases.value;
            final flaggedCount =
                allCases.where((c) => c.status == CaseStatus.flagged).length;
            final submittedCount = allCases
                .where((c) => c.status == CaseStatus.submittedToOfficer)
                .length;
            final draftCount = controller.drafts.value.length;

            return LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 820 ? 4 : 2;
                final spacing = 12.0;
                final cardWidth =
                    (constraints.maxWidth - spacing * (cols - 1)) / cols;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    _KpiTile(
                      width: cardWidth,
                      label: 'ယနေ့ သွင်းယူပြီး မှတ်တမ်း',
                      value: allCases.length.toString(),
                      icon: Icons.folder_copy_outlined,
                      accentColor: p.infoFg,
                      accentBg: p.infoBg,
                    ),
                    _KpiTile(
                      width: cardWidth,
                      label: 'ကွဲလွဲချက် စစ်ဆေးရန်',
                      value: flaggedCount.toString(),
                      icon: Icons.flag_outlined,
                      accentColor: p.flaggedFg,
                      accentBg: p.flaggedBg,
                    ),
                    _KpiTile(
                      width: cardWidth,
                      label: 'သိမ်းထားသော မူကြမ်း',
                      value: draftCount.toString(),
                      icon: Icons.edit_note_outlined,
                      accentColor: p.pendingFg,
                      accentBg: p.pendingBg,
                    ),
                    _KpiTile(
                      width: cardWidth,
                      label: 'အရာရှိထံ တင်ပြပြီး',
                      value: submittedCount.toString(),
                      icon: Icons.send_outlined,
                      accentColor: p.verifiedFg,
                      accentBg: p.verifiedBg,
                    ),
                  ],
                );
              },
            );
          },
        ),
        const SizedBox(height: 20),

        // Quick Action Grid (4 Large Elder-Friendly Buttons)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'အမြန်လုပ်ဆောင်ရန် (Quick Actions)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 700 ? 2 : 1;
                    final spacing = 12.0;
                    final width =
                        (constraints.maxWidth - spacing * (cols - 1)) / cols;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        _QuickActionTile(
                          width: width,
                          icon: Icons.document_scanner_outlined,
                          title: 'စာရွက်စာတမ်း အမြန်စကင်ဖတ်ရန်',
                          subtitle: 'OpenCV + AI OCR စာဖတ်ခြင်း',
                          onTap: () => controller.navigateToPanel(2),
                        ),
                        _QuickActionTile(
                          width: width,
                          icon: Icons.note_add_outlined,
                          title: 'ပုံစံ ၆၆/၆ အသစ်သွင်းရန်',
                          subtitle: 'နိုင်-၄ / အိမ်ထောင်စုစာရင်း / e-ID',
                          onTap: () => controller.navigateToPanel(3),
                        ),
                        _QuickActionTile(
                          width: width,
                          icon: Icons.chat_bubble_outline,
                          title: 'AI ဖြင့် ဆွေစဉ်မျိုးဆက် စစ်ရန်',
                          subtitle: 'မြန်မာ/အင်္ဂလိပ် စကားပြောရှာဖွေရေး',
                          onTap: () => controller.navigateToPanel(1),
                        ),
                        _QuickActionTile(
                          width: width,
                          icon: Icons.warning_amber_outlined,
                          title: 'ကွဲလွဲချက်များ ပြင်ဆင်ရန်',
                          subtitle: 'အရာရှိထံ မတင်ပြမီ ကြိုတင်စစ်ဆေးရန်',
                          onTap: () => controller.navigateToPanel(6),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Urgent Attention List (Top 4 flagged cases)
        ValueListenableBuilder<List<CitizenCase>>(
          valueListenable: controller.cases,
          builder: (context, allCases, _) {
            final urgent = allCases
                .where((c) => c.status == CaseStatus.flagged)
                .take(4)
                .toList();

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
                            'ဦးစားပေး စစ်ဆေးရန် လိုအပ်သည့် မှတ်တမ်းများ',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => controller.navigateToPanel(6),
                          child: const Text('အားလုံးကြည့်ရန်'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (urgent.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'ကွဲလွဲချက်ရှိသော မှတ်တမ်း မရှိပါ။',
                          style: TextStyle(color: p.textSecondary),
                        ),
                      )
                    else
                      ...urgent.map(
                        (c) => Container(
                          key: ValueKey('urgent-${c.caseId}'),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.subtleSurface,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: p.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    c.caseId,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                  ),
                                  StatusBadge(status: c.status),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${c.applicantNameMm} • ${c.applicantNameEn}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                c.aiSummary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: p.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      controller.openCaseInPrecheck(c.caseId),
                                  icon: const Icon(
                                    Icons.edit_document,
                                    size: 16,
                                  ),
                                  label: const Text('အသေးစိတ်စစ်ရန်'),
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
          },
        ),
        const SizedBox(height: 20),

        // Recent Clerk Activity Log
        ValueListenableBuilder(
          valueListenable: controller.activityLog,
          builder: (context, logs, _) {
            final recent = logs.take(4).toList();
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
                            'လတ်တလော ဆောင်ရွက်မှု မှတ်တမ်း',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => controller.navigateToPanel(7),
                          child: const Text('မှတ်တမ်းချုပ်'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...recent.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: p.goldSoftBg,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: p.goldAccent),
                              ),
                              child: Text(
                                e.category,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    e.detail,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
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
          },
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.accentBg,
  });

  final double width;
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final Color accentBg;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: accentColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.3,
                        color: p.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.width,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final double width;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      width: width,
      child: Material(
        color: p.subtleSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: p.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.goldSoftBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: p.goldAccent),
                  ),
                  child: Icon(icon, color: cs.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: p.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
