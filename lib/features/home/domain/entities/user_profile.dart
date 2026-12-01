enum UserRole {
  learner,
  tutor,
}

/// Domain Entity representing the authenticated student.
class UserProfile {
  final String id;
  final String name;
  final String nim;
  final String campus;
  final String faculty;
  final String major;
  final int trustScore;
  final List<String> badges;
  final String avatarUrl;
  final bool hasOfferedSkill;

  const UserProfile({
    required this.id,
    required this.name,
    required this.nim,
    required this.campus,
    required this.faculty,
    required this.major,
    required this.trustScore,
    required this.badges,
    required this.avatarUrl,
    this.hasOfferedSkill = true,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? nim,
    String? campus,
    String? faculty,
    String? major,
    int? trustScore,
    List<String>? badges,
    String? avatarUrl,
    bool? hasOfferedSkill,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      nim: nim ?? this.nim,
      campus: campus ?? this.campus,
      faculty: faculty ?? this.faculty,
      major: major ?? this.major,
      trustScore: trustScore ?? this.trustScore,
      badges: badges ?? this.badges,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      hasOfferedSkill: hasOfferedSkill ?? this.hasOfferedSkill,
    );
  }
}
