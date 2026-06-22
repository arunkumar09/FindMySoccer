import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_store.dart';
import '../models/user_profile.dart';

class ProfileNotifier extends StateNotifier<UserProfile> {
  ProfileNotifier() : super(_load());

  static UserProfile _load() {
    final box = LocalStore.profileBox;
    final raw = box.get('profile');
    if (raw == null) return const UserProfile();
    return UserProfile.fromMap(raw as Map);
  }

  void _persist() => LocalStore.profileBox.put('profile', state.toMap());

  void setFirstName(String name) {
    state = state.copyWith(firstName: name);
    _persist();
  }

  void update(UserProfile Function(UserProfile) updater) {
    state = updater(state);
    _persist();
  }

  void completeOnboarding() {
    state = state.copyWith(onboardingComplete: true);
    _persist();
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, UserProfile>(
  (ref) => ProfileNotifier(),
);
