import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../models/clerk_models.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

/// Panel 8: မူကြမ်းနှင့် အရာရှိထံ တင်ပြမှု (Drafts, Officer Handoff & Daily Log).
class HandoffLogScreen extends StatelessWidget {
  const HandoffLogScreen({
    super.key,
    required this.controller,
  });

  final ClerkAppController controller;

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _copyDailySummary(
    BuildContext context,
    List<ClerkActivityEntry> logs,
    List<CitizenCase> allCases,
    int draftCount,
  ) async {
    final submitted = allCases
        .where((c) => c.status == CaseStatus.submittedToOfficer)
        .length;
    final flagged = allCases.where((c) => c.status == CaseStatus.flagged).length;

    final buffer = StringBuffer()
      ..writeln('MyanPass စာရေးနေ့စဉ်အစီရင်ခံစာ (ကောင်တာ ၃)')
      ..writeln('စုစုပေါင်း မှတ်တမ်း: ${allCases.length}')
      ..writeln('အရာရှိထံ တင်ပြပြီး: $submitted')
      ..writeln('ကွဲလွဲချက် ကျန်ရှိ: $flagged')
      ..writeln('သိမ်းထားသော မူကြမ်း: $draftCount')
      ..writeln('--- ဆောင်ရွက်မှု မှတ်တမ်း ---');
    for (final e in logs) {
      buffer.writeln('[${_formatTime(e.timestamp)}] (${e.category}) ${e.title}');
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('နေ့စဉ်အစီရင်ခံစာကို Clipboard သို့ ကူးယူပြီးပါသည်။'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Text(
              'မူကြမ်းနှင့် အရာရှိထံ တင်ပြမှု (Drafts & Handoff)',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'မူကြမ်းများ (Drafts)'),
              Tab(text: 'အရာရှိထံ တင်ပြပြီး (Submitted)'),
              Tab(text: 'နေ့စဉ် မှတ်တမ်းချုပ် (Daily Log)'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _DraftsTab(controller: controller),
                _SubmittedTab(controller: controller),
                _DailyLogTab(
                  controller: controller,
                  onCopy: _copyDailySummary,
                  formatTime: _formatTime,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DraftsTab extends StatelessWidget {
  const _DraftsTab({required this.controller});

  final ClerkAppController controller;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ValueListenableBuilder<List<ClerkDraft>>(
      valueListenable: controller.drafts,
      builder: (context, drafts, _) {
        if (drafts.isEmpty) {
          return Center(
            child: Text(
              'သိမ်းထားသော မူကြမ်း မရှိသေးပါ။',
              style: TextStyle(color: p.textSecondary),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: drafts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final d = drafts[index];
            return Card(
              key: ValueKey('draft-${d.id}'),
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
                        Text(
                          d.id,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        Chip(
                          label: Text(d.documentType.shortLabel),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(d.source),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      d.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (d.note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        d.note,
                        style: TextStyle(fontSize: 13.5, color: p.textSecondary),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => controller.editDraftInIntake(d),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('ပြန်ဖွင့်ပြင်ဆင်မည် (Edit)'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => controller.deleteDraft(d.id),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: p.flaggedFg,
                          ),
                          icon: const Icon(Icons.delete_outline, size: 16),
                          label: const Text('ဖျက်မည် (Delete)'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SubmittedTab extends StatelessWidget {
  const _SubmittedTab({required this.controller});

  final ClerkAppController controller;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ValueListenableBuilder<List<CitizenCase>>(
      valueListenable: controller.cases,
      builder: (context, allCases, _) {
        final handoffs = allCases
            .where(
              (c) =>
                  c.status == CaseStatus.submittedToOfficer ||
                  c.status == CaseStatus.returnedForEdit ||
                  c.status == CaseStatus.verified,
            )
            .toList();

        if (handoffs.isEmpty) {
          return Center(
            child: Text(
              'အရာရှိထံ တင်ပြထားသော မှတ်တမ်း မရှိသေးပါ။',
              style: TextStyle(color: p.textSecondary),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: handoffs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, idx) {
            final c = handoffs[idx];
            return Card(
              key: ValueKey('sub-${c.caseId}'),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${c.caseId} • ${c.applicantNameMm}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        StatusBadge(status: c.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      c.aiSummary,
                      style: TextStyle(fontSize: 13.5, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _DailyLogTab extends StatelessWidget {
  const _DailyLogTab({
    required this.controller,
    required this.onCopy,
    required this.formatTime,
  });

  final ClerkAppController controller;
  final Future<void> Function(
    BuildContext context,
    List<ClerkActivityEntry> logs,
    List<CitizenCase> allCases,
    int draftCount,
  ) onCopy;
  final String Function(DateTime) formatTime;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.activityLog,
        controller.cases,
        controller.drafts,
      ]),
      builder: (context, _) {
        final logs = controller.activityLog.value;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () => onCopy(
                  context,
                  logs,
                  controller.cases.value,
                  controller.drafts.value.length,
                ),
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('နေ့စဉ်အစီရင်ခံစာ ကူးယူမည်'),
              ),
            ),
            const SizedBox(height: 12),
            ...logs.map(
              (e) => Card(
                key: ValueKey('log-${e.id}'),
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatTime(e.timestamp),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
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
                                fontWeight: FontWeight.w700,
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
            ),
          ],
        );
      },
    );
  }
}
