import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  player,
  coach,
  admin;

  static UserRole parse(Object? value) {
    return UserRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => throw FormatException('Unknown user role: $value'),
    );
  }
}

enum AccountStatus {
  active,
  suspended;

  static AccountStatus parse(Object? value) {
    return AccountStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => throw FormatException('Unknown account status: $value'),
    );
  }
}

class UserModel {
  const UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    this.jerseyNumber,
    this.preferredFoot,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final UserRole role;
  final AccountStatus status;
  final int? jerseyNumber; // Feature 1.10: Jersey number
  final String? preferredFoot; // Feature 1.10: Preferred foot ('Right', 'Left', 'Both')
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get fullName => '$firstName $lastName'.trim();

  factory UserModel.fromMap(Map<String, dynamic> map, String docId) {
    final uid = map['uid'];
    if (uid != docId) {
      throw const FormatException('Profile UID does not match its document ID.');
    }
    return UserModel(
      uid: docId,
      firstName: map['firstName'] as String? ?? '',
      lastName: map['lastName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      role: UserRole.parse(map['role']),
      status: AccountStatus.parse(map['status']),
      jerseyNumber: map['jerseyNumber'] as int?,
      preferredFoot: map['preferredFoot'] as String? ?? 'Right',
      createdAt: _date(map['createdAt']),
      updatedAt: _date(map['updatedAt']),
    );
  }

  static DateTime? _date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
