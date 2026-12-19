import 'package:flutter/material.dart';

import '../models/citizen_case.dart';
import '../models/clerk_models.dart';
import '../services/api_service.dart';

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
      id: 'DRF-01',
      documentType: DocumentType.householdList,
      nameMm: 'မောင်ရဲလင်းအောင်',
      nameEn: 'Maung Ye Lin Aung',
      fatherNameMm: 'ဦးကျော်လှ',
      nrc: '12/KAMAYA(N)000712',
      dob: '2001-02-22',
      profession: 'Student',
      city: 'Yangon',
      householdSerial: 'HH-DEMO-77310',
      updatedAt: DateTime(2027, 1, 18, 10, 15),
    ),
  ]);

  final ValueNotifier<String> graphTarget = ValueNotifier('HH-DEMO-1001');
  final ValueNotifier<String> crossCheckTarget = ValueNotifier('HH-DEMO-1001');
  final ValueNotifier<ClerkDraft?> editingDraft = ValueNotifier(null);

  Future<void> initialize() async {
    isLoading.value = true;
    final results = await Future.wait([
      apiService.checkHealth(),
      apiService.fetchCases(),
    ]);
    isBackendLive.value = results[0] as bool;
    cases.value = results[1] as List<CitizenCase>;
    isLoading.value = false;
  }

  void toggleThemeMode() {
    themeMode.value =
        themeMode.value == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }

  void goToPanel(int index) {
    if (selectedPanelIndex.value != index) {
      selectedPanelIndex.value = index;
    }
  }

  void openInGraph(String nrcOrHousehold) {
    graphTarget.value = nrcOrHousehold;
    goToPanel(3); // Linkage Graph
  }

  void openInCrossCheck(String nrcOrHousehold) {
    crossCheckTarget.value = nrcOrHousehold;
    goToPanel(4); // Cross-Check
  }

  void openDraftForEdit(ClerkDraft draft) {
    editingDraft.value = draft;
    goToPanel(2); // Scan & Add
  }

  void saveDraft(ClerkDraft draft) {
    final idx = drafts.value.indexWhere((d) => d.id == draft.id);
    if (idx == -1) {
      drafts.value = [draft, ...drafts.value];
    } else {
      final copy = List<ClerkDraft>.from(drafts.value);
      copy[idx] = draft;
      drafts.value = copy;
    }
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
    String profession = '',
    String currentCity = '',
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
    );
    cases.value = [saved, ...cases.value];
    return saved;
  }

  Future<CitizenCase> sendToOfficer(String caseId, {String? note}) async {
    final updated = await apiService.updateCaseStatus(
      caseId,
      CaseStatus.submittedToOfficer,
      note: note,
    );
    cases.value = cases.value
        .map((c) => c.caseId == updated.caseId ? updated : c)
        .toList();
    return updated;
  }

  void dispose() {
    themeMode.dispose();
    selectedPanelIndex.dispose();
    isBackendLive.dispose();
    isLoading.dispose();
    cases.dispose();
    drafts.dispose();
    graphTarget.dispose();
    crossCheckTarget.dispose();
    editingDraft.dispose();
  }
}
