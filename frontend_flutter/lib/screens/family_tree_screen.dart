import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/hierarchy_models.dart';
import '../theme/app_theme.dart';
import '../widgets/cross_check_card.dart';
import '../widgets/hierarchy_diagram_card.dart';

/// Panel 6: အိမ်ထောင်စု ဆက်နွှယ်မှု (Interactive Dynamic Hierarchy Explorer).
class FamilyTreeScreen extends StatefulWidget {
  const FamilyTreeScreen({
    super.key,
    required this.controller,
  });

  final ClerkAppController controller;

  @override
  State<FamilyTreeScreen> createState() => _FamilyTreeScreenState();
}

class _FamilyTreeScreenState extends State<FamilyTreeScreen> {
  final TextEditingController _targetCtrl = TextEditingController();
  String _dimension = 'family';
  int _degree = 1;
  bool _loading = false;
  HierarchyResponse? _hierarchy;
  CrossCheckResponse? _crossCheck;

  @override
  void initState() {
    super.initState();
    _targetCtrl.text = widget.controller.activeHierarchyTarget.value;
    widget.controller.activeHierarchyTarget.addListener(_onExternalTarget);
    _fetchHierarchy();
  }

  void _onExternalTarget() {
    final next = widget.controller.activeHierarchyTarget.value;
    if (_targetCtrl.text != next) {
      _targetCtrl.text = next;
      _fetchHierarchy();
    }
  }

  @override
  void dispose() {
    widget.controller.activeHierarchyTarget.removeListener(_onExternalTarget);
    _targetCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchHierarchy() async {
    setState(() {
      _loading = true;
      _crossCheck = null;
    });
    final dimWord = switch (_dimension) {
      'profession' => 'profession hierarchy',
      'city' => 'city hierarchy',
      _ => 'relation hierarchy',
    };
    final prompt =
        'Show $_degree-degree $dimWord for ${_targetCtrl.text.trim().isEmpty ? "HH-DEMO-1001" : _targetCtrl.text.trim()}';
    final res = await widget.controller.apiService.nlHierarchy(prompt);
    if (!mounted) return;
    setState(() {
      _hierarchy = res;
      _loading = false;
    });
  }

  Future<void> _runCrossCheck() async {
    setState(() => _loading = true);
    final raw = _targetCtrl.text.trim();
    final isHh = raw.toUpperCase().startsWith('HH-');
    final cc = await widget.controller.apiService.crossCheck(
      nrc: isHh ? null : raw,
      householdSerial: isHh ? raw : 'HH-DEMO-1001',
      degree: _degree,
    );
    if (!mounted) return;
    setState(() {
      _crossCheck = cc;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'အိမ်ထောင်စု ဆက်နွှယ်မှု (Hierarchy Explorer)',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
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
                        controller: _targetCtrl,
                        decoration: const InputDecoration(
                          labelText: 'NRC သို့မဟုတ် အိမ်ထောင်စုအမှတ်စဉ်',
                          hintText: 'HH-DEMO-1001 / 12/MRK(N)123456',
                          isDense: true,
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _loading ? null : _fetchHierarchy,
                      icon: const Icon(Icons.account_tree_outlined, size: 18),
                      label: const Text('ဇယားဆွဲပြမည်'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _loading ? null : _runCrossCheck,
                      icon: const Icon(Icons.fact_check_outlined, size: 18),
                      label: const Text('ဤအိမ်ထောင်စုကို ကွဲလွဲချက်စစ်မည်'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'အမျိုးအစား:',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: p.textSecondary,
                      ),
                    ),
                    ChoiceChip(
                      label: const Text('ဆွေစဉ်မျိုးဆက် (Family)'),
                      selected: _dimension == 'family',
                      onSelected: (_) {
                        setState(() => _dimension = 'family');
                        _fetchHierarchy();
                      },
                    ),
                    ChoiceChip(
                      label: const Text('အလုပ်အကိုင် (Profession)'),
                      selected: _dimension == 'profession',
                      onSelected: (_) {
                        setState(() => _dimension = 'profession');
                        _fetchHierarchy();
                      },
                    ),
                    ChoiceChip(
                      label: const Text('နေရပ်မြို့ (City / Origin)'),
                      selected: _dimension == 'city',
                      onSelected: (_) {
                        setState(() => _dimension = 'city');
                        _fetchHierarchy();
                      },
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'အဆင့်:',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: p.textSecondary,
                      ),
                    ),
                    ChoiceChip(
                      label: const Text('1-Degree (၁-ဆင့်)'),
                      selected: _degree == 1,
                      onSelected: (_) {
                        setState(() => _degree = 1);
                        _fetchHierarchy();
                      },
                    ),
                    ChoiceChip(
                      label: const Text('2-Degree (၂-ဆင့်)'),
                      selected: _degree == 2,
                      onSelected: (_) {
                        setState(() => _degree = 2);
                        _fetchHierarchy();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          if (_hierarchy != null) HierarchyDiagramCard(response: _hierarchy!),
          if (_crossCheck != null) ...[
            const SizedBox(height: 16),
            CrossCheckCard(response: _crossCheck!),
          ],
        ],
      ],
    );
  }
}
