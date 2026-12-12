import 'package:erp_fi/shared/formatters.dart';

enum AppRole {
  admin,
  finance,
  staff;

  static AppRole parse(String? value) {
    return AppRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => AppRole.staff,
    );
  }

  String get label => switch (this) {
    AppRole.admin => 'Admin',
    AppRole.finance => 'Finance',
    AppRole.staff => 'Staff',
  };
}

/// A staff member's login profile (row in `public.profiles`).
class AppProfile {
  const AppProfile({
    required this.id,
    required this.fullName,
    required this.role,
    this.department,
  });

  final String id;
  final String fullName;
  final AppRole role;
  final String? department;

  /// Admin and finance can see and edit every contract, payment and commission.
  bool get isManager => role == AppRole.admin || role == AppRole.finance;

  String get displayName {
    final name = formatPersonName(fullName);
    return name.isEmpty ? 'Staff' : name;
  }

  factory AppProfile.fromMap(Map<String, dynamic> map) {
    return AppProfile(
      id: map['id'] as String,
      fullName: (map['full_name'] as String?) ?? '',
      role: AppRole.parse(map['role'] as String?),
      department: map['department'] as String?,
    );
  }
}
