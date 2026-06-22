import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/enums.dart';
import '../../providers/profile_provider.dart';
import '../../providers/recommendations_provider.dart';
import '../../providers/search_provider.dart';
import '../../widgets/league_card.dart';
import '../../widgets/tournament_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final nearbyLeagues = ref.watch(filteredLeaguesProvider).take(5).toList();
    final upcomingTournaments = ref.watch(nearbyTournamentsProvider).take(3).toList();
    final recommended = ref.watch(recommendedLeaguesProvider).take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('FindMySoccer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: _SearchBar(onTap: () => context.go('/search')),
          ),
          if (profile.firstName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(
                'Welcome back, ${profile.firstName}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          _SectionHeader(
            title: 'Nearby Leagues & Programs',
            onSeeAll: () => context.go('/search'),
          ),
          if (nearbyLeagues.isEmpty)
            const _EmptyHint(text: 'No leagues found nearby. Try widening your search radius.')
          else
            ...nearbyLeagues.map((lw) => LeagueCard(
                  league: lw.league,
                  distanceMiles: lw.distanceMiles,
                  onTap: () => context.push('/league/${lw.league.id}'),
                )),
          _SectionHeader(
            title: 'Upcoming Tournaments',
            onSeeAll: () => context.go('/search'),
          ),
          if (upcomingTournaments.isEmpty)
            const _EmptyHint(text: 'No upcoming tournaments nearby.')
          else
            ...upcomingTournaments.map((tw) => TournamentCard(
                  tournament: tw.tournament,
                  distanceMiles: tw.distanceMiles,
                  onTap: () => context.push('/tournament/${tw.tournament.id}'),
                )),
          _SectionHeader(
            title: 'Because you play ${profile.skillLevel.label} ${profile.ageGroup.label}',
          ),
          if (recommended.isEmpty)
            const _EmptyHint(text: 'Update your profile to get personalized recommendations.')
          else
            ...recommended.map((lw) => LeagueCard(
                  league: lw.league,
                  distanceMiles: lw.distanceMiles,
                  onTap: () => context.push('/league/${lw.league.id}'),
                )),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchBar({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.search),
              SizedBox(width: 12),
              Text('Search leagues, tournaments, academies...'),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (onSeeAll != null)
            TextButton(onPressed: onSeeAll, child: const Text('See all')),
        ],
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}
