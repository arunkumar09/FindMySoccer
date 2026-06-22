import 'enums.dart';

class Tournament {
  final String id;
  final String name;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime registrationDeadline;
  final String city;
  final String state;
  final double latitude;
  final double longitude;
  final SkillLevel skillLevel;
  final List<AgeGroup> ageGroups;
  final double cost;
  final String registrationUrl;
  final double rating;
  final int reviewCount;
  final String imageUrl;

  const Tournament({
    required this.id,
    required this.name,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.registrationDeadline,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
    required this.skillLevel,
    required this.ageGroups,
    required this.cost,
    required this.registrationUrl,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
  });

  bool get registrationOpen => DateTime.now().isBefore(registrationDeadline);
}
