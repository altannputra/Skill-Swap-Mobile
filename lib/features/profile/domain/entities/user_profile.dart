import 'package:equatable/equatable.dart';
import 'package:skill_swap/features/explore/domain/entities/tutor_skill.dart';

class UserProfile extends Equatable {
  final String id;
  final String name;
  final String nim;
  final String email;
  final String faculty;
  final String major;
  final String campus;
  final String bio;
  final int trustScore; // Default: 100
  final int sessionsCompleted;
  final int teachingHours;
  final int learningHours;
  final String avatarSeed;
  final List<TutorSkill> teachingSkills;
  final List<String> favoriteMeetingSpots;
  final DateTime joinedDate;

  const UserProfile({
    required this.id,
    required this.name,
    required this.nim,
    required this.email,
    required this.faculty,
    required this.major,
    required this.campus,
    required this.bio,
    this.trustScore = 100,
    this.sessionsCompleted = 14,
    this.teachingHours = 8,
    this.learningHours = 6,
    required this.avatarSeed,
    required this.teachingSkills,
    required this.favoriteMeetingSpots,
    required this.joinedDate,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? nim,
    String? email,
    String? faculty,
    String? major,
    String? campus,
    String? bio,
    int? trustScore,
    int? sessionsCompleted,
    int? teachingHours,
    int? learningHours,
    String? avatarSeed,
    List<TutorSkill>? teachingSkills,
    List<String>? favoriteMeetingSpots,
    DateTime? joinedDate,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      nim: nim ?? this.nim,
      email: email ?? this.email,
      faculty: faculty ?? this.faculty,
      major: major ?? this.major,
      campus: campus ?? this.campus,
      bio: bio ?? this.bio,
      trustScore: trustScore ?? this.trustScore,
      sessionsCompleted: sessionsCompleted ?? this.sessionsCompleted,
      teachingHours: teachingHours ?? this.teachingHours,
      learningHours: learningHours ?? this.learningHours,
      avatarSeed: avatarSeed ?? this.avatarSeed,
      teachingSkills: teachingSkills ?? this.teachingSkills,
      favoriteMeetingSpots: favoriteMeetingSpots ?? this.favoriteMeetingSpots,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        nim,
        email,
        faculty,
        major,
        campus,
        bio,
        trustScore,
        sessionsCompleted,
        teachingHours,
        learningHours,
        avatarSeed,
        teachingSkills,
        favoriteMeetingSpots,
        joinedDate,
      ];
}
