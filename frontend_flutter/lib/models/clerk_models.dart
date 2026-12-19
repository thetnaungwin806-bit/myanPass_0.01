import 'citizen_case.dart';

/// Saved draft record inside the Records screen filter.
class ClerkDraft {
  const ClerkDraft({
    required this.id,
    required this.documentType,
    required this.nameMm,
    required this.nameEn,
    required this.fatherNameMm,
    required this.nrc,
    required this.dob,
    required this.profession,
    required this.city,
    required this.householdSerial,
    required this.updatedAt,
  });

  final String id;
  final DocumentType documentType;
  final String nameMm;
  final String nameEn;
  final String fatherNameMm;
  final String nrc;
  final String dob;
  final String profession;
  final String city;
  final String householdSerial;
  final DateTime updatedAt;
}
