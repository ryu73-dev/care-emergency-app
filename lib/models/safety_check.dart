class SafetyCheck {
  const SafetyCheck({
    required this.id,
    required this.facilityId,
    required this.userId,
    required this.status,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String facilityId;
  final String userId;
  final String status;
  final String comment;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'facilityId': facilityId,
      'userId': userId,
      'status': status,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
