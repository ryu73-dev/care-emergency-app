class AppConstants {
  static const String initialFacilityId = 'carehouse_yamashina';
  static const String initialFacilityName = 'ケアハウス山科';

  static const List<String> departments = ['厨房', '介護', '事務'];
  static const List<String> lifelineTypes = ['電気', '水道', 'ガス', '通信'];
  static const List<String> userRoles = ['一般職員', '施設管理者', 'システム管理者'];
}

enum AlertPriority {
  urgent,
  important,
  normal,
}

extension AlertPriorityX on AlertPriority {
  String get label {
    switch (this) {
      case AlertPriority.urgent:
        return '至急';
      case AlertPriority.important:
        return '重要';
      case AlertPriority.normal:
        return '通常';
    }
  }
}
