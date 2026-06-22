import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../models/enums.dart';
import '../../models/search_filters.dart';
import '../../providers/location_provider.dart';
import '../../providers/search_provider.dart';
import '../../widgets/league_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  bool _showMap = false;

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(searchFiltersProvider);
    final results = ref.watch(filteredLeaguesProvider);
    final origin = ref.watch(locationProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: const InputDecoration(
            hintText: 'Search leagues, tournaments...',
            border: InputBorder.none,
          ),
          onChanged: (q) => ref.read(searchFiltersProvider.notifier).state =
              filters.copyWith(query: q),
        ),
        actions: [
          IconButton(
            icon: Icon(_showMap ? Icons.list : Icons.map),
            onPressed: () => setState(() => _showMap = !_showMap),
          ),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(filters: filters),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('${results.length} results within ${filters.radiusMiles.toInt()} mi'),
            ),
          ),
          Expanded(
            child: _showMap
                ? _MapView(
                    origin: origin,
                    results: results,
                    onTapLeague: (id) => context.push('/league/$id'),
                  )
                : results.isEmpty
                    ? const Center(child: Text('No results. Try adjusting filters.'))
                    : ListView(
                        children: results
                            .map((lw) => LeagueCard(
                                  league: lw.league,
                                  distanceMiles: lw.distanceMiles,
                                  onTap: () => context.push('/league/${lw.league.id}'),
                                ))
                            .toList(),
                      ),
          ),
        ],
      ),
    );
  }
}

class _MapView extends StatelessWidget {
  final LatLng origin;
  final List<LeagueWithDistance> results;
  final ValueChanged<String> onTapLeague;

  const _MapView({required this.origin, required this.results, required this.onTapLeague});

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(initialCenter: origin, initialZoom: 10),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.findmysoccer.find_my_soccer',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: origin,
              width: 36,
              height: 36,
              child: const Icon(Icons.my_location, color: Colors.blue),
            ),
            ...results.map((lw) => Marker(
                  point: LatLng(lw.league.latitude, lw.league.longitude),
                  width: 40,
                  height: 40,
                  child: GestureDetector(
                    onTap: () => onTapLeague(lw.league.id),
                    child: const Icon(Icons.location_on, color: Colors.red, size: 36),
                  ),
                )),
          ],
        ),
      ],
    );
  }
}

class _FilterBar extends ConsumerWidget {
  final SearchFilters filters;
  const _FilterBar({required this.filters});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(searchFiltersProvider.notifier);

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _FilterChipMenu<double>(
            label: '${filters.radiusMiles.toInt()} mi',
            options: const [10, 25, 50, 100],
            optionLabel: (v) => '$v mi',
            onSelected: (v) => notifier.state = filters.copyWith(radiusMiles: v),
          ),
          const SizedBox(width: 8),
          _FilterChipMenu<AgeGroup?>(
            label: filters.ageGroup?.label ?? 'Age',
            options: [null, ...AgeGroup.values],
            optionLabel: (v) => v?.label ?? 'Any age',
            onSelected: (v) => v == null
                ? notifier.state = filters.copyWith(clearAgeGroup: true)
                : notifier.state = filters.copyWith(ageGroup: v),
          ),
          const SizedBox(width: 8),
          _FilterChipMenu<SkillLevel?>(
            label: filters.skillLevel?.label ?? 'Skill',
            options: [null, ...SkillLevel.values],
            optionLabel: (v) => v?.label ?? 'Any skill',
            onSelected: (v) => v == null
                ? notifier.state = filters.copyWith(clearSkillLevel: true)
                : notifier.state = filters.copyWith(skillLevel: v),
          ),
          const SizedBox(width: 8),
          _FilterChipMenu<bool?>(
            label: filters.indoorOnly == null
                ? 'Indoor/Outdoor'
                : (filters.indoorOnly! ? 'Indoor' : 'Outdoor'),
            options: const [null, true, false],
            optionLabel: (v) => v == null ? 'Any' : (v ? 'Indoor' : 'Outdoor'),
            onSelected: (v) => v == null
                ? notifier.state = filters.copyWith(clearIndoorOnly: true)
                : notifier.state = filters.copyWith(indoorOnly: v),
          ),
        ],
      ),
    );
  }
}

class _FilterChipMenu<T> extends StatelessWidget {
  final String label;
  final List<T> options;
  final String Function(T) optionLabel;
  final ValueChanged<T> onSelected;

  const _FilterChipMenu({
    required this.label,
    required this.options,
    required this.optionLabel,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      onSelected: onSelected,
      itemBuilder: (context) => options
          .map((o) => PopupMenuItem<T>(value: o, child: Text(optionLabel(o))))
          .toList(),
      child: Chip(
        label: Text(label),
        avatar: const Icon(Icons.arrow_drop_down, size: 18),
      ),
    );
  }
}
