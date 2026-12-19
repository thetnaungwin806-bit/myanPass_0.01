import 'package:flutter/material.dart';

import '../controllers/clerk_controller.dart';
import '../models/citizen_case.dart';
import '../models/clerk_models.dart';
import '../theme/app_theme.dart';

class _OcrField {
  _OcrField({
    required this.key,
    required this.label,
    required String value,
    required this.confidence,
  }) : controller = TextEditingController(text: value);

  final String key;
  final String label;
  final double confidence;
  final TextEditingController controller;

  void dispose() => controller.dispose();
}

/// Panel 3: စာရွက်စာတမ်း စကင်ဖတ်ရန် (Digitization & OCR Workbench).
class ScanStationScreen extends StatefulWidget {
  const ScanStationScreen({
    super.key,
    required this.controller,
  });

  final ClerkAppController controller;

  @override
  State<ScanStationScreen> createState() => _ScanStationScreenState();
}

class _ScanStationScreenState extends State<ScanStationScreen> {
  DocumentType _docType = DocumentType.nrc;
  bool _deskew = true;
  bool _denoise = true;
  bool _cropFields = true;
  bool _isRunningOcr = false;
  bool _hasResult = false;
  final List<_OcrField> _fields = [];

  @override
  void dispose() {
    for (final f in _fields) {
      f.dispose();
    }
    super.dispose();
  }

  void _clearFields() {
    for (final f in _fields) {
      f.dispose();
    }
    _fields.clear();
  }

  Future<void> _runBilingualOcr() async {
    setState(() => _isRunningOcr = true);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;

    _clearFields();
    final samples = switch (_docType) {
      DocumentType.nrc => [
          _OcrField(
            key: 'nameMm',
            label: 'အမည် (မြန်မာ)',
            value: 'မောင်ကောင်းမြတ် (နမူနာ)',
            confidence: 0.96,
          ),
          _OcrField(
            key: 'nameEn',
            label: 'အမည် (အင်္ဂလိပ်)',
            value: 'Maung Kaung Myat (Demo)',
            confidence: 0.95,
          ),
          _OcrField(
            key: 'fatherMm',
            label: 'အဘအမည်',
            value: 'ဦးမင်းသူ',
            confidence: 0.82,
          ),
          _OcrField(
            key: 'nrc',
            label: 'NRC နံပါတ်',
            value: '12/MAYAKA(N)000912',
            confidence: 0.98,
          ),
          _OcrField(
            key: 'dob',
            label: 'မွေးသက္ကရာဇ်',
            value: '1997-04-12',
            confidence: 0.94,
          ),
          _OcrField(
            key: 'township',
            label: 'မြို့နယ်',
            value: 'Mayangone, Yangon',
            confidence: 0.91,
          ),
        ],
      DocumentType.householdList => [
          _OcrField(
            key: 'nameMm',
            label: 'အိမ်ထောင်ဦးစီး / အမည်',
            value: 'ဒေါ်မြတ်သီရိ (နမူနာ)',
            confidence: 0.94,
          ),
          _OcrField(
            key: 'nameEn',
            label: 'အမည် (အင်္ဂလိပ်)',
            value: 'Daw Myat Thiri (Demo)',
            confidence: 0.92,
          ),
          _OcrField(
            key: 'fatherMm',
            label: 'အဘအမည်',
            value: 'ဦးတင်လှိုင်',
            confidence: 0.79,
          ),
          _OcrField(
            key: 'nrc',
            label: 'NRC နံပါတ်',
            value: '9/CHANAYE(N)000681',
            confidence: 0.95,
          ),
          _OcrField(
            key: 'hh',
            label: 'အိမ်ထောင်စုအမှတ်စဉ်',
            value: 'HH-DEMO-88210',
            confidence: 0.97,
          ),
          _OcrField(
            key: 'township',
            label: 'မြို့နယ်',
            value: 'Chanayethazan, Mandalay',
            confidence: 0.93,
          ),
        ],
      DocumentType.passport => [
          _OcrField(
            key: 'nameMm',
            label: 'အမည် (မြန်မာ)',
            value: 'ကိုဇေယျာလင်း (နမူနာ)',
            confidence: 0.93,
          ),
          _OcrField(
            key: 'nameEn',
            label: 'MRZ Name (EN)',
            value: 'ZAYAR LIN',
            confidence: 0.99,
          ),
          _OcrField(
            key: 'fatherMm',
            label: 'အဘအမည်',
            value: 'ဦးထွန်းနိုင်',
            confidence: 0.84,
          ),
          _OcrField(
            key: 'nrc',
            label: 'NRC နံပါတ်',
            value: '12/HLAING(N)000319',
            confidence: 0.96,
          ),
          _OcrField(
            key: 'dob',
            label: 'Date of Birth (MRZ)',
            value: '1995-01-19',
            confidence: 0.98,
          ),
          _OcrField(
            key: 'township',
            label: 'မြို့နယ်',
            value: 'Hlaing, Yangon',
            confidence: 0.92,
          ),
        ],
      DocumentType.eIdCard => [
          _OcrField(
            key: 'nameMm',
            label: 'အမည် (မြန်မာ)',
            value: 'မဆုဝေဖြိုး (နမူနာ)',
            confidence: 0.97,
          ),
          _OcrField(
            key: 'nameEn',
            label: 'အမည် (အင်္ဂလိပ်)',
            value: 'Ma Su Wai Phyo (Demo)',
            confidence: 0.96,
          ),
          _OcrField(
            key: 'eid',
            label: 'e-ID UID နံပါတ်',
            value: 'MM-UID-2027-00481920',
            confidence: 0.99,
          ),
          _OcrField(
            key: 'nrc',
            label: 'NRC နံပါတ်',
            value: '12/KAMAYA(N)000442',
            confidence: 0.98,
          ),
          _OcrField(
            key: 'dob',
            label: 'မွေးသက္ကရာဇ်',
            value: '1999-07-08',
            confidence: 0.95,
          ),
          _OcrField(
            key: 'township',
            label: 'မြို့နယ်',
            value: 'Kamayut, Yangon',
            confidence: 0.94,
          ),
        ],
    };

    _fields.addAll(samples);
    setState(() {
      _isRunningOcr = false;
      _hasResult = true;
    });
  }

  String _val(String key) {
    for (final f in _fields) {
      if (f.key == key) return f.controller.text.trim();
    }
    return '';
  }

  void _sendToIntake() {
    widget.controller.sendScanToIntake(
      ScanPrefillData(
        documentType: _docType,
        nameMm: _val('nameMm'),
        nameEn: _val('nameEn'),
        fatherNameMm: _val('fatherMm'),
        motherNameMm: '',
        nrc: _val('nrc'),
        dob: _val('dob').isEmpty ? '1995-01-01' : _val('dob'),
        township: _val('township').isEmpty ? 'Yangon' : _val('township'),
        profession: 'Unspecified',
        originCity: '',
        currentCity: '',
        householdSerial: _val('hh'),
        eIdUid: _val('eid'),
      ),
    );
  }

  void _saveDraft() {
    final draft = ClerkDraft(
      id: 'DRF-${DateTime.now().millisecondsSinceEpoch % 100000}',
      title: 'OCR မူကြမ်း — ${_val('nameMm')} (${_docType.shortLabel})',
      documentType: _docType,
      nameMm: _val('nameMm'),
      nameEn: _val('nameEn'),
      fatherNameMm: _val('fatherMm'),
      motherNameMm: '',
      nrc: _val('nrc'),
      dob: _val('dob'),
      township: _val('township'),
      profession: '',
      originCity: '',
      currentCity: '',
      householdSerial: _val('hh'),
      eIdUid: _val('eid'),
      note: 'OCR စကင်ဖတ်မှုမှ သိမ်းဆည်းထားသည်။',
      updatedAt: DateTime.now(),
      source: 'OCR Scan Station',
    );
    widget.controller.saveDraft(draft);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('OCR မူကြမ်းကို Panel 8 သို့ သိမ်းဆည်းပြီးပါသည်။'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        if (isWide) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'စာရွက်စာတမ်း စကင်ဖတ်ရန် (OCR & Scan Station)',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: ListView(
                          children: [_buildLeftPane(context)],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 6,
                        child: ListView(
                          children: [_buildRightPane(context)],
                        ),
                      ),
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
                  Tab(text: 'စကင် / OpenCV'),
                  Tab(text: 'OCR ရလဒ်များ'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [_buildLeftPane(context)],
                    ),
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [_buildRightPane(context)],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLeftPane(BuildContext context) {
    final p = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '၁။ စာရွက်စာတမ်း အမျိုးအစား ရွေးချယ်ရန်',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: DocumentType.values
                  .map(
                    (dt) => ChoiceChip(
                      label: Text(dt.shortLabel),
                      selected: _docType == dt,
                      onSelected: (_) => setState(() => _docType = dt),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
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
                    Icons.document_scanner_outlined,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _docType.displayName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'OpenCV + Qwen-VL Demo Pipeline',
                    style: TextStyle(fontSize: 12.5, color: p.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '၂။ OpenCV ကြိုတင်ပြုပြင်မှု (Preprocessing)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Deskew / တည့်မတ်မည်'),
              value: _deskew,
              onChanged: (v) => setState(() => _deskew = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Denoise / ရှင်းလင်းမည်'),
              value: _denoise,
              onChanged: (v) => setState(() => _denoise = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Crop Fields / အကွက်ဖြတ်မည်'),
              value: _cropFields,
              onChanged: (v) => setState(() => _cropFields = v),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isRunningOcr ? null : _runBilingualOcr,
                icon: _isRunningOcr
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome, size: 18),
                label: const Text('AI စာဖတ်မည် (Run Bilingual OCR)'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRightPane(BuildContext context) {
    final p = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '၃။ ထုတ်ယူရရှိသော အချက်အလက်များ (Inline Edit)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            if (!_hasResult)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'ဘယ်ဘက်မှ "AI စာဖတ်မည်" ကို နှိပ်၍ OCR စမ်းသပ်နိုင်ပါသည်။',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: p.textSecondary),
                  ),
                ),
              )
            else ...[
              ..._fields.map((f) {
                final pct = (f.confidence * 100).round();
                final isHigh = f.confidence >= 0.90;
                final barCol = isHigh ? p.verifiedFg : p.pendingFg;
                final bgCol = isHigh ? p.subtleSurface : p.pendingBg;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bgCol,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isHigh ? p.border : p.pendingBorder,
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
                                color: p.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            '$pct%${isHigh ? "" : " (စစ်ဆေးရန်)"}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: barCol,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: f.controller,
                        decoration: const InputDecoration(isDense: true),
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: f.confidence,
                        minHeight: 5,
                        color: barCol,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: _sendToIntake,
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: const Text('မှတ်တမ်းဖောင်သို့ ပို့မည်'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _saveDraft,
                    icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                    label: const Text('မူကြမ်းသိမ်းမည်'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
