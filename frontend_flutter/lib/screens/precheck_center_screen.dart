import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

/// Panel 7: ကွဲလွဲချက် စစ်ဆေးရန် (Clerk Pre-Check & Exception Preparation).
/// Contains NO officer Approve/Reject buttons — only inline correction,
/// re-run AI check, verification note, and handoff to Approving Officer.
class PreCheckCenterScreen extends StatefulWidget {
  const PreCheckCenterScreen({
    super.key,
    required this.controller,
  });

  final ClerkAppController controller;

  @override
  State<PreCheckCenterScreen> createState() => _PreCheckCenterScreenState();
}

class _PreCheckCenterScreenState extends State<PreCheckCenterScreen> {
  String _filter = 'all';
  String? _selectedId;
  final TextEditingController _noteCtrl = TextEditingController();
  final Map<int, TextEditingController> _fieldCtrls = {};
  bool _isWorking = false;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.controller.activePrecheckCaseId.value;
    widget.controller.activePrecheckCaseId.addListener(_onExternalCase);
  }

  void _onExternalCase() {
    final ext = widget.controller.activePrecheckCaseId.value;
    if (ext != null && ext != _selectedId) {
      setState(() {
        _selectedId = ext;
        _disposeFieldCtrls();
      });
    }
  }

  void _disposeFieldCtrls() {
    for (final c in _fieldCtrls.values) {
      c.dispose();
    }
    _fieldCtrls.clear();
  }

  @override
  void dispose() {
    widget.controller.activePrecheckCaseId.removeListener(_onExternalCase);
    _noteCtrl.dispose();
    _disposeFieldCtrls();
    super.dispose();
  }

  bool _matchesFilter(CitizenCase c) {
    if (_filter == 'all') return true;
    final hay = [
      c.aiSummary,
      ...c.extractedFields.map((f) => '${f.label} ${f.mismatchNote ?? ''}'),
    ].join(' ').toLowerCase();
    return switch (_filter) {
      'mismatch' => c.extractedFields.any((f) => f.isMismatch),
      'spelling' => hay.contains('spelling') || hay.contains('စာလုံးပေါင်း'),
      'duplicate' => hay.contains('duplicate') || hay.contains('ထပ်'),
      'rare' => hay.contains('age gap') ||
          hay.contains('fraud') ||
          hay.contains('collision') ||
          hay.contains('conflict'),
      _ => true,
    };
  }

  TextEditingController _ctrlForField(int index, String value) {
    return _fieldCtrls.putIfAbsent(
      index,
      () => TextEditingController(text: value),
    );
  }

  Future<void> _rerunAiCheck(CitizenCase c) async {
    setState(() => _isWorking = true);
    final updatedFields = <ExtractedField>[];
    for (var i = 0; i < c.extractedFields.length; i++) {
      final f = c.extractedFields[i];
      final edited = _fieldCtrls[i]?.text.trim() ?? f.value;
      final changed = edited != f.value;
      updatedFields.add(
        f.copyWith(
          value: edited,
          isMismatch: changed ? false : f.isMismatch,
          mismatchNote: changed ? null : f.mismatchNote,
        ),
      );
    }

    await widget.controller.updateCaseFieldsAndRecheck(
      caseId: c.caseId,
      updatedFields: updatedFields,
      note: _noteCtrl.text,
    );
    if (!mounted) return;
    setState(() => _isWorking = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ပြင်ဆင်ချက်များဖြင့် AI ပြန်လည်စစ်ဆေးပြီးပါသည်။'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submitToOfficer(CitizenCase c) async {
    setState(() => _isWorking = true);
    await widget.controller.submitCaseToOfficer(
      c.caseId,
      clerkNote: _noteCtrl.text,
    );
    if (!mounted) return;
    _noteCtrl.clear();
    setState(() => _isWorking = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${c.caseId} ကို အရာရှိထံ တင်ပြရန် ပို့ဆောင်ပြီးပါသည်။',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ValueListenableBuilder<List<CitizenCase>>(
      valueListenable: widget.controller.cases,
      builder: (context, allCases, _) {
        final filtered = allCases.where(_matchesFilter).toList();
        final active = filtered.isEmpty
            ? (allCases.isNotEmpty ? allCases.first : null)
            : filtered.firstWhere(
                (c) => c.caseId == _selectedId,
                orElse: () => filtered.first,
              );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header + Filters
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ကွဲလွဲချက် စစ်ဆေးရန် (Pre-Check & Anomalies)',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final item in const [
                          ('all', 'အားလုံး (All)'),
                          ('mismatch', 'မကိုက်ညီမှု (Mismatch)'),
                          ('spelling', 'စာလုံးပေါင်းမှား (Spelling)'),
                          ('duplicate', 'မှတ်ပုံတင်ထပ် (Duplicate)'),
                          ('rare', 'မသင်္ကာဖွယ် (Anomaly)'),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(item.$2),
                              selected: _filter == item.$1,
                              onSelected: (_) {
                                setState(() {
                                  _filter = item.$1;
                                  _disposeFieldCtrls();
                                });
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Case Picker Strip
            if (filtered.isNotEmpty)
              SizedBox(
                height: 46,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final c = filtered[idx];
                    final isSel = active?.caseId == c.caseId;
                    return ChoiceChip(
                      label: Text('${c.caseId} (${c.documentType.shortLabel})'),
                      selected: isSel,
                      onSelected: (_) {
                        setState(() {
                          _selectedId = c.caseId;
                          _disposeFieldCtrls();
                        });
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 10),

            // Inspector Body
            Expanded(
              child: active == null
                  ? Center(
                      child: Text(
                        'စစ်ဆေးရန် မှတ်တမ်း မရှိပါ။',
                        style: TextStyle(color: p.textSecondary),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 820;
                        if (isWide) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: ListView(
                                    children: [
                                      _buildDocumentCard(context, active),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  flex: 6,
                                  child: ListView(
                                    children: [
                                      _buildComparisonCard(context, active),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return DefaultTabController(
                          length: 2,
                          child: Column(
                            children: [
                              const TabBar(
                                tabs: [
                                  Tab(text: 'စာရွက်စာတမ်း'),
                                  Tab(text: 'ပြင်ဆင်မှု & တင်ပြမှု'),
                                ],
                              ),
                              Expanded(
                                child: TabBarView(
                                  children: [
                                    ListView(
                                      padding: const EdgeInsets.all(16),
                                      children: [
                                        _buildDocumentCard(context, active),
                                      ],
                                    ),
                                    ListView(
                                      padding: const EdgeInsets.all(16),
                                      children: [
                                        _buildComparisonCard(context, active),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDocumentCard(BuildContext context, CitizenCase c) {
    final p = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                StatusBadge(status: c.status),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.subtleSurface,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: p.border),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.badge_outlined,
                    size: 42,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    c.applicantNameMm,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    c.applicantNameEn,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: p.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  Chip(label: Text(c.documentType.displayName)),
                  const SizedBox(height: 6),
                  Text(
                    'DEMO FIXTURE — NO REAL PII',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: p.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'AI အကျဉ်းချုပ် (1-Degree / 2-Degree Summary)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              c.aiSummary,
              style: TextStyle(fontSize: 13.5, color: p.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonCard(BuildContext context, CitizenCase c) {
    final p = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'အချက်အလက် ပြင်ဆင်မှုနှင့် အရာရှိထံ တင်ပြရန်',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'စာလုံးပေါင်းအမှားများကို တိုက်ရိုက်ပြင်ဆင်ပြီး "ပြန်လည်စစ်ဆေးမည်" ကို နှိပ်ပါ။',
              style: TextStyle(fontSize: 13, color: p.textSecondary),
            ),
            const SizedBox(height: 14),
            ...List.generate(c.extractedFields.length, (i) {
              final f = c.extractedFields[i];
              final ctrl = _ctrlForField(i, f.value);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: f.isMismatch ? p.flaggedBg : p.subtleSurface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: f.isMismatch ? p.flaggedBorder : p.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            f.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: f.isMismatch ? p.flaggedFg : p.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          '${(f.confidence * 100).round()}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: f.isMismatch ? p.flaggedFg : p.verifiedFg,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: ctrl,
                      decoration: const InputDecoration(isDense: true),
                    ),
                    if (f.isMismatch && f.mismatchNote != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        f.mismatchNote!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: p.flaggedFg,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'စာရေး စိစစ်ချက် မှတ်ချက် (Clerk Note for Officer)',
                hintText: 'အရာရှိထံ ရှင်းလင်းချက် ရေးသားနိုင်ပါသည်...',
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: _isWorking ? null : () => _rerunAiCheck(c),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('ပြန်လည်စစ်ဆေးမည် / Re-run AI'),
                ),
                FilledButton.icon(
                  onPressed: _isWorking ? null : () => _submitToOfficer(c),
                  icon: const Icon(Icons.send_outlined, size: 18),
                  label: const Text('အရာရှိထံ တင်ပြရန် ပို့မည်'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
