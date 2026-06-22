import 'enums.dart';

class League {
  final String id;
  final String name;
  final String description;
  final OpportunityType type;
  final String city;
  final String state;
  final double latitude;
  final double longitude;
  final SkillLevel skillLevel;
  final List<AgeGroup> ageGroups;
  final double cost;
  final String website;
  final String registrationUrl;
  final bool isIndoor;
  final double rating;
  final int reviewCount;
  final String imageUrl;
  final String schedule;
  final String contactInfo;

  const League({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
    required this.skillLevel,
    required this.ageGroups,
    required this.cost,
    required this.website,
    required this.registrationUrl,
    required this.isIndoor,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    required this.schedule,
    required this.contactInfo,
  });
}
