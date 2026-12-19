import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

/// Panel 5: ပြည်သူ့မှတ်တမ်း ရှာဖွေရန် (Debounced Citizen Directory).
class CitizenDirectoryScreen extends StatefulWidget {
  const CitizenDirectoryScreen({
    super.key,
    required this.controller,
  });

  final ClerkAppController controller;

  @override
  State<CitizenDirectoryScreen> createState() => _CitizenDirectoryScreenState();
}

class _CitizenDirectoryScreenState extends State<CitizenDirectoryScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ValueNotifier<String> _debouncedQuery = ValueNotifier('');
  final ValueNotifier<DocumentType?> _docFilter = ValueNotifier(null);
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    _debouncedQuery.dispose();
    _docFilter.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      _debouncedQuery.value = value.trim().toLowerCase();
    });
  }

  void _showCitizenProfile(CitizenCase c) {
    final p = context.palette;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Expanded(
              child: Text(
                c.applicantNameMm,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(ctx),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  c.applicantNameEn,
                  style: TextStyle(fontSize: 14, color: p.textSecondary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(label: Text(c.caseId)),
                    Chip(label: Text(c.documentType.shortLabel)),
                    StatusBadge(status: c.status),
                  ],
                ),
                const Divider(height: 20),
                ...c.extractedFields.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 140,
                          child: Text(
                            f.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            f.value,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: f.isMismatch ? p.flaggedFg : p.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (c.familyMembers.isNotEmpty) ...[
                  const Divider(height: 20),
                  Text(
                    'ဆက်နွှယ်သူ မိသားစုဝင်များ',
                    style: Theme.of(ctx).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  ...c.familyMembers.map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• ${m.relationship}: ${m.nameMm} (${m.nrc})',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              final target = c.fieldValue(
                'household',
                fallback: c.fieldValue('nrc', fallback: 'HH-DEMO-1001'),
              );
              widget.controller.openTargetInHierarchy(target);
            },
            icon: const Icon(Icons.account_tree_outlined, size: 16),
            label: const Text('ဆွေစဉ်မျိုးဆက်ကြည့်ရန်'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              widget.controller.openCaseInPrecheck(c.caseId);
            },
            icon: const Icon(Icons.fact_check_outlined, size: 16),
            label: const Text('တိုက်ဆိုင်စစ်ဆေးရန်'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ပြည်သူ့မှတ်တမ်း ရှာဖွေရန် (Citizen Directory)',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: _onSearchChanged,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'အမည်၊ NRC၊ အိမ်ထောင်စုအမှတ်စဉ် ရှာရန်...',
                        isDense: true,
                      ),
                    ),
                  ),
                  ValueListenableBuilder<DocumentType?>(
                    valueListenable: _docFilter,
                    builder: (context, selected, _) {
                      return Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            label: const Text('အားလုံး'),
                            selected: selected == null,
                            onSelected: (_) => _docFilter.value = null,
                          ),
                          ...DocumentType.values.map(
                            (dt) => ChoiceChip(
                              label: Text(dt.shortLabel),
                              selected: selected == dt,
                              onSelected: (_) => _docFilter.value = dt,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([
                widget.controller.cases,
                _debouncedQuery,
                _docFilter,
              ]),
              builder: (context, _) {
                final q = _debouncedQuery.value;
                final dt = _docFilter.value;
                final filtered = widget.controller.cases.value.where((c) {
                  if (dt != null && c.documentType != dt) return false;
                  if (q.isEmpty) return true;
                  final hay = [
                    c.caseId,
                    c.applicantNameMm,
                    c.applicantNameEn,
                    ...c.extractedFields.map((f) => f.value),
                  ].join(' ').toLowerCase();
                  return hay.contains(q);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      'ရှာဖွေမှုနှင့် ကိုက်ညီသော မှတ်တမ်း မတွေ့ပါ။',
                      style: TextStyle(color: p.textSecondary),
                    ),
                  );
                }

                return Card(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 16),
                    itemBuilder: (context, index) {
                      final c = filtered[index];
                      final nrc = c.fieldValue('nrc', fallback: '-');
                      return InkWell(
                        key: ValueKey('dir-${c.caseId}'),
                        borderRadius: BorderRadius.circular(6),
                        onTap: () => _showCitizenProfile(c),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SizedBox(
                                width: 280,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.applicantNameMm,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${c.applicantNameEn} • $nrc',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Chip(
                                label: Text(c.documentType.shortLabel),
                                visualDensity: VisualDensity.compact,
                              ),
                              StatusBadge(status: c.status),
                              TextButton.icon(
                                onPressed: () => _showCitizenProfile(c),
                                icon: const Icon(Icons.visibility_outlined,
                                    size: 16),
                                label: const Text('ကြည့်ရှုမည်'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
