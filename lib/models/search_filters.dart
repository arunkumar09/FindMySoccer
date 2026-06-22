import 'enums.dart';

class SearchFilters {
  final String query;
  final double radiusMiles;
  final AgeGroup? ageGroup;
  final SkillLevel? skillLevel;
  final bool? indoorOnly;
  final double? maxCost;

  const SearchFilters({
    this.query = '',
    this.radiusMiles = 25,
    this.ageGroup,
    this.skillLevel,
    this.indoorOnly,
    this.maxCost,
  });

  SearchFilters copyWith({
    String? query,
    double? radiusMiles,
    AgeGroup? ageGroup,
    bool clearAgeGroup = false,
    SkillLevel? skillLevel,
    bool clearSkillLevel = false,
    bool? indoorOnly,
    bool clearIndoorOnly = false,
    double? maxCost,
  }) {
    return SearchFilters(
      query: query ?? this.query,
      radiusMiles: radiusMiles ?? this.radiusMiles,
      ageGroup: clearAgeGroup ? null : (ageGroup ?? this.ageGroup),
      skillLevel: clearSkillLevel ? null : (skillLevel ?? this.skillLevel),
      indoorOnly: clearIndoorOnly ? null : (indoorOnly ?? this.indoorOnly),
      maxCost: maxCost ?? this.maxCost,
    );
  }
}
