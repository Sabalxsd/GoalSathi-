import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/auth_viewmodel.dart';

const goalDeep = Color(0xFF06130B);
const goalForest = Color(0xFF1F5C3B);
const goalGreen = Color(0xFF2F7D52);
const goalCream = Color(0xFFF6F0E1);
const goalCoral = Color(0xFFFF6B5E);
const goalCoralLight = Color(0xFFFF9A8B);

class DashboardScaffold extends StatelessWidget {
  const DashboardScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.sections,
  });

  final String title;
  final String subtitle;
  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;
    return Scaffold(
      backgroundColor: goalDeep,
      appBar: AppBar(
        backgroundColor: goalDeep,
        foregroundColor: goalCream,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: context.read<AuthViewModel>().signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              'Hello, ${user?.firstName.isNotEmpty == true ? user!.firstName : 'there'}',
              style: const TextStyle(
                color: goalCream, fontSize: 25, fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(subtitle, style: TextStyle(color: goalCream.withValues(alpha: .68))),
            const SizedBox(height: 22),
            ...sections,
            const SizedBox(height: 24),
            Text(
              user?.email ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(color: goalCream.withValues(alpha: .45), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardSection extends StatelessWidget {
  const DashboardSection({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
        color: goalForest.withValues(alpha: .55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(icon, color: goalCoral),
                const SizedBox(width: 10),
                Text(title,
                    style: const TextStyle(
                      color: goalCream, fontWeight: FontWeight.w800, fontSize: 16,
                    )),
              ]),
              const SizedBox(height: 15),
              child,
            ],
          ),
        ),
      );
}

class EmptyDashboardMessage extends StatelessWidget {
  const EmptyDashboardMessage(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Text(
        message,
        style: TextStyle(color: goalCream.withValues(alpha: .72), height: 1.45),
      );
}

class DashboardMetric extends StatelessWidget {
  const DashboardMetric({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: goalDeep.withValues(alpha: .45),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(
              color: goalCoralLight, fontSize: 22, fontWeight: FontWeight.w800,
            )),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(
              color: goalCream.withValues(alpha: .7), fontSize: 12,
            )),
          ],
        ),
      );
}
