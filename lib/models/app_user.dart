class AppUser {
  const AppUser({
    required this.id,
    required this.facilityId,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
  });

  final String id;
  final String facilityId;
  final String name;
  final String email;
  final String role;
  final String department;

  Map<String, dynamic> toMap() {
    return {
      'facilityId': facilityId,
      'name': name,
      'email': email,
      'role': role,
      'department': department,
    };
  }

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      facilityId: map['facilityId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: map['role'] as String? ?? '一般職員',
      department: map['department'] as String? ?? '介護',
    );
  }
}
