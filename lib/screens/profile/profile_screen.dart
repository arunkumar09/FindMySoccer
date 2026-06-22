import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/mock_data.dart';
import '../../models/enums.dart';
import '../../models/user_profile.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/league_card.dart';
import '../../widgets/tournament_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final favoriteIds = ref.watch(favoritesProvider);

    final favoriteLeagues = mockLeagues.where((l) => favoriteIds.contains(l.id)).toList();
    final favoriteTournaments =
        mockTournaments.where((t) => favoriteIds.contains(t.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Soccer')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(radius: 28, child: Icon(Icons.person, size: 28)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.firstName.isEmpty ? profile.role.label : profile.firstName,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text('${profile.ageGroup.label} • ${profile.skillLevel.label}'),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _editProfile(context, ref, profile),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('Favorites', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          if (favoriteLeagues.isEmpty && favoriteTournaments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('Save leagues and tournaments to see them here.'),
            ),
          ...favoriteLeagues.map((l) => LeagueCard(
                league: l,
                onTap: () => context.push('/league/${l.id}'),
              )),
          ...favoriteTournaments.map((t) => TournamentCard(
                tournament: t,
                onTap: () => context.push('/tournament/${t.id}'),
              )),
        ],
      ),
    );
  }

  void _editProfile(BuildContext context, WidgetRef ref, UserProfile profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _EditProfileSheet(profile: profile),
    );
  }
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  final UserProfile profile;
  const _EditProfileSheet({required this.profile});

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  late AgeGroup _ageGroup = widget.profile.ageGroup;
  late SkillLevel _skillLevel = widget.profile.skillLevel;
  late final _nameController = TextEditingController(text: widget.profile.firstName);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edit Profile', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'First name'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<AgeGroup>(
            initialValue: _ageGroup,
            decoration: const InputDecoration(labelText: 'Age group'),
            items: AgeGroup.values
                .map((a) => DropdownMenuItem(value: a, child: Text(a.label)))
                .toList(),
            onChanged: (v) => setState(() => _ageGroup = v!),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<SkillLevel>(
            initialValue: _skillLevel,
            decoration: const InputDecoration(labelText: 'Skill level'),
            items: SkillLevel.values
                .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                .toList(),
            onChanged: (v) => setState(() => _skillLevel = v!),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                ref.read(profileProvider.notifier).update((p) => p.copyWith(
                      firstName: _nameController.text,
                      ageGroup: _ageGroup,
                      skillLevel: _skillLevel,
                    ));
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }
}
