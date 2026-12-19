import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';

class CrossCheckScreen extends StatefulWidget {
  const CrossCheckScreen({super.key, required this.controller});

  final ClerkAppController controller;

  @override
  State<CrossCheckScreen> createState() => _CrossCheckScreenState();
}

class _CrossCheckScreenState extends State<CrossCheckScreen> {
  final TextEditingController _targetCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();
  final ValueNotifier<int> _degree = ValueNotifier(1);
  final ValueNotifier<bool> _loading = ValueNotifier(false);
  final ValueNotifier<CrossCheckResponse?> _result = ValueNotifier(null);
  final ValueNotifier<String?> _sentMsg = ValueNotifier(null);
  final Set<int> _fixedIndexes = {};

  @override
  void initState() {
    super.initState();
    _targetCtrl.text = widget.controller.crossCheckTarget.value;
    widget.controller.crossCheckTarget.addListener(_onExternal);
    _runCheck();
  }

  void _onExternal() {
    _targetCtrl.text = widget.controller.crossCheckTarget.value;
    _runCheck();
  }

  @override
  void dispose() {
    widget.controller.crossCheckTarget.removeListener(_onExternal);
    _targetCtrl.dispose();
    _noteCtrl.dispose();
    _degree.dispose();
    _loading.dispose();
    _result.dispose();
    _sentMsg.dispose();
    super.dispose();
  }

  Future<void> _runCheck() async {
    _loading.value = true;
    _sentMsg.value = null;
    _fixedIndexes.clear();
    final raw = _targetCtrl.text.trim();
    final isHh = raw.toUpperCase().startsWith('HH-');
    final res = await widget.controller.apiService.crossCheck(
      nrc: isHh ? null : (raw.isEmpty ? null : raw),
      householdSerial: isHh ? raw : 'HH-DEMO-1001',
      degree: _degree.value,
    );
    _result.value = res;
    _loading.value = false;
  }

  Future<void> _sendToOfficer() async {
    final cases = widget.controller.cases.value;
    if (cases.isEmpty) return;
    await widget.controller.sendToOfficer(
      cases.first.caseId,
      note: _noteCtrl.text,
    );
    _noteCtrl.clear();
    _sentMsg.value = 'အရာရှိထံ ပို့ဆောင်ပြီးပါသည်။';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Input Bar
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: TextField(
                        controller: _targetCtrl,
                        decoration: const InputDecoration(
                          hintText: 'NRC သို့မဟုတ် အိမ်ထောင်စုအမှတ်',
                          isDense: true,
                        ),
                      ),
                    ),
                    ValueListenableBuilder<int>(
                      valueListenable: _degree,
                      builder: (context, deg, _) {
                        return Wrap(
                          spacing: 6,
                          children: [
                            ChoiceChip(
                              label: const Text('1-Degree'),
                              selected: deg == 1,
                              onSelected: (_) => _degree.value = 1,
                            ),
                            ChoiceChip(
                              label: const Text('2-Degree'),
                              selected: deg == 2,
                              onSelected: (_) => _degree.value = 2,
                            ),
                          ],
                        );
                      },
                    ),
                    FilledButton(
                      onPressed: _runCheck,
                      child: const Text('စစ်ဆေးမည်'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Results
                ListenableBuilder(
                  listenable: Listenable.merge([_loading, _result, _sentMsg]),
                  builder: (context, _) {
                    if (_loading.value) {
                      return const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final res = _result.value;
                    if (res == null) return const SizedBox.shrink();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (res.flags.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    color: p.successFg,
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'ကွဲလွဲချက် မရှိပါ',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ...List.generate(res.flags.length, (i) {
                            final f = res.flags[i];
                            final isFixed = _fixedIndexes.contains(i);
                            final isSpell = f.category == 'spelling_error';

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          isFixed
                                              ? Icons.check_circle_outline
                                              : Icons.error_outline,
                                          size: 18,
                                          color: isFixed
                                              ? p.successFg
                                              : (isSpell
                                                  ? p.warningFg
                                                  : p.dangerFg),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            isFixed
                                                ? '${f.title} (ပြင်ဆင်ပြီး)'
                                                : f.title,
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        if (!isFixed)
                                          TextButton(
                                            onPressed: () {
                                              setState(() => _fixedIndexes.add(i));
                                            },
                                            child: const Text('ပြင်ဆင်မည်'),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${f.personName} · ${f.personNrc}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: isFixed
                                            ? p.successBg
                                            : (isSpell
                                                ? p.warningBg
                                                : p.dangerBg),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        f.detail,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _noteCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            hintText: 'မှတ်ချက် (optional)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            FilledButton(
                              onPressed: _sendToOfficer,
                              child: const Text('အရာရှိထံ ပို့မည်'),
                            ),
                            if (_sentMsg.value != null)
                              Text(
                                _sentMsg.value!,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: p.successFg,
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
