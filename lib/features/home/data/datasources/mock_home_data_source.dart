import '../../domain/entities/user_profile.dart';
import '../../domain/entities/wallet_summary.dart';
import '../../domain/entities/active_session.dart';
import '../../domain/entities/skill_request.dart';
import '../../../../core/widgets/status_badge.dart';

class MockHomeDataSource {
  Future<UserProfile> fetchUserProfile() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return const UserProfile(
      id: 'usr_01',
      name: 'Altan Pramana',
      nim: 'A11.2022.14589',
      campus: 'UDINUS Semarang',
      faculty: 'Ilmu Komputer',
      major: 'Teknik Informatika',
      trustScore: 100,
      badges: ['Verified Scholar', 'Punctual', 'Flutter Pioneer'],
      avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&auto=format&fit=crop',
    );
  }

  Future<WalletSummary> fetchWalletSummary() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return const WalletSummary(
      availableTokens: 2,
      lockedInEscrow: 1,
      totalTaughtSessions: 4,
      totalLearnedSessions: 3,
    );
  }

  Future<ActiveSession?> fetchActiveSession() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return ActiveSession(
      id: 'sess_992',
      bookingCode: 'SWAP-2026-X89',
      skillTitle: 'Clean Architecture & State BLoC',
      category: 'Mobile Programming',
      partnerName: 'Budi Santoso',
      partnerRole: 'Tutor',
      partnerNim: 'A11.2021.13204',
      scheduledAt: DateTime.now().add(const Duration(minutes: 15)),
      durationMinutes: 60,
      meetingMode: MeetingMode.offline,
      locationDetails: 'Perpustakaan Gedung H Lantai 2 (Meja Diskusi 4)',
      status: SessionStatusType.inProgress,
      otpCode: '8492',
      isReadyForAttendance: true,
    );
  }

  Future<List<SkillRequest>> fetchRecentSkillRequests() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return const [
      SkillRequest(
        id: 'req_1',
        title: 'Bantuan Debug Laravel Sanctum & Docker Compose',
        category: 'Backend & DevOps',
        requesterName: 'Sarah Amalia',
        requesterFaculty: 'Sistem Informasi',
        preferredTime: 'Sabtu, 14:00 - 15:30 WIB',
        tokenBounty: 1,
        offersCount: 2,
        avatarUrl: '',
      ),
      SkillRequest(
        id: 'req_2',
        title: 'Persiapan Speaking IELTS / TOEFL ITP',
        category: 'Bahasa Asing',
        requesterName: 'Dimas Wicaksono',
        requesterFaculty: 'Ilmu Budaya',
        preferredTime: 'Minggu Pagi (GMeet)',
        tokenBounty: 1,
        offersCount: 4,
        avatarUrl: '',
      ),
      SkillRequest(
        id: 'req_3',
        title: 'Kalkulus 2: Integral Lipat Dua & Deret Taylor',
        category: 'Sains & Matematika',
        requesterName: 'Nadia Putri',
        requesterFaculty: 'Teknik Elektro',
        preferredTime: 'Senin, 16:30 WIB (Offline)',
        tokenBounty: 1,
        offersCount: 1,
        avatarUrl: '',
      ),
    ];
  }
}
