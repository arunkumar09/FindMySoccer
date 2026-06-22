import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/enums.dart';
import '../models/tournament.dart';
import '../providers/favorites_provider.dart';

final _dateFmt = DateFormat('MMM d');

class TournamentCard extends ConsumerWidget {
  final Tournament tournament;
  final double? distanceMiles;
  final VoidCallback onTap;

  const TournamentCard({
    super.key,
    required this.tournament,
    required this.onTap,
    this.distanceMiles,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoritesProvider).contains(tournament.id);
    final ageLabel = tournament.ageGroups.map((a) => a.label).join('-');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tournament.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : null,
                    ),
                    onPressed: () =>
                        ref.read(favoritesProvider.notifier).toggle(tournament.id),
                  ),
                ],
              ),
              Text(
                '${_dateFmt.format(tournament.startDate)} - ${_dateFmt.format(tournament.endDate)}'
                ' • ${tournament.city}, ${tournament.state}'
                '${distanceMiles != null ? ' • ${distanceMiles!.toStringAsFixed(1)} mi' : ''}',
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                children: [
                  Chip(
                    label: Text(ageLabel),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  Chip(
                    label: Text(tournament.skillLevel.label),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  Chip(
                    label: Text(tournament.registrationOpen
                        ? 'Reg. closes ${_dateFmt.format(tournament.registrationDeadline)}'
                        : 'Registration closed'),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    backgroundColor:
                        tournament.registrationOpen ? null : Colors.grey.shade300,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
