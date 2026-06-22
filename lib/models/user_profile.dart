import 'enums.dart';

class UserProfile {
  final String firstName;
  final UserRole role;
  final AgeGroup ageGroup;
  final SkillLevel skillLevel;
  final bool locationGranted;
  final bool onboardingComplete;

  const UserProfile({
    this.firstName = '',
    this.role = UserRole.player,
    this.ageGroup = AgeGroup.adult,
    this.skillLevel = SkillLevel.beginner,
    this.locationGranted = false,
    this.onboardingComplete = false,
  });

  UserProfile copyWith({
    String? firstName,
    UserRole? role,
    AgeGroup? ageGroup,
    SkillLevel? skillLevel,
    bool? locationGranted,
    bool? onboardingComplete,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      role: role ?? this.role,
      ageGroup: ageGroup ?? this.ageGroup,
      skillLevel: skillLevel ?? this.skillLevel,
      locationGranted: locationGranted ?? this.locationGranted,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }

  Map<String, dynamic> toMap() => {
        'firstName': firstName,
        'role': role.index,
        'ageGroup': ageGroup.index,
        'skillLevel': skillLevel.index,
        'locationGranted': locationGranted,
        'onboardingComplete': onboardingComplete,
      };

  factory UserProfile.fromMap(Map<dynamic, dynamic> map) => UserProfile(
        firstName: map['firstName'] as String? ?? '',
        role: UserRole.values[map['role'] as int? ?? 0],
        ageGroup: AgeGroup.values[map['ageGroup'] as int? ?? 7],
        skillLevel: SkillLevel.values[map['skillLevel'] as int? ?? 0],
        locationGranted: map['locationGranted'] as bool? ?? false,
        onboardingComplete: map['onboardingComplete'] as bool? ?? false,
      );
}
