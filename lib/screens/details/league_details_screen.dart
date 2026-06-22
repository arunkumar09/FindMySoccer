import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/enums.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/search_provider.dart';

class LeagueDetailsScreen extends ConsumerWidget {
  final String leagueId;
  const LeagueDetailsScreen({super.key, required this.leagueId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final league = ref.watch(leagueByIdProvider(leagueId));
    if (league == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('League not found')),
      );
    }
    final isFavorite = ref.watch(favoritesProvider).contains(league.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(league.name),
        actions: [
          IconButton(
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : null),
            onPressed: () => ref.read(favoritesProvider.notifier).toggle(league.id),
          ),
        ],
      ),
      body: ListView(
        children: [
          Image.network(
            league.imageUrl,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 200,
              color: Colors.green.shade100,
              child: const Icon(Icons.sports_soccer, size: 64, color: Colors.green),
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
                    Text('${league.rating} (${league.reviewCount} reviews)'),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(league.type.label)),
                    Chip(label: Text(league.skillLevel.label)),
                    Chip(label: Text(league.isIndoor ? 'Indoor' : 'Outdoor')),
                    ...league.ageGroups.map((a) => Chip(label: Text(a.label))),
                  ],
                ),
                const SizedBox(height: 16),
                Text('About', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(league.description),
                const SizedBox(height: 16),
                _InfoRow(icon: Icons.location_on, label: '${league.city}, ${league.state}'),
                _InfoRow(icon: Icons.schedule, label: league.schedule),
                _InfoRow(icon: Icons.attach_money, label: '\$${league.cost.toStringAsFixed(0)}'),
                _InfoRow(icon: Icons.email, label: league.contactInfo),
                _InfoRow(icon: Icons.public, label: league.website),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Opening registration for ${league.name}')),
                      );
                    },
                    child: const Text('Register'),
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
