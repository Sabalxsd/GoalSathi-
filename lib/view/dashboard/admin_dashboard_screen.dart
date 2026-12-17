import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../model/admin_user_summary.dart';
import '../../model/user_model.dart';
import '../../viewmodel/admin_dashboard_viewmodel.dart';
import '../widgets/app_loading_indicator.dart';
import 'dashboard_components.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _search = TextEditingController();
  UserRole? _roleFilter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminDashboardViewModel>();
    final query = _search.text.trim().toLowerCase();
    final users = vm.users.where((user) {
      final matchesRole = _roleFilter == null || user.role == _roleFilter;
      final matchesText = query.isEmpty ||
          user.fullName.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.uid.toLowerCase().contains(query);
      return matchesRole && matchesText;
    }).toList();

    return DashboardScaffold(
      title: 'Platform admin',
      subtitle: 'Platform health and account administration',
      sections: [
        DashboardSection(
          title: 'Platform overview',
          icon: Icons.dashboard_outlined,
          child: Wrap(spacing: 10, runSpacing: 10, children: [
            DashboardMetric(label: 'Users', value: '${vm.overview['users'] ?? '—'}'),
            DashboardMetric(label: 'Players', value: '${vm.overview['players'] ?? '—'}'),
            DashboardMetric(label: 'Coaches', value: '${vm.overview['coaches'] ?? '—'}'),
            DashboardMetric(label: 'Teams', value: '${vm.overview['teams'] ?? '—'}'),
            DashboardMetric(label: 'Active', value: '${vm.overview['active'] ?? '—'}'),
            DashboardMetric(label: 'Suspended', value: '${vm.overview['suspended'] ?? '—'}'),
          ]),
        ),
        DashboardSection(
          title: 'User management',
          icon: Icons.manage_accounts_outlined,
          child: Column(children: [
            Row(children: [
              Expanded(child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search name, email or UID',
                  prefixIcon: Icon(Icons.search),
                ),
              )),
              const SizedBox(width: 8),
              DropdownButton<UserRole?>(
                value: _roleFilter,
                hint: const Text('All roles'),
                items: [
                  const DropdownMenuItem<UserRole?>(value: null, child: Text('All')),
                  ...UserRole.values.map((role) => DropdownMenuItem(
                    value: role, child: Text(role.name.toUpperCase()),
                  )),
                ],
                onChanged: (value) async {
                  setState(() => _roleFilter = value);
                  await vm.refresh(role: value);
                },
              ),
            ]),
            const SizedBox(height: 10),
            if (vm.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: AppLoadingIndicator(width: 100, height: 100),
                ),
              )
            else if (vm.users.isEmpty)
              const EmptyDashboardMessage('No registered users were returned.')
            else if (users.isEmpty)
              const EmptyDashboardMessage('No users match this search.')
            else
              ...users.map((user) => _AdminUserRow(
                    user: user,
                    busy: vm.isMutating,
                    onRoleChanged: (role) => vm.assignRole(user.uid, role),
                    onStatusChanged: (status) => vm.setStatus(user.uid, status),
                  )),
            if (vm.error != null) ...[
              const SizedBox(height: 8),
              Text(vm.error!, style: const TextStyle(color: goalCoralLight)),
              TextButton(
                onPressed: () => vm.refresh(role: _roleFilter),
                child: const Text('Retry'),
              ),
            ],
          ]),
        ),
        const DashboardSection(
          title: 'Team and moderation',
          icon: Icons.gavel_outlined,
          child: EmptyDashboardMessage(
            'Team registration review, reported content and audit history are recorded by the trusted backend. These review screens are not yet connected.',
          ),
        ),
        const DashboardSection(
          title: 'Security',
          icon: Icons.security_outlined,
          child: EmptyDashboardMessage(
            'Admin operations are enforced by callable Cloud Functions using Firebase ID token custom claims.',
          ),
        ),
      ],
    );
  }
}

class _AdminUserRow extends StatelessWidget {
  const _AdminUserRow({
    required this.user,
    required this.busy,
    required this.onRoleChanged,
    required this.onStatusChanged,
  });

  final AdminUserSummary user;
  final bool busy;
  final Future<bool> Function(UserRole) onRoleChanged;
  final Future<bool> Function(AccountStatus) onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: goalDeep.withValues(alpha: .4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        const CircleAvatar(
          backgroundColor: goalGreen,
          child: Icon(Icons.person, color: goalCream),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.fullName.isEmpty ? user.uid : user.fullName,
                style: const TextStyle(color: goalCream, fontWeight: FontWeight.w700)),
            Text(user.email, style: TextStyle(
              color: goalCream.withValues(alpha: .65), fontSize: 12,
            )),
            Text('${user.role.name} · ${user.status.name}',
                style: const TextStyle(color: goalCoralLight, fontSize: 12)),
          ],
        )),
        PopupMenuButton<String>(
          enabled: !busy,
          onSelected: (action) {
            if (action.startsWith('role:')) {
              final role = UserRole.values.byName(action.substring(5));
              onRoleChanged(role);
            } else {
              final status = AccountStatus.values.byName(action.substring(7));
              onStatusChanged(status);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'role:player', child: Text('Set player role')),
            const PopupMenuItem(value: 'role:coach', child: Text('Set coach role')),
            const PopupMenuItem(value: 'role:admin', child: Text('Set admin role')),
            const PopupMenuDivider(),
            PopupMenuItem(
              value: 'status:active',
              child: Text(user.status == AccountStatus.active
                  ? 'Account active' : 'Reactivate account'),
            ),
            PopupMenuItem(
              value: 'status:suspended',
              child: Text(user.status == AccountStatus.suspended
                  ? 'Account suspended' : 'Suspend account'),
            ),
          ],
          child: const Icon(Icons.more_vert, color: goalCream),
        ),
      ]),
    );
  }
}
