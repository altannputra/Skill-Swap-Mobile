import 'package:equatable/equatable.dart';
import 'tutor_skill.dart';

class TutorReviewItem extends Equatable {
  final String learnerName;
  final String learnerNim;
  final double rating;
  final String comment;
  final DateTime date;

  const TutorReviewItem({
    required this.learnerName,
    required this.learnerNim,
    required this.rating,
    required this.comment,
    required this.date,
  });

  @override
  List<Object?> get props => [learnerName, learnerNim, rating, comment, date];
}

/// Profil lengkap Tutor Mahasiswa UDINUS (SKPL-SKW-F02, F03 & D1 `users`).
class TutorProfile extends Equatable {
  final String id;
  final String name;
  final String nim;
  final String faculty;
  final String major;
  final String campus;
  final int trustScore;
  final double rating;
  final int totalSessions;
  final bool isVerified;
  final String bio;
  final List<TutorSkill> skills;
  final int reviewCount;
  final List<TutorReviewItem> recentReviews;

  const TutorProfile({
    required this.id,
    required this.name,
    required this.nim,
    required this.faculty,
    required this.major,
    required this.campus,
    required this.trustScore,
    required this.rating,
    required this.totalSessions,
    required this.isVerified,
    required this.bio,
    required this.skills,
    required this.reviewCount,
    this.recentReviews = const [],
  });

  @override
  List<Object?> get props => [
        id,
        name,
        nim,
        faculty,
        major,
        campus,
        trustScore,
        rating,
        totalSessions,
        isVerified,
        bio,
        skills,
        reviewCount,
        recentReviews,
      ];
}
