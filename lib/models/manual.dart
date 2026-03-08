class Manual {
  const Manual({
    required this.id,
    required this.facilityId,
    required this.title,
    required this.content,
    required this.contact,
  });

  final String id;
  final String facilityId;
  final String title;
  final String content;
  final String contact;

  Map<String, dynamic> toMap() {
    return {
      'facilityId': facilityId,
      'title': title,
      'content': content,
      'contact': contact,
    };
  }
}
