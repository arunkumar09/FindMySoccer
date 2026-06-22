import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/mock_data.dart';
import '../models/league.dart';
import '../models/tournament.dart';
import '../models/search_filters.dart';
import '../utils/distance.dart';
import 'location_provider.dart';

final searchFiltersProvider =
    StateProvider<SearchFilters>((ref) => const SearchFilters());

class LeagueWithDistance {
  final League league;
  final double distanceMiles;
  LeagueWithDistance(this.league, this.distanceMiles);
}

final filteredLeaguesProvider = Provider<List<LeagueWithDistance>>((ref) {
  final filters = ref.watch(searchFiltersProvider);
  final origin = ref.watch(locationProvider);

  final results = mockLeagues
      .map((l) => LeagueWithDistance(
            l,
            milesBetween(origin.latitude, origin.longitude, l.latitude, l.longitude),
          ))
      .where((lw) => lw.distanceMiles <= filters.radiusMiles)
      .where((lw) =>
          filters.ageGroup == null || lw.league.ageGroups.contains(filters.ageGroup))
      .where((lw) =>
          filters.skillLevel == null || lw.league.skillLevel == filters.skillLevel)
      .where((lw) =>
          filters.indoorOnly == null || lw.league.isIndoor == filters.indoorOnly)
      .where((lw) => filters.maxCost == null || lw.league.cost <= filters.maxCost!)
      .where((lw) => filters.query.isEmpty ||
          lw.league.name.toLowerCase().contains(filters.query.toLowerCase()) ||
          lw.league.city.toLowerCase().contains(filters.query.toLowerCase()))
      .toList()
    ..sort((a, b) => a.distanceMiles.compareTo(b.distanceMiles));

  return results;
});

final leagueByIdProvider = Provider.family<League?, String>((ref, id) {
  for (final l in mockLeagues) {
    if (l.id == id) return l;
  }
  return null;
});

class TournamentWithDistance {
  final Tournament tournament;
  final double distanceMiles;
  TournamentWithDistance(this.tournament, this.distanceMiles);
}

final nearbyTournamentsProvider = Provider<List<TournamentWithDistance>>((ref) {
  final origin = ref.watch(locationProvider);
  final now = DateTime.now();

  final results = mockTournaments
      .where((t) => t.endDate.isAfter(now))
      .map((t) => TournamentWithDistance(
            t,
            milesBetween(origin.latitude, origin.longitude, t.latitude, t.longitude),
          ))
      .toList()
    ..sort((a, b) => a.tournament.startDate.compareTo(b.tournament.startDate));

  return results;
});

final tournamentByIdProvider = Provider.family<Tournament?, String>((ref, id) {
  for (final t in mockTournaments) {
    if (t.id == id) return t;
  }
  return null;
});
