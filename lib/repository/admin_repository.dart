import 'package:cloud_functions/cloud_functions.dart';

import '../model/admin_user_summary.dart';
import '../model/user_model.dart';

class AdminRepository {
  AdminRepository({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;

  Future<Map<String, int>> getOverview() async {
    final response = await _functions.httpsCallable('getAdminOverview').call();
    final data = Map<Object?, Object?>.from(response.data as Map);
    return data.map((key, value) => MapEntry(key.toString(), value as int));
  }

  Future<List<AdminUserSummary>> getUsers({UserRole? role}) async {
    final response = await _functions.httpsCallable('getAdminUsers').call({
      if (role != null) 'role': role.name,
      'limit': 100,
    });
    final data = Map<Object?, Object?>.from(response.data as Map);
    final rows = data['users'] as List<Object?>? ?? const [];
    return rows
        .whereType<Map>()
        .map((row) => AdminUserSummary.fromMap(
              Map<Object?, Object?>.from(row),
            ))
        .toList(growable: false);
  }

  Future<void> setUserRole(String uid, UserRole role) async {
    await _functions.httpsCallable('setUserRole').call({
      'uid': uid,
      'role': role.name,
    });
  }

  Future<void> setAccountStatus(String uid, AccountStatus status) async {
    await _functions.httpsCallable('setAccountStatus').call({
      'uid': uid,
      'status': status.name,
    });
  }
}
