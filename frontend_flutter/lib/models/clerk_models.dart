import 'citizen_case.dart';

/// Saved draft inside Panel 8 (Drafts & Handoff).
class ClerkDraft {
  const ClerkDraft({
    required this.id,
    required this.title,
    required this.documentType,
    required this.nameMm,
    required this.nameEn,
    required this.fatherNameMm,
    required this.motherNameMm,
    required this.nrc,
    required this.dob,
    required this.township,
    required this.profession,
    required this.originCity,
    required this.currentCity,
    required this.householdSerial,
    required this.eIdUid,
    required this.note,
    required this.updatedAt,
    this.source = 'Intake Form',
  });

  final String id;
  final String title;
  final DocumentType documentType;
  final String nameMm;
  final String nameEn;
  final String fatherNameMm;
  final String motherNameMm;
  final String nrc;
  final String dob;
  final String township;
  final String profession;
  final String originCity;
  final String currentCity;
  final String householdSerial;
  final String eIdUid;
  final String note;
  final DateTime updatedAt;
  final String source;
}

/// Chronological timestamped audit entry for the Clerk's daily shift log.
class ClerkActivityEntry {
  const ClerkActivityEntry({
    required this.id,
    required this.timestamp,
    required this.category,
    required this.title,
    required this.detail,
  });

  final String id;
  final DateTime timestamp;
  final String category; // Scan | Intake | Pre-Check | Handoff | Draft | AI
  final String title;
  final String detail;
}

/// Lightweight payload handed from OCR Scan Station (Panel 3) to Intake Form (Panel 4).
class ScanPrefillData {
  const ScanPrefillData({
    required this.documentType,
    required this.nameMm,
    required this.nameEn,
    required this.fatherNameMm,
    required this.motherNameMm,
    required this.nrc,
    required this.dob,
    required this.township,
    required this.profession,
    required this.originCity,
    required this.currentCity,
    required this.householdSerial,
    required this.eIdUid,
  });

  final DocumentType documentType;
  final String nameMm;
  final String nameEn;
  final String fatherNameMm;
  final String motherNameMm;
  final String nrc;
  final String dob;
  final String township;
  final String profession;
  final String originCity;
  final String currentCity;
  final String householdSerial;
  final String eIdUid;
}
