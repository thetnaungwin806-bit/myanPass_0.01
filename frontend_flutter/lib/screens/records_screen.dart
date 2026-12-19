import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../models/clerk_models.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

enum _RecordFilter { all, flagged, drafts, submitted }

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key, required this.controller});

  final ClerkAppController controller;

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final TextEditingController _search = TextEditingController();
  final ValueNotifier<String> _query = ValueNotifier('');
  final ValueNotifier<_RecordFilter> _filter =
      ValueNotifier(_RecordFilter.all);
  final ValueNotifier<CitizenCase?> _selectedDesktopCase = ValueNotifier(null);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _query.dispose();
    _filter.dispose();
    _selectedDesktopCase.dispose();
    super.dispose();
  }

  void _onSearch(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      _query.value = val.trim().toLowerCase();
    });
  }

  void _openRecord(CitizenCase c, bool isDesktop) {
    if (isDesktop) {
      _selectedDesktopCase.value = c;
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _DetailContent(
            citizenCase: c,
            controller: widget.controller,
            onClose: () => Navigator.pop(ctx),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: TextField(
                            controller: _search,
                            onChanged: _onSearch,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.search, size: 18),
                              hintText: 'အမည်၊ NRC၊ အိမ်ထောင်စု...',
                              isDense: true,
                            ),
                          ),
                        ),
                        ValueListenableBuilder<_RecordFilter>(
                          valueListenable: _filter,
                          builder: (context, f, _) {
                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final item in const [
                                    (_RecordFilter.all, 'အားလုံး'),
                                    (_RecordFilter.flagged, 'ကွဲလွဲချက်ရှိ'),
                                    (_RecordFilter.drafts, 'မူကြမ်း'),
                                    (_RecordFilter.submitted, 'တင်ပြပြီး'),
                                  ])
                                    Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: ChoiceChip(
                                        label: Text(item.$2),
                                        selected: f == item.$1,
                                        onSelected: (_) =>
                                            _filter.value = item.$1,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: ListenableBuilder(
                        listenable: Listenable.merge([
                          widget.controller.cases,
                          widget.controller.drafts,
                          _query,
                          _filter,
                        ]),
                        builder: (context, _) {
                          final q = _query.value;
                          final f = _filter.value;

                          if (f == _RecordFilter.drafts) {
                            final draftList = widget.controller.drafts.value
                                .where((d) {
                              if (q.isEmpty) return true;
                              return '${d.nameMm} ${d.nrc} ${d.householdSerial}'
                                  .toLowerCase()
                                  .contains(q);
                            }).toList();
                            return _buildDraftsList(draftList);
                          }

                          final list =
                              widget.controller.cases.value.where((c) {
                            if (f == _RecordFilter.flagged &&
                                c.status != CaseStatus.flagged) {
                              return false;
                            }
                            if (f == _RecordFilter.submitted &&
                                c.status != CaseStatus.submittedToOfficer) {
                              return false;
                            }
                            if (q.isEmpty) return true;
                            final hay = [
                              c.caseId,
                              c.applicantNameMm,
                              c.applicantNameEn,
                              ...c.extractedFields.map((e) => e.value),
                            ].join(' ').toLowerCase();
                            return hay.contains(q);
                          }).toList();

                          if (list.isEmpty) {
                            return Center(
                              child: Text(
                                'မှတ်တမ်း မရှိပါ',
                                style: TextStyle(color: p.textSecondary),
                              ),
                            );
                          }

                          return ListView.separated(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: list.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final c = list[index];
                              final nrc = c.fieldValue('nrc', fallback: '-');
                              final hh =
                                  c.fieldValue('household', fallback: '-');
                              return InkWell(
                                key: ValueKey('rec-${c.caseId}'),
                                onTap: () => _openRecord(c, isDesktop),
                                child: SizedBox(
                                  height: 56,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          c.applicantNameMm,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      if (constraints.maxWidth >= 600) ...[
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            nrc,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              color: p.textSecondary,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            hh,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              color: p.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(width: 8),
                                      StatusBadge(status: c.status),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isDesktop)
              ValueListenableBuilder<CitizenCase?>(
                valueListenable: _selectedDesktopCase,
                builder: (context, sel, _) {
                  if (sel == null) return const SizedBox.shrink();
                  return Container(
                    width: 340,
                    height: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: p.sidebarBg,
                      border: Border(left: BorderSide(color: p.border)),
                    ),
                    child: SingleChildScrollView(
                      child: _DetailContent(
                        citizenCase: sel,
                        controller: widget.controller,
                        onClose: () => _selectedDesktopCase.value = null,
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildDraftsList(List<ClerkDraft> list) {
    final p = context.palette;
    if (list.isEmpty) {
      return Center(
        child: Text(
          'မူကြမ်း မရှိပါ',
          style: TextStyle(color: p.textSecondary),
        ),
      );
    }
    return ListView.separated(
      itemCount: list.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final d = list[index];
        return SizedBox(
          height: 56,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${d.nameMm} · ${d.nrc}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14.5),
                ),
              ),
              TextButton(
                onPressed: () => widget.controller.openDraftForEdit(d),
                child: const Text('Edit'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.citizenCase,
    required this.controller,
    required this.onClose,
  });

  final CitizenCase citizenCase;
  final ClerkAppController controller;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final nrc = citizenCase.fieldValue('nrc', fallback: '-');
    final hh = citizenCase.fieldValue('household', fallback: 'HH-DEMO-1001');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                citizenCase.applicantNameMm,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close, size: 18),
            ),
          ],
        ),
        Text(
          citizenCase.applicantNameEn,
          style: TextStyle(fontSize: 13.5, color: p.textSecondary),
        ),
        const SizedBox(height: 10),
        StatusBadge(status: citizenCase.status),
        const Divider(height: 24),
        ...citizenCase.extractedFields.map(
          (f) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  f.label,
                  style: TextStyle(fontSize: 12, color: p.textSecondary),
                ),
                Text(
                  f.value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: f.isMismatch ? p.dangerFg : p.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () {
                onClose();
                controller.openInGraph(hh);
              },
              child: const Text('Graph ကြည့်ရန်'),
            ),
            FilledButton(
              onPressed: () {
                onClose();
                controller.openInCrossCheck(nrc == '-' ? hh : nrc);
              },
              child: const Text('Cross-Check'),
            ),
          ],
        ),
      ],
    );
  }
}
