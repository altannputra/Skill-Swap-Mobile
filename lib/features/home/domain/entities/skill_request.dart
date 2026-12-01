/// Domain entity for the Reverse Marketplace (Skill Request Board).
class SkillRequest {
  final String id;
  final String title;
  final String category;
  final String requesterName;
  final String requesterFaculty;
  final String preferredTime;
  final int tokenBounty;
  final int offersCount;
  final String avatarUrl;

  const SkillRequest({
    required this.id,
    required this.title,
    required this.category,
    required this.requesterName,
    required this.requesterFaculty,
    required this.preferredTime,
    required this.tokenBounty,
    required this.offersCount,
    required this.avatarUrl,
  });
}
