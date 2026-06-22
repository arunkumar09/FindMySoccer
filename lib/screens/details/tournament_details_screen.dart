import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/enums.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/search_provider.dart';

final _dateFmt = DateFormat('MMMM d, yyyy');

class TournamentDetailsScreen extends ConsumerWidget {
  final String tournamentId;
  const TournamentDetailsScreen({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournament = ref.watch(tournamentByIdProvider(tournamentId));
    if (tournament == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Tournament not found')),
      );
    }
    final isFavorite = ref.watch(favoritesProvider).contains(tournament.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(tournament.name),
        actions: [
          IconButton(
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : null),
            onPressed: () => ref.read(favoritesProvider.notifier).toggle(tournament.id),
          ),
        ],
      ),
      body: ListView(
        children: [
          Image.network(
            tournament.imageUrl,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 200,
              color: Colors.green.shade100,
              child: const Icon(Icons.emoji_events, size: 64, color: Colors.green),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text('${tournament.rating} (${tournament.reviewCount} reviews)'),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(tournament.skillLevel.label)),
                    ...tournament.ageGroups.map((a) => Chip(label: Text(a.label))),
                  ],
                ),
                const SizedBox(height: 16),
                Text('About', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(tournament.description),
                const SizedBox(height: 16),
                _InfoRow(
                  icon: Icons.calendar_today,
                  label:
                      '${_dateFmt.format(tournament.startDate)} - ${_dateFmt.format(tournament.endDate)}',
                ),
                _InfoRow(
                  icon: Icons.event_busy,
                  label: tournament.registrationOpen
                      ? 'Registration closes ${_dateFmt.format(tournament.registrationDeadline)}'
                      : 'Registration closed',
                ),
                _InfoRow(
                    icon: Icons.location_on, label: '${tournament.city}, ${tournament.state}'),
                _InfoRow(
                    icon: Icons.attach_money, label: '\$${tournament.cost.toStringAsFixed(0)}'),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: tournament.registrationOpen
                        ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Opening registration for ${tournament.name}')),
                            );
                          }
                        : null,
                    child: Text(tournament.registrationOpen ? 'Register' : 'Registration Closed'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
