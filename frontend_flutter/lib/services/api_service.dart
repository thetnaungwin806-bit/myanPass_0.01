import 'dart:convert';

import 'package:http/http.dart' as http;

import '../mock_data/demo_cases.dart';
import '../models/citizen_case.dart';
import '../models/hierarchy_models.dart';

/// Structured response returned by `POST /api/ai/nl-query` or local fallback.
class NlQueryResult {
  const NlQueryResult({
    required this.query,
    required this.answer,
    required this.matchedCases,
  });

  final String query;
  final String answer;
  final List<CitizenCase> matchedCases;
}

/// Abstract service contract for MyanPass case management and AI verification.
abstract class MyanPassApiService {
  Future<List<CitizenCase>> fetchCases();
  Future<CitizenCase?> getCaseById(String caseId);
  Future<CitizenCase> addCase(CitizenCase newCase);
  Future<CitizenCase> createRecord({
    required String applicantNameMm,
    required String applicantNameEn,
    required String fatherNameMm,
    required String nrc,
    required String dob,
    required String township,
    required DocumentType documentType,
    String? householdSerial,
    String profession = 'Unspecified',
    String currentCity = '',
    String originCity = '',
  });
  Future<CitizenCase> updateCaseStatus(
    String caseId,
    CaseStatus status, {
    String? note,
  });
  Future<NlQueryResult> naturalLanguageQuery(String query);
  Future<HierarchyResponse> nlHierarchy(String prompt);
  Future<CrossCheckResponse> crossCheck({
    String? nrc,
    String? householdSerial,
    int degree = 1,
  });
}

/// HTTP client wired to the local FastAPI + SQLite backend (`http://127.0.0.1:8000`)
/// with automatic graceful fallback to [MockApiService] if the server is offline.
class HttpApiService implements MyanPassApiService {
  HttpApiService({
    this.baseUrl = 'http://127.0.0.1:8000',
    this.timeout = const Duration(seconds: 3),
    MockApiService? fallback,
  }) : _fallback = fallback ?? MockApiService();

  final String baseUrl;
  final Duration timeout;
  final MockApiService _fallback;

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  @override
  Future<List<CitizenCase>> fetchCases() async {
    try {
      final resp = await http
          .get(Uri.parse('$baseUrl/api/cases'), headers: _headers)
          .timeout(timeout);
      if (resp.statusCode == 200) {
        final raw = jsonDecode(resp.body) as List<dynamic>;
        return raw
            .map((e) => CitizenCase.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return _fallback.fetchCases();
  }

  @override
  Future<CitizenCase?> getCaseById(String caseId) async {
    final cases = await fetchCases();
    for (final c in cases) {
      if (c.caseId == caseId) return c;
    }
    return null;
  }

  @override
  Future<CitizenCase> addCase(CitizenCase newCase) async {
    String fatherName = 'Unspecified';
    String nrc = 'Pending';
    String dob = '1995-01-01';
    String township = 'Yangon';
    for (final f in newCase.extractedFields) {
      final l = f.label.toLowerCase();
      if (l.contains('father')) fatherName = f.value;
      if (l.contains('nrc')) nrc = f.value;
      if (l.contains('birth') || l.contains('dob')) dob = f.value;
      if (l.contains('township')) township = f.value;
    }
    return createRecord(
      applicantNameMm: newCase.applicantNameMm,
      applicantNameEn: newCase.applicantNameEn,
      fatherNameMm: fatherName,
      nrc: nrc,
      dob: dob,
      township: township,
      documentType: newCase.documentType,
    );
  }

  @override
  Future<CitizenCase> createRecord({
    required String applicantNameMm,
    required String applicantNameEn,
    required String fatherNameMm,
    required String nrc,
    required String dob,
    required String township,
    required DocumentType documentType,
    String? householdSerial,
    String profession = 'Unspecified',
    String currentCity = '',
    String originCity = '',
  }) async {
    try {
      final resp = await http
          .post(
            Uri.parse('$baseUrl/api/records'),
            headers: _headers,
            body: jsonEncode({
              'applicant_name_mm': applicantNameMm,
              'applicant_name_en': applicantNameEn,
              'father_name_mm': fatherNameMm,
              'nrc': nrc,
              'dob': dob,
              'township': township,
              'document_type': documentType.name,
              'household_serial': householdSerial,
              'profession': profession,
              'current_city': currentCity,
              'origin_city': originCity,
            }),
          )
          .timeout(timeout);
      if (resp.statusCode == 200) {
        return CitizenCase.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>,
        );
      }
    } catch (_) {}
    return _fallback.createRecord(
      applicantNameMm: applicantNameMm,
      applicantNameEn: applicantNameEn,
      fatherNameMm: fatherNameMm,
      nrc: nrc,
      dob: dob,
      township: township,
      documentType: documentType,
      householdSerial: householdSerial,
      profession: profession,
      currentCity: currentCity,
      originCity: originCity,
    );
  }

  @override
  Future<CitizenCase> updateCaseStatus(
    String caseId,
    CaseStatus status, {
    String? note,
  }) async {
    try {
      final resp = await http
          .post(
            Uri.parse('$baseUrl/api/cases/$caseId/decision'),
            headers: _headers,
            body: jsonEncode({
              'status': status.name,
              'note': note,
            }),
          )
          .timeout(timeout);
      if (resp.statusCode == 200) {
        return CitizenCase.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>,
        );
      }
    } catch (_) {}
    return _fallback.updateCaseStatus(caseId, status, note: note);
  }

  @override
  Future<NlQueryResult> naturalLanguageQuery(String query) async {
    final cases = await fetchCases();
    final fallbackWithCases = MockApiService(
      simulatedLatency: Duration.zero,
      initialCasesOverride: cases,
    );
    return fallbackWithCases.naturalLanguageQuery(query);
  }

  @override
  Future<HierarchyResponse> nlHierarchy(String prompt) async {
    try {
      final resp = await http
          .post(
            Uri.parse('$baseUrl/api/ai/nl-hierarchy'),
            headers: _headers,
            body: jsonEncode({'prompt': prompt}),
          )
          .timeout(timeout);
      if (resp.statusCode == 200) {
        return HierarchyResponse.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>,
        );
      }
    } catch (_) {}
    return _fallback.nlHierarchy(prompt);
  }

  @override
  Future<CrossCheckResponse> crossCheck({
    String? nrc,
    String? householdSerial,
    int degree = 1,
  }) async {
    try {
      final resp = await http
          .post(
            Uri.parse('$baseUrl/api/ai/cross-check'),
            headers: _headers,
            body: jsonEncode({
              'nrc': nrc,
              'household_serial': householdSerial,
              'degree': degree,
            }),
          )
          .timeout(timeout);
      if (resp.statusCode == 200) {
        return CrossCheckResponse.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>,
        );
      }
    } catch (_) {}
    return _fallback.crossCheck(
      nrc: nrc,
      householdSerial: householdSerial,
      degree: degree,
    );
  }
}

/// Offline in-memory mock implementation of [MyanPassApiService].
class MockApiService implements MyanPassApiService {
  MockApiService({
    this.simulatedLatency = const Duration(milliseconds: 350),
    List<CitizenCase>? initialCasesOverride,
  }) : _cases = List<CitizenCase>.from(
          initialCasesOverride ?? DemoCases.initialCases,
        );

  final Duration simulatedLatency;
  final List<CitizenCase> _cases;

  @override
  Future<List<CitizenCase>> fetchCases() async {
    await Future<void>.delayed(simulatedLatency);
    return List<CitizenCase>.unmodifiable(_cases);
  }

  @override
  Future<CitizenCase?> getCaseById(String caseId) async {
    await Future<void>.delayed(simulatedLatency);
    for (final item in _cases) {
      if (item.caseId == caseId) return item;
    }
    return null;
  }

  @override
  Future<CitizenCase> addCase(CitizenCase newCase) async {
    await Future<void>.delayed(simulatedLatency);
    _cases.insert(0, newCase);
    return newCase;
  }

  @override
  Future<CitizenCase> createRecord({
    required String applicantNameMm,
    required String applicantNameEn,
    required String fatherNameMm,
    required String nrc,
    required String dob,
    required String township,
    required DocumentType documentType,
    String? householdSerial,
    String profession = 'Unspecified',
    String currentCity = '',
    String originCity = '',
  }) async {
    await Future<void>.delayed(simulatedLatency);
    final isDup = _cases.any(
      (c) => c.extractedFields.any(
        (f) => f.value.toLowerCase() == nrc.trim().toLowerCase(),
      ),
    );
    final nextNum = _cases.length + 1;
    final caseId = 'MP-DEMO-2027-${nextNum.toString().padLeft(3, '0')}';
    final newCase = CitizenCase(
      caseId: caseId,
      applicantNameMm: applicantNameMm,
      applicantNameEn: applicantNameEn,
      documentType: documentType,
      status: isDup ? CaseStatus.flagged : CaseStatus.pending,
      submittedDate: DateTime.now(),
      isDemoFixture: true,
      aiSummary: isDup
          ? 'Offline AI check flagged duplicate NRC ($nrc).'
          : 'New ${documentType.shortLabel} record saved locally and queued.',
      extractedFields: [
        ExtractedField(
          label: 'NRC Number',
          value: nrc,
          confidence: 0.96,
          isMismatch: isDup,
          mismatchNote: isDup ? 'Duplicate NRC detected in demo fixtures.' : null,
        ),
        ExtractedField(
          label: 'Profession',
          value: profession,
          confidence: 0.94,
        ),
        ExtractedField(
          label: 'Current / Origin City',
          value:
              '${currentCity.isEmpty ? township : currentCity} / ${originCity.isEmpty ? township : originCity}',
          confidence: 0.94,
        ),
      ],
      familyMembers: [
        FamilyMember(
          id: 'FM-LOCAL-$nextNum',
          nameMm: fatherNameMm,
          nameEn: 'Father (Digitized Entry)',
          nrc: 'Pending Link',
          relationship: 'Father',
        ),
      ],
    );
    _cases.insert(0, newCase);
    return newCase;
  }

  @override
  Future<CitizenCase> updateCaseStatus(
    String caseId,
    CaseStatus status, {
    String? note,
  }) async {
    await Future<void>.delayed(simulatedLatency);
    final index = _cases.indexWhere((c) => c.caseId == caseId);
    if (index == -1) {
      throw StateError('Case not found: $caseId');
    }
    final existing = _cases[index];
    final updatedSummary = (note != null && note.trim().isNotEmpty)
        ? '${existing.aiSummary}\nOfficer note: ${note.trim()}'
        : existing.aiSummary;
    final updated = existing.copyWith(
      status: status,
      aiSummary: updatedSummary,
    );
    _cases[index] = updated;
    return updated;
  }

  String _normalizeBurmeseDigits(String input) {
    const mmDigits = '၀၁၂၃၄၅၆၇၈၉';
    var out = input;
    for (var i = 0; i < mmDigits.length; i++) {
      out = out.replaceAll(mmDigits[i], i.toString());
    }
    return out;
  }

  @override
  Future<NlQueryResult> naturalLanguageQuery(String query) async {
    await Future<void>.delayed(simulatedLatency);
    final normalized = _normalizeBurmeseDigits(query.trim().toLowerCase());

    if (normalized.isEmpty) {
      return NlQueryResult(
        query: query,
        answer: 'Please enter a question about citizen cases or anomalies.',
        matchedCases: List<CitizenCase>.unmodifiable(_cases),
      );
    }

    final matched = _cases.where((c) {
      final summaryLower = c.aiSummary.toLowerCase();
      final fieldText = c.extractedFields
          .map((f) => '${f.label} ${f.value} ${f.mismatchNote ?? ''}')
          .join(' ')
          .toLowerCase();
      final familyText = c.familyMembers
          .map((m) => '${m.nameMm} ${m.nameEn} ${m.nrc} ${m.relationship}')
          .join(' ')
          .toLowerCase();

      if (normalized.contains('duplicate') || normalized.contains('ထပ်')) {
        return summaryLower.contains('duplicate') ||
            fieldText.contains('duplicate');
      }
      if (normalized.contains('flagged') ||
          normalized.contains('anomaly') ||
          normalized.contains('mismatch') ||
          normalized.contains('ကွဲလွဲ')) {
        return c.status == CaseStatus.flagged;
      }
      if (normalized.contains('verified') || normalized.contains('အတည်ပြု')) {
        return c.status == CaseStatus.verified;
      }
      if (normalized.contains('pending') || normalized.contains('စောင့်')) {
        return c.status == CaseStatus.pending;
      }

      final haystack = [
        c.caseId,
        c.applicantNameEn,
        c.applicantNameMm,
        c.aiSummary,
        fieldText,
        familyText,
      ].join(' ').toLowerCase();
      return haystack.contains(normalized);
    }).toList();

    final summaryText = matched.isEmpty
        ? 'No demo records matched "$query".'
        : 'Found ${matched.length} matching '
            '${matched.length == 1 ? 'record' : 'records'} for "$query".';

    return NlQueryResult(
      query: query,
      answer: summaryText,
      matchedCases: List<CitizenCase>.unmodifiable(matched),
    );
  }

  @override
  Future<HierarchyResponse> nlHierarchy(String prompt) async {
    await Future<void>.delayed(simulatedLatency);
    final lower = prompt.toLowerCase();
    var dimension = 'family';
    if (lower.contains('profession') || lower.contains('အလုပ်အကိုင်')) {
      dimension = 'profession';
    } else if (lower.contains('city') ||
        lower.contains('origin') ||
        lower.contains('မြို့')) {
      dimension = 'city';
    }

    String badgeFor(String prof, String edu, String curr, String orig, String nrc) {
      if (dimension == 'profession') return '$prof • $edu';
      if (dimension == 'city') return 'Lives: $curr • Origin: $orig';
      return nrc;
    }

    final nodes = [
      HierarchyNode(
        id: '1',
        nameMm: 'မောင်ဇော်လင်း (နမူနာ)',
        nameEn: 'Maung Zaw Lin (Demo)',
        nrc: '12/MRK(N)123456',
        degree: 0,
        profession: 'Electrical Engineer',
        currentCity: 'Naypyitaw',
        originCity: 'Taunggyi',
        education: 'B.E (Electrical Power)',
        dob: '1994-05-18',
        badge: badgeFor('Electrical Engineer', 'B.E', 'Naypyitaw', 'Taunggyi', '12/MRK(N)123456'),
        isRoot: true,
      ),
      HierarchyNode(
        id: '2',
        nameMm: 'ဦးကျော်မြင့် (နမူနာ)',
        nameEn: 'U Kyaw Myint (Demo)',
        nrc: '13/TAUNGGYI(N)000101',
        degree: 1,
        profession: 'Teacher',
        currentCity: 'Taunggyi',
        originCity: 'Kalaw',
        education: 'B.Ed',
        dob: '1965-03-10',
        badge: badgeFor('Teacher', 'B.Ed', 'Taunggyi', 'Kalaw', '13/TAUNGGYI(N)000101'),
      ),
      HierarchyNode(
        id: '3',
        nameMm: 'ဒေါ်ခင်အေး (နမူနာ)',
        nameEn: 'Daw Khin Aye (Demo)',
        nrc: '13/TAUNGGYI(N)000102',
        degree: 1,
        profession: 'Housewife',
        currentCity: 'Taunggyi',
        originCity: 'Nyaungshwe',
        education: 'High School',
        dob: '1967-08-22',
        badge: badgeFor('Housewife', 'High School', 'Taunggyi', 'Nyaungshwe', '13/TAUNGGYI(N)000102'),
      ),
      HierarchyNode(
        id: '4',
        nameMm: 'မစုမြတ် (နမူနာ)',
        nameEn: 'Ma Su Myat (Demo)',
        nrc: '9/MAHAMA(N)000450',
        degree: 1,
        profession: 'Nurse',
        currentCity: 'Naypyitaw',
        originCity: 'Mandalay',
        education: 'B.N.Sc',
        dob: '1996-01-14',
        badge: badgeFor('Nurse', 'B.N.Sc', 'Naypyitaw', 'Mandalay', '9/MAHAMA(N)000450'),
      ),
    ];

    const edges = [
      HierarchyEdge(fromId: '1', toId: '2', relationType: 'parent', degree: 1),
      HierarchyEdge(fromId: '1', toId: '3', relationType: 'parent', degree: 1),
      HierarchyEdge(fromId: '1', toId: '4', relationType: 'spouse', degree: 1),
    ];

    final title = dimension == 'profession'
        ? 'Profession & Occupation Hierarchy'
        : dimension == 'city'
            ? 'City & Origin Residence Hierarchy'
            : 'Family Relation Hierarchy';

    return HierarchyResponse(
      found: true,
      dimension: dimension,
      degree: 1,
      title: title,
      summary: 'Offline fallback $title for Maung Zaw Lin (12/MRK(N)123456).',
      nodes: nodes,
      edges: edges,
    );
  }

  @override
  Future<CrossCheckResponse> crossCheck({
    String? nrc,
    String? householdSerial,
    int degree = 1,
  }) async {
    await Future<void>.delayed(simulatedLatency);
    return CrossCheckResponse(
      found: true,
      degree: degree,
      checkedPersons: degree >= 2 ? 5 : 4,
      rootPersonName: 'မောင်ဇော်လင်း (Maung Zaw Lin)',
      rootPersonNrc: nrc ?? '12/MRK(N)123456',
      householdSerial: householdSerial ?? 'HH-DEMO-1001',
      summary:
          'Offline fallback $degree-degree cross-check completed with 1 legacy spelling variance.',
      flags: const [
        CrossCheckFlag(
          category: 'spelling_error',
          severity: 'medium',
          personName: 'ဦးဘတင် (U Ba Tin)',
          personNrc: '13/KALAW(N)000019',
          degree: 2,
          title: 'Father Name Spelling Variance on HOUSEHOLDLIST',
          detail:
              "2-degree legacy Form 66/6 shows 'ဦးထွန်းဝင်း' vs 'ဦးထွန်း'.",
        ),
      ],
    );
  }
}
