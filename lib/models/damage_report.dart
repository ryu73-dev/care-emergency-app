class DamageReport {
  const DamageReport({
    required this.id,
    required this.facilityId,
    required this.reporterId,
    required this.description,
    required this.imageUrl,
    required this.createdAt,
  });

  final String id;
  final String facilityId;
  final String reporterId;
  final String description;
  final String? imageUrl;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'facilityId': facilityId,
      'reporterId': reporterId,
      'description': description,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
