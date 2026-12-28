import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/auth_viewmodel.dart';
import '../authentication/widgets/sign_up.dart';
import '../match_rating/team_match_rating_screen.dart';
import '../match_record/record_match_score_screen.dart';
import '../player_compare/compare_players_screen.dart';
import '../team_management/search_add_player_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final user = authViewModel.currentUser;

    const darkBg = Color(0xFF06130B);
    const cardBg = Color(0xFF14291D);
    const greenAccent = Color(0xFF1F5C3B);
    const coralAccent = Color(0xFFFF6B5E);
    const creamText = Color(0xFFF6F0E1);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Goal Sathi Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: darkBg,
        foregroundColor: creamText,
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authViewModel.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const SignInPage()),
                );
              }
            },
          ),
        ],
      ),
      backgroundColor: darkBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Info Card
              Card(
                color: greenAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: coralAccent,
                        child: Text(
                          user != null && user.firstName.isNotEmpty
                              ? user.firstName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: darkBg,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user != null && user.fullName.isNotEmpty
                                  ? user.fullName
                                  : 'Welcome!',
                              style: const TextStyle(
                                color: creamText,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user?.email ?? 'No email available',
                              style: const TextStyle(
                                color: creamText,
                                fontSize: 14,
                              ),
                            ),
                            if (user != null && user.phone.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                user.phone,
                                style: const TextStyle(
                                  color: creamText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                'TACTICAL TOOLS & FEATURES',
                style: TextStyle(
                  color: coralAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 16),

              // Feature 1: Record Match Score & Upload Sync (Req 2.10 & 4.4)
              _FeatureCard(
                title: 'Record Match Score & Upload Sync',
                subtitle: 'Req 2.10 & 4.4: Record scores & view pending upload entries',
                icon: Icons.cloud_upload,
                accentColor: Colors.amber,
                cardBg: cardBg,
                creamText: creamText,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RecordMatchScoreScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // Feature Card 2: Compare Players
              _FeatureCard(
                title: 'Compare Two Players',
                subtitle: 'Compare stats, pace, shooting, & performance side-by-side',
                icon: Icons.compare_arrows,
                accentColor: coralAccent,
                cardBg: cardBg,
                creamText: creamText,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ComparePlayersScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // Feature Card 3: Search & Add Player to Team
              _FeatureCard(
                title: 'Search & Add Player to Team',
                subtitle: 'Filter squad candidates by position & manage team roster',
                icon: Icons.person_search,
                accentColor: greenAccent,
                cardBg: cardBg,
                creamText: creamText,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SearchAddPlayerScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // Feature Card 4: Team Rating per Match
              _FeatureCard(
                title: 'Team Rating per Match',
                subtitle: 'Track team performance & average player ratings per match',
                icon: Icons.insights,
                accentColor: Colors.lightBlueAccent,
                cardBg: cardBg,
                creamText: creamText,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TeamMatchRatingScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),

              const Text(
                'YOUR MATCHES & STATS',
                style: TextStyle(
                  color: coralAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 16),

              Card(
                color: cardBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.sports_soccer,
                        size: 56,
                        color: greenAccent,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Welcome to Goal Sathi, ${user?.firstName ?? 'User'}!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: creamText,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'All features are active and ready.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color cardBg;
  final Color creamText;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.cardBg,
    required this.creamText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accentColor.withValues(alpha: 0.4), width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accentColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: creamText,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
