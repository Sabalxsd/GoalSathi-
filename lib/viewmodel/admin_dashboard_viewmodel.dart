import 'package:flutter/foundation.dart';

import '../model/admin_user_summary.dart';
import '../model/user_model.dart';
import '../repository/admin_repository.dart';

class AdminDashboardViewModel extends ChangeNotifier {
  AdminDashboardViewModel({AdminRepository? repository})
      : _repository = repository ?? AdminRepository() {
    refresh();
  }

  final AdminRepository _repository;
  bool _isLoading = true;
  bool get isLoading => _isLoading;
  bool _isMutating = false;
  bool get isMutating => _isMutating;
  String? _error;
  String? get error => _error;
  Map<String, int> _overview = const {};
  Map<String, int> get overview => _overview;
  List<AdminUserSummary> _users = const [];
  List<AdminUserSummary> get users => _users;

  Future<void> refresh({UserRole? role}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final values = await Future.wait([
        _repository.getOverview(),
        _repository.getUsers(role: role),
      ]);
      _overview = values[0] as Map<String, int>;
      _users = values[1] as List<AdminUserSummary>;
    } catch (error) {
      _error = 'Could not load platform data. Check backend deployment and connection.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> assignRole(String uid, UserRole role) async {
    return _mutate(() => _repository.setUserRole(uid, role));
  }

  Future<bool> setStatus(String uid, AccountStatus status) async {
    return _mutate(() => _repository.setAccountStatus(uid, status));
  }

  Future<bool> _mutate(Future<void> Function() action) async {
    _isMutating = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      await refresh();
      return true;
    } catch (error) {
      _error = 'The requested admin operation failed. Verify your admin claim and retry.';
      return false;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }
}
