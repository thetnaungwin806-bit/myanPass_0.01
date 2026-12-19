import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../models/clerk_models.dart';
import '../theme/app_theme.dart';

class ScanAddScreen extends StatefulWidget {
  const ScanAddScreen({super.key, required this.controller});

  final ClerkAppController controller;

  @override
  State<ScanAddScreen> createState() => _ScanAddScreenState();
}

class _ScanAddScreenState extends State<ScanAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _fatherCtrl = TextEditingController();
  final _nrcCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _professionCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _hhCtrl = TextEditingController();

  DocumentType _docType = DocumentType.nrc;
  bool _scanning = false;
  bool _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    widget.controller.editingDraft.addListener(_loadDraft);
    _loadDraft();
  }

  void _loadDraft() {
    final d = widget.controller.editingDraft.value;
    if (d == null) return;
    _docType = d.documentType;
    _nameCtrl.text = d.nameMm;
    _fatherCtrl.text = d.fatherNameMm;
    _nrcCtrl.text = d.nrc;
    _dobCtrl.text = d.dob;
    _professionCtrl.text = d.profession;
    _cityCtrl.text = d.city;
    _hhCtrl.text = d.householdSerial;
    widget.controller.editingDraft.value = null;
  }

  @override
  void dispose() {
    widget.controller.editingDraft.removeListener(_loadDraft);
    _nameCtrl.dispose();
    _fatherCtrl.dispose();
    _nrcCtrl.dispose();
    _dobCtrl.dispose();
    _professionCtrl.dispose();
    _cityCtrl.dispose();
    _hhCtrl.dispose();
    super.dispose();
  }

  Future<void> _simulateScan() async {
    setState(() {
      _scanning = true;
      _message = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 160));
    if (!mounted) return;
    _nameCtrl.text = 'မောင်ကောင်းမြတ်';
    _fatherCtrl.text = 'ဦးမင်းသူ';
    _nrcCtrl.text = '12/MAYAKA(N)000912';
    _dobCtrl.text = '1997-04-12';
    _professionCtrl.text = 'Engineer';
    _cityCtrl.text = 'Yangon';
    _hhCtrl.text = 'HH-DEMO-31044';
    setState(() => _scanning = false);
  }

  void _saveDraft() {
    widget.controller.saveDraft(
      ClerkDraft(
        id: 'DRF-${DateTime.now().millisecondsSinceEpoch % 10000}',
        documentType: _docType,
        nameMm: _nameCtrl.text.trim(),
        nameEn: _nameCtrl.text.trim(),
        fatherNameMm: _fatherCtrl.text.trim(),
        nrc: _nrcCtrl.text.trim(),
        dob: _dobCtrl.text.trim(),
        profession: _professionCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        householdSerial: _hhCtrl.text.trim(),
        updatedAt: DateTime.now(),
      ),
    );
    setState(() => _message = 'မူကြမ်းသိမ်းပြီးပါသည်။');
  }

  Future<void> _saveRecord() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _message = null;
    });
    final saved = await widget.controller.createRecord(
      applicantNameMm: _nameCtrl.text.trim(),
      applicantNameEn: _nameCtrl.text.trim(),
      fatherNameMm: _fatherCtrl.text.trim(),
      nrc: _nrcCtrl.text.trim(),
      dob: _dobCtrl.text.trim(),
      township: _cityCtrl.text.trim().isEmpty ? 'Yangon' : _cityCtrl.text.trim(),
      documentType: _docType,
      householdSerial: _hhCtrl.text.trim(),
      profession: _professionCtrl.text.trim(),
      currentCity: _cityCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _message = '${saved.caseId} · ${saved.aiSummary}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 820;

        if (isDesktop) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: _buildDropzone(context)),
                const SizedBox(width: 24),
                Expanded(
                  flex: 6,
                  child: SingleChildScrollView(child: _buildForm(context)),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildDropzone(context),
              const SizedBox(height: 16),
              _buildForm(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDropzone(BuildContext context) {
    final p = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
              decoration: BoxDecoration(
                color: p.subtleSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.border),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.upload_file_outlined,
                    size: 36,
                    color: p.textSecondary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'NRC / ပုံစံ ၆၆/၆ / Passport',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: p.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _scanning ? null : _simulateScan,
                child: Text(_scanning ? 'ဖတ်နေပါသည်...' : 'AI စာဖတ်မည်'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final p = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in const [
                    (DocumentType.nrc, 'NRC'),
                    (DocumentType.householdList, 'ပုံစံ ၆၆/၆'),
                    (DocumentType.passport, 'Passport'),
                  ])
                    ChoiceChip(
                      label: Text(item.$2),
                      selected: _docType == item.$1,
                      onSelected: (_) => setState(() => _docType = item.$1),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'အမည်'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'လိုအပ်ပါသည်' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _fatherCtrl,
                decoration: const InputDecoration(labelText: 'အဘအမည်'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'လိုအပ်ပါသည်' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nrcCtrl,
                decoration: const InputDecoration(labelText: 'NRC No.'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'လိုအပ်ပါသည်' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dobCtrl,
                decoration: const InputDecoration(
                  labelText: 'မွေးသက္ကရာဇ် (YYYY-MM-DD)',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'လိုအပ်ပါသည်' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _professionCtrl,
                decoration: const InputDecoration(labelText: 'အလုပ်အကိုင်'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _cityCtrl,
                decoration: const InputDecoration(labelText: 'မြို့'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _hhCtrl,
                decoration: const InputDecoration(
                  labelText: 'အိမ်ထောင်စုအမှတ်စဉ်',
                ),
              ),
              if (_message != null) ...[
                const SizedBox(height: 14),
                Text(
                  _message!,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: p.accent,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton(
                    onPressed: _saving ? null : _saveDraft,
                    child: const Text('မူကြမ်းသိမ်းမည်'),
                  ),
                  FilledButton(
                    onPressed: _saving ? null : _saveRecord,
                    child: Text(_saving ? 'သိမ်းနေပါသည်...' : 'သိမ်းဆည်းမည်'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
