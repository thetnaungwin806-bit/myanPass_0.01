import '../models/citizen_case.dart';

/// Synthetic demonstration fixtures for MyanPass (AI Innovation Challenge 2027).
///
/// All names, NRC numbers, dates, and household records below are 100%
/// fabricated demo fixtures (`isDemoFixture: true`) and contain no real PII.
class DemoCases {
  DemoCases._();

  static final List<CitizenCase> initialCases = [
    // 1. Verified NRC Case
    CitizenCase(
      caseId: 'MP-DEMO-2027-001',
      applicantNameMm: 'မောင်မောင်ဇော် (နမူနာ)',
      applicantNameEn: 'Maung Maung Zaw (Demo)',
      documentType: DocumentType.nrc,
      status: CaseStatus.verified,
      submittedDate: DateTime(2027, 1, 12, 9, 30),
      isDemoFixture: true,
      aiSummary:
          'All OCR fields from the NRC card match the linked Form 66/6 '
          'household registry with high confidence (mean 0.97). No anomalies detected.',
      extractedFields: const [
        ExtractedField(
          label: 'NRC Number',
          value: '12/KAMAYA(N)000101',
          confidence: 0.98,
        ),
        ExtractedField(
          label: 'Full Name (MM)',
          value: 'မောင်မောင်ဇော်',
          confidence: 0.97,
        ),
        ExtractedField(
          label: 'Father Name (MM)',
          value: 'ဦးကျော်ဝင်း',
          confidence: 0.96,
        ),
        ExtractedField(
          label: 'Date of Birth',
          value: '1994-05-18',
          confidence: 0.98,
        ),
        ExtractedField(
          label: 'Township',
          value: 'Kamayut, Yangon Region',
          confidence: 0.95,
        ),
      ],
      familyMembers: const [
        FamilyMember(
          id: 'FM-DEMO-101',
          nameMm: 'ဦးကျော်ဝင်း',
          nameEn: 'U Kyaw Win',
          nrc: '12/KAMAYA(N)000045',
          relationship: 'Father',
        ),
        FamilyMember(
          id: 'FM-DEMO-102',
          nameMm: 'ဒေါ်ခင်မာ',
          nameEn: 'Daw Khin Mar',
          nrc: '12/KAMAYA(N)000046',
          relationship: 'Mother',
        ),
      ],
    ),

    // 2. Flagged: Name / Father's Name Spelling Mismatch
    CitizenCase(
      caseId: 'MP-DEMO-2027-002',
      applicantNameMm: 'မအေးမြတ်သူ (နမူနာ)',
      applicantNameEn: 'Ma Aye Myat Thu (Demo)',
      documentType: DocumentType.householdList,
      status: CaseStatus.flagged,
      submittedDate: DateTime(2027, 1, 14, 14, 15),
      isDemoFixture: true,
      aiSummary:
          'Flagged for name and father-name spelling mismatch between the '
          'scanned Form 66/6 household ledger and the applicant\'s NRC record.',
      extractedFields: const [
        ExtractedField(
          label: 'Form 66/6 Serial',
          value: 'HH-DEMO-90421',
          confidence: 0.95,
        ),
        ExtractedField(
          label: 'Applicant Name (MM)',
          value: 'မအေးမြတ်သူ',
          confidence: 0.91,
          isMismatch: true,
          mismatchNote:
              'Transliteration differs on linked NRC: "မအေးမြတ်စု" (Aye Myat Su).',
        ),
        ExtractedField(
          label: 'Father Name (MM)',
          value: 'ဦးတင်အောင်',
          confidence: 0.84,
          isMismatch: true,
          mismatchNote:
              'Linked NRC lists father as "ဦးတင်မောင်" (U Tin Maung) — single-character divergence.',
        ),
        ExtractedField(
          label: 'Date of Birth',
          value: '1998-11-03',
          confidence: 0.96,
        ),
      ],
      familyMembers: const [
        FamilyMember(
          id: 'FM-DEMO-201',
          nameMm: 'ဦးတင်မောင်',
          nameEn: 'U Tin Maung',
          nrc: '9/MAHAMA(N)000214',
          relationship: 'Father (Household Head)',
        ),
      ],
    ),

    // 3. Flagged: Duplicate NRC Number Across Townships
    CitizenCase(
      caseId: 'MP-DEMO-2027-003',
      applicantNameMm: 'ကိုသန့်ဇင်ထွန်း (နမူနာ)',
      applicantNameEn: 'Ko Thant Zin Htun (Demo)',
      documentType: DocumentType.nrc,
      status: CaseStatus.flagged,
      submittedDate: DateTime(2027, 1, 15, 11, 5),
      isDemoFixture: true,
      aiSummary:
          'Critical anomaly: NRC serial 000319 appears in both Hlaing (Yangon) '
          'and Pyin Oo Lwin (Mandalay) township registries.',
      extractedFields: const [
        ExtractedField(
          label: 'NRC Number',
          value: '12/HLAING(N)000319',
          confidence: 0.97,
          isMismatch: true,
          mismatchNote:
              'Duplicate serial detected in Mandalay registry: 9/PAMALA(N)000319.',
        ),
        ExtractedField(
          label: 'Full Name (MM)',
          value: 'ကိုသန့်ဇင်ထွန်း',
          confidence: 0.95,
        ),
        ExtractedField(
          label: 'Father Name (MM)',
          value: 'ဦးမြင့်ဆွေ',
          confidence: 0.94,
        ),
        ExtractedField(
          label: 'Township',
          value: 'Hlaing, Yangon Region',
          confidence: 0.93,
          isMismatch: true,
          mismatchNote:
              'Cross-township collision requires manual registrar confirmation.',
        ),
      ],
      familyMembers: const [
        FamilyMember(
          id: 'FM-DEMO-301',
          nameMm: 'ဦးမြင့်ဆွေ',
          nameEn: 'U Myint Swe',
          nrc: '12/HLAING(N)000112',
          relationship: 'Father',
        ),
      ],
    ),

    // 4. Flagged: Date-of-Birth Discrepancy
    CitizenCase(
      caseId: 'MP-DEMO-2027-004',
      applicantNameMm: 'မနှင်းဝေလွင် (နမူနာ)',
      applicantNameEn: 'Ma Hnin Wai Lwin (Demo)',
      documentType: DocumentType.passport,
      status: CaseStatus.flagged,
      submittedDate: DateTime(2027, 1, 16, 16, 40),
      isDemoFixture: true,
      aiSummary:
          'Passport MRZ date of birth (1992-08-14) conflicts with the birth '
          'date recorded on the applicant\'s Form 66/6 household list (1993-08-14).',
      extractedFields: const [
        ExtractedField(
          label: 'Passport Number',
          value: 'MDEMO992841',
          confidence: 0.99,
        ),
        ExtractedField(
          label: 'Full Name (EN)',
          value: 'HNIN WAI LWIN',
          confidence: 0.98,
        ),
        ExtractedField(
          label: 'Date of Birth (MRZ)',
          value: '1992-08-14',
          confidence: 0.96,
          isMismatch: true,
          mismatchNote:
              'Form 66/6 household record lists DOB as 1993-08-14 (1-year offset).',
        ),
        ExtractedField(
          label: 'NRC Reference',
          value: '14/PATHEIN(N)000512',
          confidence: 0.95,
        ),
      ],
      familyMembers: const [
        FamilyMember(
          id: 'FM-DEMO-401',
          nameMm: 'ဒေါ်စန်းစန်းမြင့်',
          nameEn: 'Daw San San Myint',
          nrc: '14/PATHEIN(N)000198',
          relationship: 'Mother',
        ),
      ],
    ),

    // 5. Flagged: Missing Family Lineage Link
    CitizenCase(
      caseId: 'MP-DEMO-2027-005',
      applicantNameMm: 'မောင်ရဲလင်းအောင် (နမူနာ)',
      applicantNameEn: 'Maung Ye Lin Aung (Demo)',
      documentType: DocumentType.householdList,
      status: CaseStatus.flagged,
      submittedDate: DateTime(2027, 1, 17, 10, 20),
      isDemoFixture: true,
      aiSummary:
          'Applicant is listed on Form 66/6 without a verified parent or '
          'guardian NRC lineage link in the digitized township index.',
      extractedFields: const [
        ExtractedField(
          label: 'Form 66/6 Serial',
          value: 'HH-DEMO-77310',
          confidence: 0.94,
        ),
        ExtractedField(
          label: 'Applicant Name (MM)',
          value: 'မောင်ရဲလင်းအောင်',
          confidence: 0.95,
        ),
        ExtractedField(
          label: 'Parent / Lineage Link',
          value: 'Unlinked (No matching parent NRC)',
          confidence: 0.62,
          isMismatch: true,
          mismatchNote:
              'Missing family lineage link: father NRC field is blank on legacy scan.',
        ),
        ExtractedField(
          label: 'Date of Birth',
          value: '2001-02-22',
          confidence: 0.92,
        ),
      ],
      familyMembers: const [],
    ),

    // 6. Pending Passport Case
    CitizenCase(
      caseId: 'MP-DEMO-2027-006',
      applicantNameMm: 'ဦးစိုင်းမင်းခန့် (နမူနာ)',
      applicantNameEn: 'U Sai Min Khant (Demo)',
      documentType: DocumentType.passport,
      status: CaseStatus.pending,
      submittedDate: DateTime(2027, 1, 18, 8, 50),
      isDemoFixture: true,
      aiSummary:
          'Awaiting secondary officer sign-off. OCR extraction completed with '
          'clean MRZ checksum and matching NRC lineage.',
      extractedFields: const [
        ExtractedField(
          label: 'Passport Number',
          value: 'MDEMO441029',
          confidence: 0.98,
        ),
        ExtractedField(
          label: 'Full Name (EN)',
          value: 'SAI MIN KHANT',
          confidence: 0.97,
        ),
        ExtractedField(
          label: 'NRC Reference',
          value: '13/TAUNGGYI(N)000842',
          confidence: 0.96,
        ),
        ExtractedField(
          label: 'Date of Birth',
          value: '1989-07-09',
          confidence: 0.97,
        ),
      ],
      familyMembers: const [
        FamilyMember(
          id: 'FM-DEMO-601',
          nameMm: 'ဒေါ်နန်းမွေခမ်း',
          nameEn: 'Daw Nang Mwe Kham',
          nrc: '13/TAUNGGYI(N)000410',
          relationship: 'Spouse',
        ),
      ],
    ),
  ];
}
