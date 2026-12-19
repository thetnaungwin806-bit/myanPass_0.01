import 'package:flutter/material.dart';

import '../models/citizen_case.dart';
import '../models/clerk_models.dart';
import '../services/api_service.dart';

/// Lightweight granular state controller using separate [ValueNotifier]s so
/// typing in chat/search/forms never rebuilds the full shell or sidebar.
class ClerkAppController {
  ClerkAppController({MyanPassApiService? apiService})
      : apiService = apiService ?? HttpApiService();

  final MyanPassApiService apiService;

  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);
  final ValueNotifier<int> selectedPanelIndex = ValueNotifier(0);
  final ValueNotifier<bool> isBackendLive = ValueNotifier(false);
  final ValueNotifier<bool> isLoading = ValueNotifier(true);
  final ValueNotifier<List<CitizenCase>> cases = ValueNotifier(const []);
  final ValueNotifier<List<ClerkDraft>> drafts = ValueNotifier([
    ClerkDraft(
      id: 'DRF-2027-01',
      title: 'ပုံစံ ၆၆/၆ ပြင်ဆင်မှု မူကြမ်း — မောင်ရဲလင်းအောင်',
      documentType: DocumentType.householdList,
      nameMm: 'မောင်ရဲလင်းအောင် (နမူနာ)',
      nameEn: 'Maung Ye Lin Aung (Demo)',
      fatherNameMm: 'ဦးကျော်လှ',
      motherNameMm: 'ဒေါ်မြစိန်',
      nrc: '12/KAMAYA(N)000712',
      dob: '2001-02-22',
      township: 'Kamayut, Yangon',
      profession: 'University Student',
      originCity: 'Bago',
      currentCity: 'Yangon',
      householdSerial: 'HH-DEMO-77310',
      eIdUid: '',
      note: 'အဘ NRC နံပါတ် ပြန်လည်အတည်ပြုရန် ကျန်ရှိ။',
      updatedAt: DateTime(2027, 1, 18, 10, 15),
      source: 'OCR Scan Station',
    ),
  ]);
  final ValueNotifier<List<ClerkActivityEntry>> activityLog = ValueNotifier([
    ClerkActivityEntry(
      id: 'ACT-01',
      timestamp: DateTime(2027, 1, 18, 9, 0),
      category: 'Intake',
      title: 'ကောင်တာ ၃ နေ့စဉ်လုပ်ငန်း စတင်ဖွင့်လှစ်',
      detail: 'စာရေး-၀၁ အကောင့်ဖြင့် MyanPass စနစ်သို့ ဝင်ရောက်ခဲ့သည်။',
    ),
    ClerkActivityEntry(
      id: 'ACT-02',
      timestamp: DateTime(2027, 1, 18, 9, 25),
      category: 'Pre-Check',
      title: 'MP-DEMO-2027-002 စာလုံးပေါင်း ကွဲလွဲချက် တွေ့ရှိ',
      detail: 'ပုံစံ ၆၆/၆ နှင့် မှတ်ပုံတင် အဘအမည် ကွဲလွဲနေမှုကို စစ်ဆေးရန် မှတ်သားထားသည်။',
    ),
  ]);

  // Cross-panel navigation payloads
  final ValueNotifier<String?> activePrecheckCaseId = ValueNotifier(null);
  final ValueNotifier<String> activeHierarchyTarget =
      ValueNotifier('HH-DEMO-1001');
  final ValueNotifier<ScanPrefillData?> pendingIntakePrefill =
      ValueNotifier(null);
  final ValueNotifier<ClerkDraft?> editingDraft = ValueNotifier(null);

  int _seq = 100;

  Future<void> initialize() async {
    isLoading.value = true;
    final liveFuture = apiService.checkHealth();
    final casesFuture = apiService.fetchCases();
    final results = await Future.wait([liveFuture, casesFuture]);
    isBackendLive.value = results[0] as bool;
    cases.value = results[1] as List<CitizenCase>;
    isLoading.value = false;
  }

  void toggleThemeMode() {
    themeMode.value =
        themeMode.value == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }

  void navigateToPanel(int index) {
    if (selectedPanelIndex.value != index) {
      selectedPanelIndex.value = index;
    }
  }

  void logActivity(String category, String title, String detail) {
    _seq++;
    final entry = ClerkActivityEntry(
      id: 'ACT-$_seq',
      timestamp: DateTime.now(),
      category: category,
      title: title,
      detail: detail,
    );
    activityLog.value = [entry, ...activityLog.value];
  }

  void openCaseInPrecheck(String caseId) {
    activePrecheckCaseId.value = caseId;
    navigateToPanel(6); // Panel 7: Pre-Check & Anomalies
  }

  void openTargetInHierarchy(String nrcOrHousehold) {
    activeHierarchyTarget.value = nrcOrHousehold;
    navigateToPanel(5); // Panel 6: Hierarchy Explorer
  }

  void sendScanToIntake(ScanPrefillData prefill) {
    pendingIntakePrefill.value = prefill;
    logActivity(
      'Scan',
      'OCR ရလဒ်ကို မှတ်တမ်းဖောင်သို့ ပို့ဆောင်ခဲ့သည်',
      '${prefill.documentType.shortLabel} • ${prefill.nrc}',
    );
    navigateToPanel(3); // Panel 4: Intake & Forms
  }

  void saveDraft(ClerkDraft draft) {
    final existingIdx = drafts.value.indexWhere((d) => d.id == draft.id);
    if (existingIdx == -1) {
      drafts.value = [draft, ...drafts.value];
    } else {
      final copy = List<ClerkDraft>.from(drafts.value);
      copy[existingIdx] = draft;
      drafts.value = copy;
    }
    logActivity(
      'Draft',
      'မူကြမ်း သိမ်းဆည်းပြီး (${draft.id})',
      draft.title,
    );
  }

  void deleteDraft(String draftId) {
    drafts.value = drafts.value.where((d) => d.id != draftId).toList();
    logActivity('Draft', 'မူကြမ်း ဖျက်သိမ်းပြီး', draftId);
  }

  void editDraftInIntake(ClerkDraft draft) {
    editingDraft.value = draft;
    navigateToPanel(3); // Panel 4: Intake & Forms
  }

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
    final saved = await apiService.createRecord(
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
    cases.value = [saved, ...cases.value];
    logActivity(
      'Intake',
      'မှတ်တမ်းအသစ် သွင်းယူပြီး (${saved.caseId})',
      '$applicantNameMm • $nrc • ${saved.status.label}',
    );
    return saved;
  }

  Future<CitizenCase> updateCaseFieldsAndRecheck({
    required String caseId,
    required List<ExtractedField> updatedFields,
    required String note,
  }) async {
    final idx = cases.value.indexWhere((c) => c.caseId == caseId);
    if (idx == -1) throw StateError('Case not found: $caseId');
    final existing = cases.value[idx];
    final hasAnyMismatch = updatedFields.any((f) => f.isMismatch);
    final nextStatus =
        hasAnyMismatch ? CaseStatus.flagged : CaseStatus.pending;
    final nextSummary = hasAnyMismatch
        ? 'စာရေးမှ ပြင်ဆင်ပြီး ပြန်လည်စစ်ဆေးချက်: ကွဲလွဲချက် ကျန်ရှိနေသေးပါသည်။'
        : 'စာရေးမှ ပြင်ဆင်ပြီး ပြန်လည်စစ်ဆေးချက်: ကွဲလွဲချက်မရှိတော့ပါ။ အရာရှိထံတင်ပြရန် အသင့်ဖြစ်ပါသည်။';
    final updated = existing.copyWith(
      status: nextStatus,
      extractedFields: updatedFields,
      aiSummary: note.trim().isEmpty
          ? nextSummary
          : '$nextSummary\nစာရေးမှတ်ချက်: ${note.trim()}',
    );
    final listCopy = List<CitizenCase>.from(cases.value);
    listCopy[idx] = updated;
    cases.value = listCopy;
    logActivity(
      'Pre-Check',
      'AI ပြန်လည်စစ်ဆေးမှု ပြီးစီး ($caseId)',
      nextStatus.label,
    );
    return updated;
  }

  Future<CitizenCase> submitCaseToOfficer(
    String caseId, {
    String? clerkNote,
  }) async {
    final updated = await apiService.updateCaseStatus(
      caseId,
      CaseStatus.submittedToOfficer,
      note: clerkNote,
    );
    cases.value = cases.value
        .map((c) => c.caseId == updated.caseId ? updated : c)
        .toList();
    logActivity(
      'Handoff',
      'အရာရှိထံ တင်ပြပို့ဆောင်ပြီး ($caseId)',
      clerkNote?.trim().isNotEmpty == true
          ? clerkNote!.trim()
          : 'စာရေး ကြိုတင်စစ်ဆေးမှု ပြီးစီး၍ တင်ပြထားသည်။',
    );
    return updated;
  }

  void dispose() {
    themeMode.dispose();
    selectedPanelIndex.dispose();
    isBackendLive.dispose();
    isLoading.dispose();
    cases.dispose();
    drafts.dispose();
    activityLog.dispose();
    activePrecheckCaseId.dispose();
    activeHierarchyTarget.dispose();
    pendingIntakePrefill.dispose();
    editingDraft.dispose();
  }
}
