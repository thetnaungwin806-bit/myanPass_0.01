import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../models/clerk_models.dart';
import '../theme/app_theme.dart';

/// Panel 4: မှတ်တမ်းအသစ်သွင်းရန် (Structured Intake & Forms with 4 sub-tabs).
class DataEntryScreen extends StatefulWidget {
  const DataEntryScreen({
    super.key,
    required this.controller,
  });

  final ClerkAppController controller;

  @override
  State<DataEntryScreen> createState() => _DataEntryScreenState();
}

class _DataEntryScreenState extends State<DataEntryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _formKey = GlobalKey<FormState>();

  final _nameMmCtrl = TextEditingController();
  final _nameEnCtrl = TextEditingController();
  final _fatherCtrl = TextEditingController();
  final _motherCtrl = TextEditingController();
  final _nrcCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _townshipCtrl = TextEditingController();
  final _professionCtrl = TextEditingController();
  final _originCityCtrl = TextEditingController();
  final _currentCityCtrl = TextEditingController();
  final _hhSerialCtrl = TextEditingController();
  final _eIdCtrl = TextEditingController();

  bool _isSaving = false;
  String? _statusBanner;
  bool _bannerIsWarning = false;

  static const List<DocumentType> _tabDocTypes = [
    DocumentType.nrc,
    DocumentType.householdList,
    DocumentType.householdList,
    DocumentType.eIdCard,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    widget.controller.pendingIntakePrefill.addListener(_applyScanPrefill);
    widget.controller.editingDraft.addListener(_applyDraftPrefill);
    _applyScanPrefill();
    _applyDraftPrefill();
  }

  void _applyScanPrefill() {
    final data = widget.controller.pendingIntakePrefill.value;
    if (data == null) return;
    _nameMmCtrl.text = data.nameMm;
    _nameEnCtrl.text = data.nameEn;
    _fatherCtrl.text = data.fatherNameMm;
    _motherCtrl.text = data.motherNameMm;
    _nrcCtrl.text = data.nrc;
    _dobCtrl.text = data.dob;
    _townshipCtrl.text = data.township;
    _professionCtrl.text = data.profession;
    _originCityCtrl.text = data.originCity;
    _currentCityCtrl.text = data.currentCity;
    _hhSerialCtrl.text = data.householdSerial;
    _eIdCtrl.text = data.eIdUid;
    widget.controller.pendingIntakePrefill.value = null;
  }

  void _applyDraftPrefill() {
    final d = widget.controller.editingDraft.value;
    if (d == null) return;
    _nameMmCtrl.text = d.nameMm;
    _nameEnCtrl.text = d.nameEn;
    _fatherCtrl.text = d.fatherNameMm;
    _motherCtrl.text = d.motherNameMm;
    _nrcCtrl.text = d.nrc;
    _dobCtrl.text = d.dob;
    _townshipCtrl.text = d.township;
    _professionCtrl.text = d.profession;
    _originCityCtrl.text = d.originCity;
    _currentCityCtrl.text = d.currentCity;
    _hhSerialCtrl.text = d.householdSerial;
    _eIdCtrl.text = d.eIdUid;
    widget.controller.editingDraft.value = null;
  }

  @override
  void dispose() {
    widget.controller.pendingIntakePrefill.removeListener(_applyScanPrefill);
    widget.controller.editingDraft.removeListener(_applyDraftPrefill);
    _tabController.dispose();
    _nameMmCtrl.dispose();
    _nameEnCtrl.dispose();
    _fatherCtrl.dispose();
    _motherCtrl.dispose();
    _nrcCtrl.dispose();
    _dobCtrl.dispose();
    _townshipCtrl.dispose();
    _professionCtrl.dispose();
    _originCityCtrl.dispose();
    _currentCityCtrl.dispose();
    _hhSerialCtrl.dispose();
    _eIdCtrl.dispose();
    super.dispose();
  }

  void _clearAll() {
    _nameMmCtrl.clear();
    _nameEnCtrl.clear();
    _fatherCtrl.clear();
    _motherCtrl.clear();
    _nrcCtrl.clear();
    _dobCtrl.clear();
    _townshipCtrl.clear();
    _professionCtrl.clear();
    _originCityCtrl.clear();
    _currentCityCtrl.clear();
    _hhSerialCtrl.clear();
    _eIdCtrl.clear();
  }

  void _saveDraft() {
    final docType = _tabDocTypes[_tabController.index];
    final draft = ClerkDraft(
      id: 'DRF-${DateTime.now().millisecondsSinceEpoch % 100000}',
      title: _nameMmCtrl.text.trim().isEmpty
          ? 'မူကြမ်းအသစ် (${docType.shortLabel})'
          : '${_nameMmCtrl.text.trim()} (${docType.shortLabel})',
      documentType: docType,
      nameMm: _nameMmCtrl.text.trim(),
      nameEn: _nameEnCtrl.text.trim(),
      fatherNameMm: _fatherCtrl.text.trim(),
      motherNameMm: _motherCtrl.text.trim(),
      nrc: _nrcCtrl.text.trim(),
      dob: _dobCtrl.text.trim(),
      township: _townshipCtrl.text.trim(),
      profession: _professionCtrl.text.trim(),
      originCity: _originCityCtrl.text.trim(),
      currentCity: _currentCityCtrl.text.trim(),
      householdSerial: _hhSerialCtrl.text.trim(),
      eIdUid: _eIdCtrl.text.trim(),
      note: 'မှတ်တမ်းအသစ်သွင်းရန် ဖောင်မှ သိမ်းဆည်းထားသည်။',
      updatedAt: DateTime.now(),
    );
    widget.controller.saveDraft(draft);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('မူကြမ်းကို Panel 8 သို့ သိမ်းဆည်းပြီးပါသည်။'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _saveAndPrecheck() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _statusBanner = null;
    });

    final saved = await widget.controller.createRecord(
      applicantNameMm: _nameMmCtrl.text.trim(),
      applicantNameEn: _nameEnCtrl.text.trim().isEmpty
          ? _nameMmCtrl.text.trim()
          : _nameEnCtrl.text.trim(),
      fatherNameMm: _fatherCtrl.text.trim(),
      nrc: _nrcCtrl.text.trim(),
      dob: _dobCtrl.text.trim(),
      township: _townshipCtrl.text.trim(),
      documentType: _tabDocTypes[_tabController.index],
      householdSerial: _hhSerialCtrl.text.trim(),
      profession: _professionCtrl.text.trim().isEmpty
          ? 'Unspecified'
          : _professionCtrl.text.trim(),
      currentCity: _currentCityCtrl.text.trim(),
      originCity: _originCityCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _bannerIsWarning = saved.status == CaseStatus.flagged;
      _statusBanner = '${saved.caseId} — ${saved.aiSummary}';
    });
    _clearAll();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      children: [
        Container(
          color: Theme.of(context).colorScheme.surface,
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: const [
              Tab(text: 'နိုင်-၄ / မှတ်ပုံတင် (NRC)'),
              Tab(text: 'ပုံစံ ၆၆/၆ (Household)'),
              Tab(text: 'မွေး/သေ/ပြောင်းရွှေ့'),
              Tab(text: 'e-ID UID ချိတ်ဆက်မှု'),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'တရားဝင် မှတ်တမ်းသွင်းယူရန် ပုံစံ (Official Intake Form)',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'စမ်းသပ်နမူနာဒေတာများသာ ထည့်သွင်းပါ။ NRC ဥပမာ - 12/MRK(N)123456',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: p.textSecondary,
                              ),
                            ),
                            if (_statusBanner != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _bannerIsWarning
                                      ? p.flaggedBg
                                      : p.verifiedBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: _bannerIsWarning
                                        ? p.flaggedBorder
                                        : p.verifiedBorder,
                                  ),
                                ),
                                child: Text(
                                  _statusBanner!,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: _bannerIsWarning
                                        ? p.flaggedFg
                                        : p.verifiedFg,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final twoCol = constraints.maxWidth >= 600;
                                return Column(
                                  children: [
                                    _FormPair(
                                      twoColumn: twoCol,
                                      first: TextFormField(
                                        controller: _nameMmCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'အမည် (မြန်မာ) *',
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().isEmpty)
                                                ? 'ဖြည့်သွင်းရန် လိုအပ်ပါသည်'
                                                : null,
                                      ),
                                      second: TextFormField(
                                        controller: _nameEnCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'အမည် (အင်္ဂလိပ်)',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _FormPair(
                                      twoColumn: twoCol,
                                      first: TextFormField(
                                        controller: _fatherCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'အဘအမည် (မြန်မာ) *',
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().isEmpty)
                                                ? 'ဖြည့်သွင်းရန် လိုအပ်ပါသည်'
                                                : null,
                                      ),
                                      second: TextFormField(
                                        controller: _motherCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'အမိအမည် (မြန်မာ)',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _FormPair(
                                      twoColumn: twoCol,
                                      first: TextFormField(
                                        controller: _nrcCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'NRC နံပါတ် *',
                                          hintText: '12/MRK(N)123456',
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().isEmpty)
                                                ? 'ဖြည့်သွင်းရန် လိုအပ်ပါသည်'
                                                : null,
                                      ),
                                      second: TextFormField(
                                        controller: _dobCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'မွေးသက္ကရာဇ် (YYYY-MM-DD) *',
                                          hintText: '1994-05-18',
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().isEmpty)
                                                ? 'ဖြည့်သွင်းရန် လိုအပ်ပါသည်'
                                                : null,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _FormPair(
                                      twoColumn: twoCol,
                                      first: TextFormField(
                                        controller: _townshipCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'မြို့နယ် *',
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().isEmpty)
                                                ? 'ဖြည့်သွင်းရန် လိုအပ်ပါသည်'
                                                : null,
                                      ),
                                      second: TextFormField(
                                        controller: _professionCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'အလုပ်အကိုင် (Profession)',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _FormPair(
                                      twoColumn: twoCol,
                                      first: TextFormField(
                                        controller: _originCityCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'ဇာတိမြို့ (Origin City)',
                                        ),
                                      ),
                                      second: TextFormField(
                                        controller: _currentCityCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'လက်ရှိနေရပ်မြို့ (Current City)',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _FormPair(
                                      twoColumn: twoCol,
                                      first: TextFormField(
                                        controller: _hhSerialCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'အိမ်ထောင်စုအမှတ်စဉ် (Form 66/6)',
                                          hintText: 'HH-DEMO-1001',
                                        ),
                                      ),
                                      second: TextFormField(
                                        controller: _eIdCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'e-ID Smart Card UID',
                                          hintText: 'MM-UID-2027-0001',
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 22),
                            Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              alignment: WrapAlignment.end,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _isSaving ? null : _saveDraft,
                                  icon: const Icon(
                                    Icons.bookmark_add_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('မူကြမ်းသိမ်းမည် (Save Draft)'),
                                ),
                                FilledButton.icon(
                                  onPressed: _isSaving ? null : _saveAndPrecheck,
                                  icon: _isSaving
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.fact_check_outlined,
                                          size: 18,
                                        ),
                                  label: const Text(
                                    'AI ကြိုတင်စစ်ပြီး သိမ်းမည်',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FormPair extends StatelessWidget {
  const _FormPair({
    required this.twoColumn,
    required this.first,
    required this.second,
  });

  final bool twoColumn;
  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    if (twoColumn) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 14),
          Expanded(child: second),
        ],
      );
    }
    return Column(
      children: [
        first,
        const SizedBox(height: 16),
        second,
      ],
    );
  }
}
