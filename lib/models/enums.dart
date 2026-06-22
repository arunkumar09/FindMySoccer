enum AgeGroup { u6, u8, u10, u12, u14, u16, u18, adult, over30, over40 }

extension AgeGroupX on AgeGroup {
  String get label => switch (this) {
        AgeGroup.u6 => 'U6',
        AgeGroup.u8 => 'U8',
        AgeGroup.u10 => 'U10',
        AgeGroup.u12 => 'U12',
        AgeGroup.u14 => 'U14',
        AgeGroup.u16 => 'U16',
        AgeGroup.u18 => 'U18',
        AgeGroup.adult => 'Adult',
        AgeGroup.over30 => 'Over 30',
        AgeGroup.over40 => 'Over 40',
      };

  String get range => switch (this) {
        AgeGroup.u6 => '4-5',
        AgeGroup.u8 => '6-7',
        AgeGroup.u10 => '8-9',
        AgeGroup.u12 => '10-11',
        AgeGroup.u14 => '12-13',
        AgeGroup.u16 => '14-15',
        AgeGroup.u18 => '16-17',
        AgeGroup.adult => '18+',
        AgeGroup.over30 => '30+',
        AgeGroup.over40 => '40+',
      };
}

enum SkillLevel { beginner, intermediate, expert }

extension SkillLevelX on SkillLevel {
  String get label => switch (this) {
        SkillLevel.beginner => 'Beginner',
        SkillLevel.intermediate => 'Intermediate',
        SkillLevel.expert => 'Expert',
      };

  String get description => switch (this) {
        SkillLevel.beginner => 'Recreational, new players',
        SkillLevel.intermediate => 'Club experience, competitive rec',
        SkillLevel.expert => 'Academy, competitive travel, semi-pro',
      };
}

enum UserRole { player, parent, coach }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.player => 'Player',
        UserRole.parent => 'Parent',
        UserRole.coach => 'Coach',
      };
}

enum OpportunityType { league, tournament, academy, pickup }

extension OpportunityTypeX on OpportunityType {
  String get label => switch (this) {
        OpportunityType.league => 'League',
        OpportunityType.tournament => 'Tournament',
        OpportunityType.academy => 'Academy',
        OpportunityType.pickup => 'Pickup Game',
      };
}
