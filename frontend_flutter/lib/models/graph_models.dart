/// Models for the progressive 4-way expandable Household Frame graph.
library;

class ProgressiveGraphNode {
  const ProgressiveGraphNode({
    required this.id,
    required this.nameEn,
    required this.nameMm,
    required this.gender,
    required this.hasNrc,
    required this.dob,
    required this.profession,
    required this.originCity,
    required this.currentCity,
    required this.roleInHousehold,
    required this.householdSerial,
    required this.householdTownship,
    required this.householdRegion,
    this.nrc,
    this.flagged = false,
    this.hasUp = false,
    this.hasDown = false,
    this.hasLeft = false,
    this.hasRight = false,
  });

  final String id;
  final String nameEn;
  final String nameMm;
  final String gender; // "M" | "F"
  final String? nrc;
  final bool hasNrc;
  final String dob;
  final String profession;
  final String originCity;
  final String currentCity;
  final String roleInHousehold;
  final String householdSerial;
  final String householdTownship;
  final String householdRegion;
  final bool flagged;
  final bool hasUp;
  final bool hasDown;
  final bool hasLeft;
  final bool hasRight;

  bool hasDirection(String direction) {
    return switch (direction.toUpperCase()) {
      'UP' => hasUp,
      'DOWN' => hasDown,
      'LEFT' => hasLeft,
      'RIGHT' => hasRight,
      _ => false,
    };
  }

  String dimensionTag(String dimension) {
    return switch (dimension) {
      'profession' => profession,
      'city' => '$currentCity ← $originCity',
      _ => roleInHousehold,
    };
  }

  factory ProgressiveGraphNode.fromJson(Map<String, dynamic> json) {
    return ProgressiveGraphNode(
      id: json['id'] as String,
      nameEn: json['nameEn'] as String? ?? '',
      nameMm: json['nameMm'] as String? ?? '',
      gender: json['gender'] as String? ?? 'M',
      nrc: json['nrc'] as String?,
      hasNrc: json['hasNrc'] as bool? ?? (json['nrc'] != null),
      dob: json['dob'] as String? ?? '',
      profession: json['profession'] as String? ?? 'Unspecified',
      originCity: json['originCity'] as String? ?? '',
      currentCity: json['currentCity'] as String? ?? '',
      roleInHousehold: json['roleInHousehold'] as String? ?? 'Member',
      householdSerial: json['householdSerial'] as String? ?? 'HH',
      householdTownship: json['householdTownship'] as String? ?? '',
      householdRegion: json['householdRegion'] as String? ?? '',
      flagged: json['flagged'] as bool? ?? false,
      hasUp: json['hasUp'] as bool? ?? false,
      hasDown: json['hasDown'] as bool? ?? false,
      hasLeft: json['hasLeft'] as bool? ?? false,
      hasRight: json['hasRight'] as bool? ?? false,
    );
  }
}

class ProgressiveGraphEdge {
  const ProgressiveGraphEdge({
    required this.sourceId,
    required this.targetId,
    required this.relationType,
    required this.direction,
  });

  final String sourceId;
  final String targetId;
  final String relationType;
  final String direction; // UP | DOWN | LEFT | RIGHT

  factory ProgressiveGraphEdge.fromJson(Map<String, dynamic> json) {
    return ProgressiveGraphEdge(
      sourceId: json['sourceId'] as String,
      targetId: json['targetId'] as String,
      relationType: json['relationType'] as String? ?? 'RELATIVE',
      direction: json['direction'] as String? ?? 'DOWN',
    );
  }
}

class ExpandDirectionResponse {
  const ExpandDirectionResponse({
    required this.sourceId,
    required this.direction,
    required this.nodes,
    required this.edges,
  });

  final String sourceId;
  final String direction;
  final List<ProgressiveGraphNode> nodes;
  final List<ProgressiveGraphEdge> edges;

  factory ExpandDirectionResponse.fromJson(Map<String, dynamic> json) {
    final rawNodes = json['nodes'] as List<dynamic>? ?? const [];
    final rawEdges = json['edges'] as List<dynamic>? ?? const [];
    return ExpandDirectionResponse(
      sourceId: json['sourceId'] as String? ?? '',
      direction: json['direction'] as String? ?? 'DOWN',
      nodes: rawNodes
          .map((e) => ProgressiveGraphNode.fromJson(e as Map<String, dynamic>))
          .toList(),
      edges: rawEdges
          .map((e) => ProgressiveGraphEdge.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
