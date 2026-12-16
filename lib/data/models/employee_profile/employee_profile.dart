class EmployeeProfile {
  const EmployeeProfile({required this.personal, this.recognition});

  final Map<String, String> personal;
  final EmployeeRecognition? recognition;

  factory EmployeeProfile.fromJson(Map<String, dynamic> json) {
    final personal = json['personal'];
    if (personal is! Map) throw const FormatException('Missing profile data');
    final recognition = json['recognition'];
    return EmployeeProfile(
      personal: employeeStringFields(Map<String, dynamic>.from(personal)),
      recognition: recognition is Map
          ? EmployeeRecognition.fromJson(Map<String, dynamic>.from(recognition))
          : null,
    );
  }
}

class EmployeeRecognition {
  const EmployeeRecognition({
    required this.thankYou,
    required this.bear,
    required this.stepUp,
    required this.total,
    required this.trend,
    required this.notes,
    this.from,
    this.to,
  });

  final num thankYou;
  final num bear;
  final num stepUp;
  final num total;
  final Map<int, int> trend;
  final List<Map<String, String>> notes;
  final String? from;
  final String? to;

  factory EmployeeRecognition.fromJson(Map<String, dynamic> json) {
    final trend = <int, int>{};
    for (final item in (json['trend'] as List? ?? const []).whereType<Map>()) {
      final month = item['month'];
      final count = item['count'];
      if (month is int &&
          month >= 1 &&
          month <= 12 &&
          count is int &&
          count >= 0) {
        trend[month] = count;
      }
    }
    return EmployeeRecognition(
      thankYou: (json['thankYou'] as num?) ?? 0,
      bear: (json['bear'] as num?) ?? 0,
      stepUp: (json['stepUp'] as num?) ?? 0,
      total: (json['total'] as num?) ?? 0,
      trend: trend,
      notes: (json['notes'] as List? ?? const [])
          .whereType<Map>()
          .map((row) => employeeStringFields(Map<String, dynamic>.from(row)))
          .toList(),
      from: json['from'] as String?,
      to: json['to'] as String?,
    );
  }
}

Map<String, String> employeeStringFields(Map<String, dynamic> json) {
  return {
    for (final entry in json.entries)
      if (entry.value is String && (entry.value as String).trim().isNotEmpty)
        entry.key: (entry.value as String).trim(),
  };
}
