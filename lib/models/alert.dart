import 'package:care_emergency_app/constants/app_constants.dart';

class Alert {
  const Alert({
    required this.id,
    required this.facilityId,
    required this.title,
    required this.message,
    required this.priority,
    required this.department,
    required this.createdBy,
    required this.createdAt,
    required this.readBy,
  });

  final String id;
  final String facilityId;
  final String title;
  final String message;
  final AlertPriority priority;
  final String? department;
  final String createdBy;
  final DateTime createdAt;
  final List<String> readBy;

  Map<String, dynamic> toMap() {
    return {
      'facilityId': facilityId,
      'title': title,
      'message': message,
      'priority': priority.name,
      'department': department,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'readBy': readBy,
    };
  }

  factory Alert.fromMap(String id, Map<String, dynamic> map) {
    return Alert(
      id: id,
      facilityId: map['facilityId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      priority: AlertPriority.values.firstWhere(
        (value) => value.name == map['priority'],
        orElse: () => AlertPriority.normal,
      ),
      department: map['department'] as String?,
      createdBy: map['createdBy'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
      readBy: (map['readBy'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
    );
  }
}
