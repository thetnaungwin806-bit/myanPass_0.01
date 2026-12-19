import 'package:flutter/material.dart';

import '../models/citizen_case.dart';
import '../theme/app_theme.dart';

/// Screen for digitizing new government records via mock document scan/OCR
/// auto-fill or manual Burmese/English form entry.
class DataEntryScreen extends StatefulWidget {
  const DataEntryScreen({
    super.key,
    required this.existingCases,
    required this.onSaveCase,
    required this.onViewInChat,
  });

  final List<CitizenCase> existingCases;
  final Future<CitizenCase> Function(CitizenCase newCase) onSaveCase;
  final VoidCallback onViewInChat;

  @override
  State<DataEntryScreen> createState() => _DataEntryScreenState();
}

class _DataEntryScreenState extends State<DataEntryScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameMmController = TextEditingController();
  final _nameEnController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _nrcController = TextEditingController();
  final _dobController = TextEditingController();
  final _townshipController = TextEditingController();
  final _householdIdController = TextEditingController();

  DocumentType _documentType = DocumentType.nrc;
  bool _isScanning = false;
  bool _isSaving = false;
  String? _scanBanner;

  @override
  void dispose() {
    _nameMmController.dispose();
    _nameEnController.dispose();
    _fatherNameController.dispose();
    _nrcController.dispose();
    _dobController.dispose();
    _townshipController.dispose();
    _householdIdController.dispose();
    super.dispose();
  }

  Future<void> _simulateOcrScan(DocumentType type) async {
    setState(() {
      _isScanning = true;
      _documentType = type;
      _scanBanner = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    switch (type) {
      case DocumentType.nrc:
        _nameMmController.text = 'မောင်ကောင်းမြတ် (နမူနာ)';
        _nameEnController.text = 'Maung Kaung Myat (Demo)';
        _fatherNameController.text = 'ဦးမင်းသူ';
        _nrcController.text = '12/MAYAKA(N)000912';
        _dobController.text = '1997-04-12';
        _townshipController.text = 'Mayangone, Yangon Region';
        _householdIdController.text = 'HH-DEMO-31044';
      case DocumentType.householdList:
        _nameMmController.text = 'ဒေါ်မြတ်သီရိ (နမူနာ)';
        _nameEnController.text = 'Daw Myat Thiri (Demo)';
        _fatherNameController.text = 'ဦးတင်လှိုင်';
        _nrcController.text = '9/CHANAYE(N)000681';
        _dobController.text = '1986-09-25';
        _townshipController.text = 'Chanayethazan, Mandalay';
        _householdIdController.text = 'HH-DEMO-88210';
      case DocumentType.passport:
        _nameMmController.text = 'ကိုဇေယျာလင်း (နမူနာ)';
        _nameEnController.text = 'Ko Zayar Lin (Demo)';
        _fatherNameController.text = 'ဦးထွန်းနိုင်';
        _nrcController.text = '12/HLAING(N)000319';
        _dobController.text = '1995-01-19';
        _townshipController.text = 'Hlaing, Yangon Region';
        _householdIdController.text = 'HH-DEMO-44901';
    }

    setState(() {
      _isScanning = false;
      _scanBanner =
          'OpenCV alignment & AI OCR extraction complete for ${type.displayName}. Review or edit fields below before saving.';
    });
  }

  Future<void> _saveAndVerify() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);

    final nrcText = _nrcController.text.trim();
    final isDuplicateNrc = widget.existingCases.any(
      (c) => c.extractedFields.any(
        (f) => f.value.toLowerCase() == nrcText.toLowerCase(),
      ),
    );

    final nextNum = widget.existingCases.length + 1;
    final caseId = 'MP-DEMO-2027-${nextNum.toString().padLeft(3, '0')}';

    final status = isDuplicateNrc ? CaseStatus.flagged : CaseStatus.pending;
    final aiSummary = isDuplicateNrc
        ? 'AI Consistency Check flagged a duplicate NRC ($nrcText) matching an existing digitized record.'
        : 'New ${_documentType.shortLabel} record digitized and queued for officer verification. No immediate NRC collisions detected.';

    final newCase = CitizenCase(
      caseId: caseId,
      applicantNameMm: _nameMmController.text.trim(),
      applicantNameEn: _nameEnController.text.trim(),
      documentType: _documentType,
      status: status,
      submittedDate: DateTime.now(),
      isDemoFixture: true,
      aiSummary: aiSummary,
      extractedFields: [
        ExtractedField(
          label: 'NRC Number',
          value: nrcText,
          confidence: 0.96,
          isMismatch: isDuplicateNrc,
          mismatchNote: isDuplicateNrc
              ? 'Duplicate NRC detected against existing registry.'
              : null,
        ),
        ExtractedField(
          label: 'Full Name (MM)',
          value: _nameMmController.text.trim(),
          confidence: 0.95,
        ),
        ExtractedField(
          label: 'Father Name (MM)',
          value: _fatherNameController.text.trim(),
          confidence: 0.94,
        ),
        ExtractedField(
          label: 'Date of Birth',
          value: _dobController.text.trim(),
          confidence: 0.95,
        ),
        ExtractedField(
          label: 'Township',
          value: _townshipController.text.trim(),
          confidence: 0.94,
        ),
        if (_householdIdController.text.trim().isNotEmpty)
          ExtractedField(
            label: 'Household ID (Form 66/6)',
            value: _householdIdController.text.trim(),
            confidence: 0.95,
          ),
      ],
      familyMembers: [
        FamilyMember(
          id: 'FM-NEW-$nextNum',
          nameMm: _fatherNameController.text.trim(),
          nameEn: 'Father (Digitized Entry)',
          nrc: 'Pending Link',
          relationship: 'Father',
        ),
      ],
    );

    await widget.onSaveCase(newCase);
    if (!mounted) return;

    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved $caseId (${status.label}). Now searchable in AI Chat & Review Queue.',
        ),
        action: SnackBarAction(
          label: 'Ask AI',
          onPressed: widget.onViewInChat,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );

    _formKey.currentState?.reset();
    _nameMmController.clear();
    _nameEnController.clear();
    _fatherNameController.clear();
    _nrcController.clear();
    _dobController.clear();
    _townshipController.clear();
    _householdIdController.clear();
    setState(() => _scanBanner = null);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mode 1: Scan / Upload Document Dropzone
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.document_scanner_outlined,
                            color: AppTheme.accentTeal,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Scan / Upload Document (OpenCV + AI OCR)',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryNavy,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Upload a scanned NRC, Household List (Form 66/6), or Passport to auto-fill Burmese & English fields.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.accentTeal.withValues(alpha: 0.45),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            if (_isScanning) ...[
                              const CircularProgressIndicator(
                                color: AppTheme.accentTeal,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Running OpenCV deskew & AI OCR extraction...',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                            ] else ...[
                              const Icon(
                                Icons.cloud_upload_outlined,
                                size: 36,
                                color: AppTheme.primaryNavy,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Choose a demo document scan to simulate OCR auto-fill:',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.center,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _simulateOcrScan(DocumentType.nrc),
                                    icon: const Icon(Icons.badge_outlined, size: 18),
                                    label: const Text('Scan Demo NRC'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => _simulateOcrScan(
                                      DocumentType.householdList,
                                    ),
                                    icon: const Icon(
                                      Icons.family_restroom_outlined,
                                      size: 18,
                                    ),
                                    label: const Text('Scan Demo Form 66/6'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => _simulateOcrScan(
                                      DocumentType.passport,
                                    ),
                                    icon: const Icon(Icons.book_outlined, size: 18),
                                    label: const Text('Scan Demo Passport'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (_scanBanner != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.verifiedBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.verifiedBorder),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline,
                                color: AppTheme.verifiedFg,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _scanBanner!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.verifiedFg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Mode 2: Manual Entry Form
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Record Details (Burmese / English)',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryNavy,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<DocumentType>(
                          initialValue: _documentType,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Document Type',
                          ),
                          items: DocumentType.values
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(
                                    t.displayName,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _documentType = val);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isTwoColumn = constraints.maxWidth >= 600;
                            return Column(
                              children: [
                                _ResponsiveFieldPair(
                                  isTwoColumn: isTwoColumn,
                                  first: TextFormField(
                                    controller: _nameMmController,
                                    decoration: const InputDecoration(
                                      labelText: 'Applicant Name (Burmese)',
                                      hintText: 'ဥပမာ - မောင်မောင်ဇော်',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Required'
                                            : null,
                                  ),
                                  second: TextFormField(
                                    controller: _nameEnController,
                                    decoration: const InputDecoration(
                                      labelText: 'Applicant Name (English)',
                                      hintText: 'e.g. Maung Maung Zaw',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Required'
                                            : null,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _ResponsiveFieldPair(
                                  isTwoColumn: isTwoColumn,
                                  first: TextFormField(
                                    controller: _fatherNameController,
                                    decoration: const InputDecoration(
                                      labelText: "Father's Name (MM)",
                                      hintText: 'ဥပမာ - ဦးကျော်ဝင်း',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Required'
                                            : null,
                                  ),
                                  second: TextFormField(
                                    controller: _nrcController,
                                    decoration: const InputDecoration(
                                      labelText: 'NRC Number',
                                      hintText: '12/MAYAKA(N)000912',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Required'
                                            : null,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _ResponsiveFieldPair(
                                  isTwoColumn: isTwoColumn,
                                  first: TextFormField(
                                    controller: _dobController,
                                    decoration: const InputDecoration(
                                      labelText: 'Date of Birth (YYYY-MM-DD)',
                                      hintText: '1997-04-12',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Required'
                                            : null,
                                  ),
                                  second: TextFormField(
                                    controller: _townshipController,
                                    decoration: const InputDecoration(
                                      labelText: 'Township / Region',
                                      hintText: 'Mayangone, Yangon Region',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Required'
                                            : null,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _householdIdController,
                          decoration: const InputDecoration(
                            labelText: 'Household ID / Form 66/6 (Optional)',
                            hintText: 'HH-DEMO-31044',
                          ),
                        ),
                        const SizedBox(height: 20),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: _isSaving ? null : _saveAndVerify,
                            icon: _isSaving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.auto_awesome, size: 18),
                            label: const Text('Save & Verify with AI'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResponsiveFieldPair extends StatelessWidget {
  const _ResponsiveFieldPair({
    required this.isTwoColumn,
    required this.first,
    required this.second,
  });

  final bool isTwoColumn;
  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    if (isTwoColumn) {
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
        const SizedBox(height: 14),
        second,
      ],
    );
  }
}

