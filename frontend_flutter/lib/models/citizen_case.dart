/// Government document types supported by the MyanPass Clerk Portal.
enum DocumentType {
  nrc(
    displayName: 'နိုင်-၄ / မှတ်ပုံတင် (NRC)',
    shortLabel: 'NRC',
  ),
  householdList(
    displayName: 'အိမ်ထောင်စုစာရင်း (ပုံစံ ၆၆/၆)',
    shortLabel: 'Form 66/6',
  ),
  passport(
    displayName: 'ပတ်စပို့ (Passport)',
    shortLabel: 'Passport',
  ),
  eIdCard(
    displayName: 'e-ID Smart Card UID',
    shortLabel: 'e-ID UID',
  );

  const DocumentType({
    required this.displayName,
    required this.shortLabel,
  });

  final String displayName;
  final String shortLabel;
}

/// Clerk-facing verification and handoff statuses.
enum CaseStatus {
  verified(label: 'အတည်ပြုပြီး (Verified)'),
  flagged(label: 'ကွဲလွဲချက်ရှိ (Flagged)'),
  pending(label: 'စိစစ်ဆဲ (Pending)'),
  submittedToOfficer(label: 'အရာရှိထံတင်ပြပြီး (Submitted)'),
  returnedForEdit(label: 'ပြန်လည်ပြင်ဆင်ရန် (Returned)');

  const CaseStatus({required this.label});

  final String label;
}

/// A single OCR/AI-extracted field from a digitized citizen document.
class ExtractedField {
  const ExtractedField({
    required this.label,
    required this.value,
    required this.confidence,
    this.isMismatch = false,
    this.mismatchNote,
  }) : assert(
          confidence >= 0.0 && confidence <= 1.0,
          'Confidence must be between 0.0 and 1.0.',
        );

  final String label;
  final String value;
  final double confidence;
  final bool isMismatch;
  final String? mismatchNote;

  ExtractedField copyWith({
    String? label,
    String? value,
    double? confidence,
    bool? isMismatch,
    String? mismatchNote,
  }) {
    return ExtractedField(
      label: label ?? this.label,
      value: value ?? this.value,
      confidence: confidence ?? this.confidence,
      isMismatch: isMismatch ?? this.isMismatch,
      mismatchNote: mismatchNote ?? this.mismatchNote,
    );
  }

  factory ExtractedField.fromJson(Map<String, dynamic> json) {
    return ExtractedField(
      label: json['label'] as String,
      value: json['value'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      isMismatch: json['isMismatch'] as bool? ?? false,
      mismatchNote: json['mismatchNote'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'value': value,
      'confidence': confidence,
      'isMismatch': isMismatch,
      'mismatchNote': mismatchNote,
    };
  }
}

/// A household or lineage member linked to a citizen case.
class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.nameMm,
    required this.nameEn,
    required this.nrc,
    required this.relationship,
  });

  final String id;
  final String nameMm;
  final String nameEn;
  final String nrc;
  final String relationship;

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      id: json['id'] as String,
      nameMm: json['nameMm'] as String,
      nameEn: json['nameEn'] as String,
      nrc: json['nrc'] as String,
      relationship: json['relationship'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nameMm': nameMm,
      'nameEn': nameEn,
      'nrc': nrc,
      'relationship': relationship,
    };
  }
}

/// Represents a digitized government record verification case in MyanPass.
class CitizenCase {
  const CitizenCase({
    required this.caseId,
    required this.applicantNameMm,
    required this.applicantNameEn,
    required this.documentType,
    required this.status,
    required this.submittedDate,
    required this.extractedFields,
    required this.familyMembers,
    required this.aiSummary,
    this.isDemoFixture = true,
  }) : assert(isDemoFixture, 'Demo cases must be marked as demo fixtures.');

  final String caseId;
  final String applicantNameMm;
  final String applicantNameEn;
  final DocumentType documentType;
  final CaseStatus status;
  final DateTime submittedDate;
  final List<ExtractedField> extractedFields;
  final List<FamilyMember> familyMembers;
  final String aiSummary;

  /// Always `true` for synthetic showcase fixtures.
  final bool isDemoFixture;

  /// Convenience getter to read a field value by keyword.
  String fieldValue(String keyword, {String fallback = ''}) {
    final lower = keyword.toLowerCase();
    for (final f in extractedFields) {
      if (f.label.toLowerCase().contains(lower)) return f.value;
    }
    return fallback;
  }

  factory CitizenCase.fromJson(Map<String, dynamic> json) {
    final docStr = json['documentType'] as String? ?? 'nrc';
    final docType = DocumentType.values.firstWhere(
      (e) => e.name == docStr,
      orElse: () => DocumentType.nrc,
    );

    final statusStr = json['status'] as String? ?? 'pending';
    final status = CaseStatus.values.firstWhere(
      (e) => e.name == statusStr,
      orElse: () => CaseStatus.pending,
    );

    final fieldsRaw = json['extractedFields'] as List<dynamic>? ?? const [];
    final membersRaw = json['familyMembers'] as List<dynamic>? ?? const [];

    return CitizenCase(
      caseId: json['caseId'] as String,
      applicantNameMm: json['applicantNameMm'] as String,
      applicantNameEn: json['applicantNameEn'] as String,
      documentType: docType,
      status: status,
      submittedDate: DateTime.tryParse(json['submittedDate'] as String? ?? '') ??
          DateTime.now(),
      extractedFields: fieldsRaw
          .map((e) => ExtractedField.fromJson(e as Map<String, dynamic>))
          .toList(),
      familyMembers: membersRaw
          .map((e) => FamilyMember.fromJson(e as Map<String, dynamic>))
          .toList(),
      aiSummary: json['aiSummary'] as String? ?? '',
      isDemoFixture: json['isDemoFixture'] as bool? ?? true,
    );
  }

  CitizenCase copyWith({
    String? caseId,
    String? applicantNameMm,
    String? applicantNameEn,
    DocumentType? documentType,
    CaseStatus? status,
    DateTime? submittedDate,
    List<ExtractedField>? extractedFields,
    List<FamilyMember>? familyMembers,
    String? aiSummary,
  }) {
    return CitizenCase(
      caseId: caseId ?? this.caseId,
      applicantNameMm: applicantNameMm ?? this.applicantNameMm,
      applicantNameEn: applicantNameEn ?? this.applicantNameEn,
      documentType: documentType ?? this.documentType,
      status: status ?? this.status,
      submittedDate: submittedDate ?? this.submittedDate,
      extractedFields: extractedFields ?? this.extractedFields,
      familyMembers: familyMembers ?? this.familyMembers,
      aiSummary: aiSummary ?? this.aiSummary,
      isDemoFixture: true,
    );
  }
}
