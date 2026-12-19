import 'dart:convert';

import 'package:http/http.dart' as http;

import '../mock_data/demo_cases.dart';
import '../models/citizen_case.dart';
import '../models/hierarchy_models.dart';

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

abstract class MyanPassApiService {
  Future<bool> checkHealth();
  Future<List<CitizenCase>> fetchCases();
  Future<CitizenCase> createRecord({
    required String applicantNameMm,
    required String applicantNameEn,
    required String fatherNameMm,
    required String nrc,
    required String dob,
    required String township,
    required DocumentType documentType,
    String? householdSerial,
    String profession = '',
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

/// FastAPI HTTP service (`http://127.0.0.1:8000`) with 60s timeout for local
/// Ollama/Qwen3 AI endpoints and instant `MockApiService` fallback when offline.
class HttpApiService implements MyanPassApiService {
  HttpApiService({
    this.baseUrl = 'http://127.0.0.1:8000',
    this.healthTimeout = const Duration(milliseconds: 1200),
    this.crudTimeout = const Duration(seconds: 5),
    this.aiTimeout = const Duration(seconds: 60),
    MockApiService? fallback,
  }) : _fallback = fallback ?? MockApiService();

  final String baseUrl;
  final Duration healthTimeout;
  final Duration crudTimeout;
  final Duration aiTimeout;
  final MockApiService _fallback;

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  @override
  Future<bool> checkHealth() async {
    try {
      final resp = await http
          .get(Uri.parse('$baseUrl/health'), headers: _headers)
          .timeout(healthTimeout);
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<CitizenCase>> fetchCases() async {
    try {
      final resp = await http
          .get(Uri.parse('$baseUrl/api/cases'), headers: _headers)
          .timeout(crudTimeout);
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
  Future<CitizenCase> createRecord({
    required String applicantNameMm,
    required String applicantNameEn,
    required String fatherNameMm,
    required String nrc,
    required String dob,
    required String township,
    required DocumentType documentType,
    String? householdSerial,
    String profession = '',
    String currentCity = '',
    String originCity = '',
  }) async {
    final backendDocType =
        documentType == DocumentType.eIdCard ? 'nrc' : documentType.name;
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
              'document_type': backendDocType,
              'household_serial': householdSerial,
              'profession': profession.isEmpty ? 'Unspecified' : profession,
              'current_city': currentCity,
              'origin_city': originCity,
            }),
          )
          .timeout(crudTimeout);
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
    final backendStatus = (status == CaseStatus.submittedToOfficer ||
            status == CaseStatus.returnedForEdit)
        ? 'pending'
        : status.name;
    try {
      final resp = await http
          .post(
            Uri.parse('$baseUrl/api/cases/$caseId/decision'),
            headers: _headers,
            body: jsonEncode({'status': backendStatus, 'note': note}),
          )
          .timeout(crudTimeout);
      if (resp.statusCode == 200) {
        return CitizenCase.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>,
        ).copyWith(status: status);
      }
    } catch (_) {}
    return _fallback.updateCaseStatus(caseId, status, note: note);
  }

  @override
  Future<NlQueryResult> naturalLanguageQuery(String query) async {
    final cases = await fetchCases();
    return MockApiService(
      simulatedLatency: Duration.zero,
      initialCasesOverride: cases,
    ).naturalLanguageQuery(query);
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
          .timeout(aiTimeout);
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
          .timeout(aiTimeout);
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

class MockApiService implements MyanPassApiService {
  MockApiService({
    this.simulatedLatency = const Duration(milliseconds: 120),
    List<CitizenCase>? initialCasesOverride,
  }) : _cases = List<CitizenCase>.from(
          initialCasesOverride ?? DemoCases.initialCases,
        );

  final Duration simulatedLatency;
  final List<CitizenCase> _cases;

  @override
  Future<bool> checkHealth() async {
    await Future<void>.delayed(simulatedLatency);
    return false;
  }

  @override
  Future<List<CitizenCase>> fetchCases() async {
    await Future<void>.delayed(simulatedLatency);
    return List<CitizenCase>.unmodifiable(_cases);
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
    String profession = '',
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
    final hh = (householdSerial != null && householdSerial.trim().isNotEmpty)
        ? householdSerial.trim()
        : 'HH-DEMO-10$nextNum';
    final newCase = CitizenCase(
      caseId: caseId,
      applicantNameMm: applicantNameMm,
      applicantNameEn: applicantNameEn,
      documentType: documentType,
      status: isDup ? CaseStatus.flagged : CaseStatus.pending,
      submittedDate: DateTime.now(),
      isDemoFixture: true,
      aiSummary: isDup ? 'NRC $nrc ထပ်နေပါသည်။' : 'မှတ်တမ်းအသစ် သိမ်းဆည်းပြီးပါသည်။',
      extractedFields: [
        ExtractedField(
          label: 'NRC Number',
          value: nrc,
          confidence: 0.96,
          isMismatch: isDup,
          mismatchNote: isDup ? 'မှတ်ပုံတင်ထပ်နေသည်' : null,
        ),
        ExtractedField(label: 'Father', value: fatherNameMm, confidence: 0.95),
        ExtractedField(label: 'DOB', value: dob, confidence: 0.95),
        ExtractedField(
          label: 'Profession',
          value: profession.isEmpty ? '-' : profession,
          confidence: 0.94,
        ),
        ExtractedField(
          label: 'City',
          value: currentCity.isEmpty ? township : currentCity,
          confidence: 0.94,
        ),
        ExtractedField(label: 'Household Serial', value: hh, confidence: 0.96),
      ],
      familyMembers: [
        FamilyMember(
          id: 'FM-$nextNum',
          nameMm: fatherNameMm,
          nameEn: 'Father',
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
    final idx = _cases.indexWhere((c) => c.caseId == caseId);
    if (idx == -1) throw StateError('Case not found: $caseId');
    final existing = _cases[idx];
    final updated = existing.copyWith(
      status: status,
      aiSummary: (note != null && note.trim().isNotEmpty)
          ? note.trim()
          : existing.aiSummary,
    );
    _cases[idx] = updated;
    return updated;
  }

  @override
  Future<NlQueryResult> naturalLanguageQuery(String query) async {
    await Future<void>.delayed(simulatedLatency);
    final q = query.trim().toLowerCase();
    final matched = _cases.where((c) {
      if (q.contains('duplicate') || q.contains('ထပ်')) {
        return c.aiSummary.toLowerCase().contains('duplicate') ||
            c.aiSummary.contains('ထပ်');
      }
      if (q.contains('flagged') || q.contains('ကွဲလွဲ')) {
        return c.status == CaseStatus.flagged;
      }
      final hay = [
        c.caseId,
        c.applicantNameMm,
        c.applicantNameEn,
        ...c.extractedFields.map((f) => f.value),
      ].join(' ').toLowerCase();
      return hay.contains(q);
    }).toList();

    return NlQueryResult(
      query: query,
      answer: matched.isEmpty
          ? 'ကိုက်ညီသော မှတ်တမ်း မတွေ့ပါ။'
          : 'မှတ်တမ်း ${matched.length} ခု တွေ့ရှိပါသည်။',
      matchedCases: matched,
    );
  }

  @override
  Future<HierarchyResponse> nlHierarchy(String prompt) async {
    await Future<void>.delayed(simulatedLatency);
    final lower = prompt.toLowerCase();
    var dimension = 'family';
    if (lower.contains('profession') || prompt.contains('အလုပ်အကိုင်')) {
      dimension = 'profession';
    } else if (lower.contains('city') ||
        prompt.contains('နေရပ်') ||
        prompt.contains('မြို့')) {
      dimension = 'city';
    }
    final degree = (lower.contains('2-degree') || prompt.contains('၂-ဆင့်'))
        ? 2
        : 1;

    String tagFor(String prof, String city, String nrc) {
      if (dimension == 'profession') return prof;
      if (dimension == 'city') return city;
      return nrc;
    }

    final nodes = [
      HierarchyNode(
        id: '1',
        nameMm: 'မောင်ဇော်လင်း',
        nameEn: 'Maung Zaw Lin',
        nrc: '12/MRK(N)123456',
        degree: 0,
        profession: 'Electrical Engineer',
        currentCity: 'Naypyitaw',
        originCity: 'Taunggyi',
        education: 'B.E',
        dob: '1994-05-18',
        badge: tagFor('Electrical Engineer', 'Naypyitaw', '12/MRK(N)123456'),
        isRoot: true,
      ),
      HierarchyNode(
        id: '2',
        nameMm: 'ဦးကျော်မြင့်',
        nameEn: 'U Kyaw Myint',
        nrc: '13/TAUNGGYI(N)000101',
        degree: 1,
        profession: 'Teacher',
        currentCity: 'Taunggyi',
        originCity: 'Kalaw',
        education: 'B.Ed',
        dob: '1965-03-10',
        badge: tagFor('Teacher', 'Taunggyi', '13/TAUNGGYI(N)000101'),
      ),
      HierarchyNode(
        id: '3',
        nameMm: 'ဒေါ်ခင်အေး',
        nameEn: 'Daw Khin Aye',
        nrc: '13/TAUNGGYI(N)000102',
        degree: 1,
        profession: 'Housewife',
        currentCity: 'Taunggyi',
        originCity: 'Nyaungshwe',
        education: 'High School',
        dob: '1967-08-22',
        badge: tagFor('Housewife', 'Taunggyi', '13/TAUNGGYI(N)000102'),
      ),
      HierarchyNode(
        id: '4',
        nameMm: 'မစုမြတ်',
        nameEn: 'Ma Su Myat',
        nrc: '9/MAHAMA(N)000450',
        degree: 1,
        profession: 'Nurse',
        currentCity: 'Naypyitaw',
        originCity: 'Mandalay',
        education: 'B.N.Sc',
        dob: '1996-01-14',
        badge: tagFor('Nurse', 'Naypyitaw', '9/MAHAMA(N)000450'),
      ),
      if (degree >= 2)
        HierarchyNode(
          id: '5',
          nameMm: 'ဦးဘတင်',
          nameEn: 'U Ba Tin',
          nrc: '13/KALAW(N)000019',
          degree: 2,
          profession: 'Retired Farmer',
          currentCity: 'Kalaw',
          originCity: 'Kalaw',
          education: 'Primary',
          dob: '1940-11-02',
          badge: tagFor('Retired Farmer', 'Kalaw', '13/KALAW(N)000019'),
        ),
    ];

    final edges = [
      const HierarchyEdge(
        fromId: '1',
        toId: '2',
        relationType: 'Father',
        degree: 1,
      ),
      const HierarchyEdge(
        fromId: '1',
        toId: '3',
        relationType: 'Mother',
        degree: 1,
      ),
      const HierarchyEdge(
        fromId: '1',
        toId: '4',
        relationType: 'Spouse',
        degree: 1,
      ),
      if (degree >= 2)
        const HierarchyEdge(
          fromId: '2',
          toId: '5',
          relationType: 'Grandfather',
          degree: 2,
        ),
    ];

    return HierarchyResponse(
      found: true,
      dimension: dimension,
      degree: degree,
      title: dimension == 'profession'
          ? 'အလုပ်အကိုင် ဇယား'
          : dimension == 'city'
              ? 'နေရပ်မြို့ ဇယား'
              : 'ဆွေစဉ်မျိုးဆက်',
      summary: 'HH-DEMO-1001 ($degree-Degree)',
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
      rootPersonName: 'မောင်ဇော်လင်း',
      rootPersonNrc: nrc ?? '12/MRK(N)123456',
      householdSerial: householdSerial ?? 'HH-DEMO-1001',
      summary: '$degree-Degree စစ်ဆေးပြီး (ကွဲလွဲချက် ၁ ခု)',
      flags: const [
        CrossCheckFlag(
          category: 'spelling_error',
          severity: 'medium',
          personName: 'ဦးဘတင်',
          personNrc: '13/KALAW(N)000019',
          degree: 2,
          title: 'စာလုံးပေါင်းမှား',
          detail: "'ဦးထွန်းဝင်း' vs 'ဦးထွန်း'",
        ),
      ],
    );
  }
}
