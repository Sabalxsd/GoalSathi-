import 'user_model.dart';

class AdminUserSummary {
  const AdminUserSummary({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.status,
  });

  final String uid;
  final String fullName;
  final String email;
  final UserRole role;
  final AccountStatus status;

  factory AdminUserSummary.fromMap(Map<Object?, Object?> map) {
    return AdminUserSummary(
      uid: map['uid'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: UserRole.parse(map['role']),
      status: AccountStatus.parse(map['status']),
    );
  }
}
