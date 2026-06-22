import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'profile_provider.dart';
import 'search_provider.dart';

final recommendedLeaguesProvider = Provider<List<LeagueWithDistance>>((ref) {
  final profile = ref.watch(profileProvider);
  final all = ref.watch(filteredLeaguesProvider);

  final matches = all
      .where((lw) =>
          lw.league.skillLevel == profile.skillLevel &&
          lw.league.ageGroups.contains(profile.ageGroup))
      .toList();

  if (matches.isNotEmpty) return matches;

  // Fall back to skill-level match only, then nearest overall.
  final skillMatches =
      all.where((lw) => lw.league.skillLevel == profile.skillLevel).toList();
  return skillMatches.isNotEmpty ? skillMatches : all;
});
