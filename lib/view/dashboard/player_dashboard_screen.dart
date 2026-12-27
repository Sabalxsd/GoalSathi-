import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/auth_viewmodel.dart';
import '../../viewmodel/player_dashboard_viewmodel.dart';
import '../widgets/app_loading_indicator.dart';
import 'dashboard_components.dart';

class PlayerDashboardScreen extends StatefulWidget {
  const PlayerDashboardScreen({super.key});

  @override
  State<PlayerDashboardScreen> createState() => _PlayerDashboardScreenState();
}

class _PlayerDashboardScreenState extends State<PlayerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = context.read<AuthViewModel>().currentUser;
      if (profile != null) {
        context.read<PlayerDashboardViewModel>().initializeStatsVisibility(
          profile.statsVisibility,
        );
        context.read<PlayerDashboardViewModel>().load(profile.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AuthViewModel>().currentUser;
    final stats = context.watch<PlayerDashboardViewModel>();
    return DashboardScaffold(
      title: 'Player',
      subtitle: 'Your football profile and performance',
      sections: [
        DashboardSection(
          title: 'Player profile',
          icon: Icons.person_outline,
          child: Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: goalCoral,
                child: Icon(Icons.sports_soccer, color: goalDeep, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile?.fullName ?? 'Player',
                      style: const TextStyle(
                        color: goalCream,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile?.email ?? '',
                      style: TextStyle(color: goalCream.withValues(alpha: .7)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stats.teamNames.isEmpty
                          ? 'Team: not recorded'
                          : 'Team: ${stats.teamNames.join(', ')}',
                      style: TextStyle(
                        color: goalCream.withValues(alpha: .55),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        DashboardSection(
          title: 'Performance overview',
          icon: Icons.insights_outlined,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              DashboardMetric(label: 'Goals', value: '${stats.goals}'),
              DashboardMetric(label: 'Assists', value: '${stats.assists}'),
              DashboardMetric(label: 'Minutes', value: '${stats.minutes}'),
              DashboardMetric(
                label: 'Avg rating',
                value: stats.matches.isEmpty
                    ? '—'
                    : stats.averageRating.toStringAsFixed(1),
              ),
            ],
          ),
        ),
        DashboardSection(
          title: 'Match history and ratings',
          icon: Icons.sports_soccer,
          child: stats.isLoading
              ? const Center(
                  child: AppLoadingIndicator(width: 100, height: 100),
                )
              : stats.error != null
              ? Column(
                  children: [
                    EmptyDashboardMessage(stats.error!),
                    TextButton(
                      onPressed: stats.retry,
                      child: const Text('Retry'),
                    ),
                  ],
                )
              : stats.matches.isEmpty
              ? const EmptyDashboardMessage(
                  'Match ratings and personal statistics will appear here when your coach records your performance.',
                )
              : Column(
                  children: stats.matches
                      .take(10)
                      .map(
                        (match) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            match.teamName,
                            style: const TextStyle(color: goalCream),
                          ),
                          subtitle: Text(
                            match.matchDate
                                    ?.toLocal()
                                    .toString()
                                    .split(' ')
                                    .first ??
                                'Match date unavailable',
                            style: TextStyle(
                              color: goalCream.withValues(alpha: .6),
                            ),
                          ),
                          trailing: Text(
                            '★ ${match.rating.toStringAsFixed(1)}   ${match.goals}G  ${match.assists}A',
                            style: const TextStyle(
                              color: goalCoralLight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        DashboardSection(
          title: 'Choose who can see my stats',
          icon: Icons.lock_outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Control who can view your match statistics.'),
              const SizedBox(height: 8),
              DropdownButton<String>(
                isExpanded: true,
                value: stats.statsVisibility,
                items: const [
                  DropdownMenuItem(
                    value: 'private',
                    child: Text('Only me and my coaches'),
                  ),
                  DropdownMenuItem(
                    value: 'team',
                    child: Text('My team members and coaches'),
                  ),
                  DropdownMenuItem(
                    value: 'public',
                    child: Text('Anyone signed in'),
                  ),
                ],
                onChanged: profile == null
                    ? null
                    : (value) async {
                        if (value == null) return;
                        final saved = await stats.setStatsVisibility(
                          profile.uid,
                          value,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                saved
                                    ? 'Stats visibility updated.'
                                    : 'Could not update privacy setting.',
                              ),
                            ),
                          );
                        }
                      },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
