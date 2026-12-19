/// Models for dynamic NL-generated household hierarchy diagrams and
/// multi-degree cross-document verification results.
library;

class HierarchyNode {
  const HierarchyNode({
    required this.id,
    required this.nameMm,
    required this.nameEn,
    required this.nrc,
    required this.degree,
    required this.profession,
    required this.currentCity,
    required this.originCity,
    required this.education,
    required this.dob,
    required this.badge,
    this.isRoot = false,
  });

  final String id;
  final String nameMm;
  final String nameEn;
  final String nrc;
  final int degree;
  final String profession;
  final String currentCity;
  final String originCity;
  final String education;
  final String dob;
  final String badge;
  final bool isRoot;

  factory HierarchyNode.fromJson(Map<String, dynamic> json) {
    return HierarchyNode(
      id: json['id'] as String,
      nameMm: json['name_mm'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      nrc: json['nrc'] as String? ?? '',
      degree: (json['degree'] as num?)?.toInt() ?? 0,
      profession: json['profession'] as String? ?? 'Unspecified',
      currentCity: json['current_city'] as String? ?? '',
      originCity: json['origin_city'] as String? ?? '',
      education: json['education'] as String? ?? '',
      dob: json['dob'] as String? ?? '',
      badge: json['badge'] as String? ?? '',
      isRoot: json['is_root'] as bool? ?? false,
    );
  }
}

class HierarchyEdge {
  const HierarchyEdge({
    required this.fromId,
    required this.toId,
    required this.relationType,
    required this.degree,
  });

  final String fromId;
  final String toId;
  final String relationType;
  final int degree;

  factory HierarchyEdge.fromJson(Map<String, dynamic> json) {
    return HierarchyEdge(
      fromId: json['from_id'] as String,
      toId: json['to_id'] as String,
      relationType: json['relation_type'] as String? ?? 'relative',
      degree: (json['degree'] as num?)?.toInt() ?? 1,
    );
  }
}

class HierarchyResponse {
  const HierarchyResponse({
    required this.found,
    required this.dimension,
    required this.degree,
    required this.title,
    required this.summary,
    required this.nodes,
    required this.edges,
  });

  final bool found;
  final String dimension;
  final int degree;
  final String title;
  final String summary;
  final List<HierarchyNode> nodes;
  final List<HierarchyEdge> edges;

  factory HierarchyResponse.fromJson(Map<String, dynamic> json) {
    final rawNodes = json['nodes'] as List<dynamic>? ?? const [];
    final rawEdges = json['edges'] as List<dynamic>? ?? const [];

    return HierarchyResponse(
      found: json['found'] as bool? ?? false,
      dimension: json['dimension'] as String? ?? 'family',
      degree: (json['degree'] as num?)?.toInt() ?? 1,
      title: json['title'] as String? ?? 'Household Hierarchy',
      summary: json['summary'] as String? ?? '',
      nodes: rawNodes
          .map((e) => HierarchyNode.fromJson(e as Map<String, dynamic>))
          .toList(),
      edges: rawEdges
          .map((e) => HierarchyEdge.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CrossCheckFlag {
  const CrossCheckFlag({
    required this.category,
    required this.severity,
    required this.personName,
    required this.personNrc,
    required this.degree,
    required this.title,
    required this.detail,
  });

  final String category; // mismatch | spelling_error | fraud_anomaly
  final String severity; // high | medium | low
  final String personName;
  final String personNrc;
  final int degree;
  final String title;
  final String detail;

  factory CrossCheckFlag.fromJson(Map<String, dynamic> json) {
    return CrossCheckFlag(
      category: json['category'] as String? ?? 'mismatch',
      severity: json['severity'] as String? ?? 'medium',
      personName: json['person_name'] as String? ?? '',
      personNrc: json['person_nrc'] as String? ?? '',
      degree: (json['degree'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
    );
  }
}

class CrossCheckResponse {
  const CrossCheckResponse({
    required this.found,
    required this.degree,
    required this.checkedPersons,
    required this.flags,
    required this.summary,
    this.rootPersonName,
    this.rootPersonNrc,
    this.householdSerial,
  });

  final bool found;
  final int degree;
  final int checkedPersons;
  final List<CrossCheckFlag> flags;
  final String summary;
  final String? rootPersonName;
  final String? rootPersonNrc;
  final String? householdSerial;

  factory CrossCheckResponse.fromJson(Map<String, dynamic> json) {
    final rawFlags = json['flags'] as List<dynamic>? ?? const [];
    final root = json['root_person'] as Map<String, dynamic>?;

    return CrossCheckResponse(
      found: json['found'] as bool? ?? false,
      degree: (json['degree'] as num?)?.toInt() ?? 1,
      checkedPersons: (json['checked_persons'] as num?)?.toInt() ?? 0,
      flags: rawFlags
          .map((e) => CrossCheckFlag.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: json['summary'] as String? ?? '',
      rootPersonName: root != null
          ? '${root['name_mm'] ?? ''} (${root['name_en'] ?? ''})'
          : null,
      rootPersonNrc: root?['nrc'] as String?,
      householdSerial: root?['household_serial'] as String?,
    );
  }
}
