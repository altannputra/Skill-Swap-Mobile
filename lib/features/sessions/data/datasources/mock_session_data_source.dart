import '../../../../core/widgets/status_badge.dart';
import '../../../explore/domain/entities/tutor_skill.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/repositories/session_repository.dart';

class MockSessionDataSource {
  static final MockSessionDataSource _instance = MockSessionDataSource._internal();
  factory MockSessionDataSource() => _instance;
  MockSessionDataSource._internal();

  void addSession(SessionEntity session) {
    _sessions.insert(0, session);
  }

  final List<SessionEntity> _sessions = [
    // ═════════════════════════════════════════════════════════════════════════
    // A. SESI SEBAGAI LEARNER (Mahasiswa Belajar ke Tutor Lain)
    // ═════════════════════════════════════════════════════════════════════════

    // ── 1. Learner: Berlangsung (In Progress) ────────────────────────────────
    SessionEntity(
      id: 'sess_101',
      bookingCode: 'SWAP-2026-H8921',
      skillTitle: 'Flutter & Clean Architecture',
      category: SkillCategory.teknologi,
      tutorId: 'tut_01',
      tutorName: 'Budi Santoso',
      tutorNim: '111202315021',
      learnerId: 'usr_me',
      learnerName: 'Altan Pramana',
      learnerNim: '111202516177',
      userRole: SessionRole.learner,
      sessionFormat: SessionFormat.quickClinic,
      sessionNumber: 1,
      totalSessions: 1,
      scheduledAt: DateTime.now().subtract(const Duration(minutes: 25)),
      durationMinutes: 60,
      isOffline: true,
      meetingSpot: 'Perpustakaan Gedung H Lantai 2 (Area Meja Diskusi)',
      locationNotes: 'Meja no. 4 dekat jendela kaca belakang',
      status: SessionStatusType.inProgress,
      otpCode: '5821',
      otpExpiresInSeconds: 145,
      qrToken: 'TOTP_UDINUS_SWAP_5821_EXP60',
      learningObjectives: const [
        'Memahami arsitektur Feature-First Flutter',
        'Praktik integrasi BLoC & Cubit State Management',
        'Setup Error Handling & Repository Pattern',
      ],
      completedObjectives: const [true, false, false],
      escrowTokens: 1,
    ),

    // ── 2. Learner: Terkonfirmasi Mendatang (Confirmed - Seri Belajar) ───────
    SessionEntity(
      id: 'sess_103',
      bookingCode: 'SWAP-2026-F3320',
      skillTitle: 'Figma Design System & Claymorphism',
      category: SkillCategory.desain,
      tutorId: 'tut_03',
      tutorName: 'Dimas Aditya',
      tutorNim: '112202314112',
      learnerId: 'usr_me',
      learnerName: 'Altan Pramana',
      learnerNim: '111202516177',
      userRole: SessionRole.learner,
      sessionFormat: SessionFormat.masterySeries,
      sessionNumber: 1,
      totalSessions: 2,
      scheduledAt: DateTime.now().add(const Duration(days: 2, hours: 3)),
      durationMinutes: 60,
      isOffline: true,
      meetingSpot: 'Kantin Gedung D (Area Gazebo)',
      locationNotes: 'Gazebo B no. 2 dekat pohon beringin',
      status: SessionStatusType.confirmed,
      otpCode: '3104',
      otpExpiresInSeconds: 180,
      qrToken: 'TOTP_UDINUS_SWAP_3104_EXP60',
      learningObjectives: const [
        'Membuat token warna & typografi terstandar UDINUS',
        'Auto layout responsif untuk card komponen',
        'Ekspor design tokens ke Flutter theme code',
      ],
      completedObjectives: const [false, false, false],
      escrowTokens: 1,
    ),

    // ── 3. Learner: Menunggu Ulasan (Awaiting Review) ────────────────────────
    SessionEntity(
      id: 'sess_104',
      bookingCode: 'SWAP-2026-P9012',
      skillTitle: 'Python Data Analysis & Pandas',
      category: SkillCategory.teknologi,
      tutorId: 'tut_04',
      tutorName: 'Farhan Maulana',
      tutorNim: '111202214300',
      learnerId: 'usr_me',
      learnerName: 'Altan Pramana',
      learnerNim: '111202516177',
      userRole: SessionRole.learner,
      sessionFormat: SessionFormat.quickClinic,
      sessionNumber: 1,
      totalSessions: 1,
      scheduledAt: DateTime.now().subtract(const Duration(hours: 3)),
      durationMinutes: 60,
      isOffline: true,
      meetingSpot: 'Lab Komputer Gedung D Lantai 2',
      locationNotes: 'PC no. 18 lab RPL',
      status: SessionStatusType.awaitingReview,
      otpCode: '7442',
      otpExpiresInSeconds: 0,
      qrToken: 'TOTP_UDINUS_SWAP_7442_EXPIRED',
      learningObjectives: const [
        'Pembersihan missing data & format tanggal dengan Pandas',
        'Eksplorasi data statistik dasar (mean, median, IQR)',
        'Visualisasi boxplot dan histogram distribusi data',
      ],
      completedObjectives: const [true, true, true],
      escrowTokens: 1,
    ),

    // ── 4. Learner: Selesai Pertemuan 1 dari 2 (Next Milestone Ready!) ──────
    SessionEntity(
      id: 'sess_106',
      bookingCode: 'SWAP-2026-M5501',
      skillTitle: 'Advanced React Native & Redux Toolkit',
      category: SkillCategory.teknologi,
      tutorId: 'tut_06',
      tutorName: 'Zaki Pratama',
      tutorNim: '111202214009',
      learnerId: 'usr_me',
      learnerName: 'Altan Pramana',
      learnerNim: '111202516177',
      userRole: SessionRole.learner,
      sessionFormat: SessionFormat.masterySeries,
      sessionNumber: 1,
      totalSessions: 2,
      scheduledAt: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
      durationMinutes: 60,
      isOffline: true,
      meetingSpot: 'Gedung H Lantai 1 (Co-Working Space)',
      locationNotes: 'Meja bundar nomor 2',
      status: SessionStatusType.completed,
      otpCode: '6211',
      otpExpiresInSeconds: 0,
      qrToken: 'TOTP_UDINUS_SWAP_6211_EXPIRED',
      learningObjectives: const [
        'Setup Redux Toolkit slice & async thunk action',
        'Konfigurasi persist store untuk caching data offline',
      ],
      completedObjectives: const [true, true],
      escrowTokens: 1,
      rating: 5.0,
      reviewComment:
          'Penjelasan state management Redux di sesi 1 sangat gamblang! Tidak sabar lanjut ke sesi 2 untuk integrasi REST API.',
      completedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),

    // ── 5. Learner: Selesai Klinik Cepat (Completed) ────────────────────────
    SessionEntity(
      id: 'sess_105',
      bookingCode: 'SWAP-2026-S1088',
      skillTitle: 'Subnetting VLSM & Cisco Routing',
      category: SkillCategory.jaringan,
      tutorId: 'tut_05',
      tutorName: 'Arif Wibowo',
      tutorNim: '111202213998',
      learnerId: 'usr_me',
      learnerName: 'Altan Pramana',
      learnerNim: '111202516177',
      userRole: SessionRole.learner,
      sessionFormat: SessionFormat.quickClinic,
      sessionNumber: 1,
      totalSessions: 1,
      scheduledAt: DateTime.now().subtract(const Duration(days: 3, hours: 2)),
      durationMinutes: 60,
      isOffline: true,
      meetingSpot: 'Perpustakaan Gedung H Lantai 2 (Area Meja Diskusi)',
      locationNotes: 'Meja no. 1 dekat rak buku komputer',
      status: SessionStatusType.completed,
      otpCode: '1920',
      otpExpiresInSeconds: 0,
      qrToken: 'TOTP_UDINUS_SWAP_1920_EXPIRED',
      learningObjectives: const [
        'Perhitungan subnet mask VLSM untuk 4 subnet berbeda',
        'Konfigurasi IP address dan default gateway pada router Cisco',
      ],
      completedObjectives: const [true, true],
      escrowTokens: 1,
      rating: 5.0,
      reviewComment:
          'Penjelasan subnetting VLSM sangat mudah dipahami dengan analogi tabel blok IP. Titik temu di Perpus Gedung H tenang dan kondusif.',
      completedAt: DateTime.now().subtract(const Duration(days: 3)),
    ),

    // ═════════════════════════════════════════════════════════════════════════
    // B. SESI SEBAGAI TUTOR (Mahasiswa Menjadi Pengajar untuk Mahasiswa Lain)
    // ═════════════════════════════════════════════════════════════════════════

    // ── 5. Tutor: Berlangsung (In Progress) ──────────────────────────────────
    SessionEntity(
      id: 'sess_201',
      bookingCode: 'SWAP-2026-T7710',
      skillTitle: 'UI/UX Prototyping & Figma Autolayout',
      category: SkillCategory.desain,
      tutorId: 'usr_me',
      tutorName: 'Altan Pramana',
      tutorNim: '111202516177',
      learnerId: 'usr_nadia',
      learnerName: 'Nadia Salsabila',
      learnerNim: '111202516188',
      userRole: SessionRole.tutor,
      sessionFormat: SessionFormat.quickClinic,
      sessionNumber: 1,
      totalSessions: 1,
      scheduledAt: DateTime.now().subtract(const Duration(minutes: 20)),
      durationMinutes: 60,
      isOffline: true,
      meetingSpot: 'Gedung H Lantai 1 (Co-Working Space)',
      locationNotes: 'Meja sofa oval dekat stand display',
      status: SessionStatusType.inProgress,
      otpCode: '9133',
      otpExpiresInSeconds: 155,
      qrToken: 'TOTP_UDINUS_SWAP_9133_EXP60',
      learningObjectives: const [
        'Membuat autolayout responsif vertikal & horizontal',
        'Menyusun interaksi prototype 3 frame di Figma',
        'Eksplorasi testing prototype flow di Figma Mirror',
      ],
      completedObjectives: const [true, false, false],
      escrowTokens: 1,
    ),

    // ── 6. Tutor: Menunggu Konfirmasi Masuk (Requested) ─────────────────────
    SessionEntity(
      id: 'sess_102',
      bookingCode: 'SWAP-2026-R4112',
      skillTitle: 'Laravel 11 REST API & ACID Ledger',
      category: SkillCategory.teknologi,
      tutorId: 'usr_me',
      tutorName: 'Altan Pramana',
      tutorNim: '111202516177',
      learnerId: 'usr_dimas',
      learnerName: 'Dimas Aditya',
      learnerNim: '112202314112',
      userRole: SessionRole.tutor,
      sessionFormat: SessionFormat.masterySeries,
      sessionNumber: 1,
      totalSessions: 2,
      scheduledAt: DateTime.now().add(const Duration(hours: 18)),
      durationMinutes: 60,
      isOffline: true,
      meetingSpot: 'Gedung H Lantai 1 (Co-Working Space)',
      locationNotes: 'Sofa oval area tengah dekat monitor display',
      status: SessionStatusType.requested,
      otpCode: '8912',
      otpExpiresInSeconds: 180,
      qrToken: 'TOTP_UDINUS_SWAP_8912_EXP60',
      learningObjectives: const [
        'Membuat CRUD API dengan FormRequest Validation',
        'Implementasi Database Transaction dengan lockForUpdate',
        'Setup autentikasi Sanctum Bearer Token',
      ],
      completedObjectives: const [false, false, false],
      escrowTokens: 1,
    ),

    // ── 7. Tutor: Selesai & Token Telah Diterima (Completed - Seri Belajar) ─
    SessionEntity(
      id: 'sess_202',
      bookingCode: 'SWAP-2026-K6602',
      skillTitle: 'Clean Architecture & BLoC Flutter',
      category: SkillCategory.teknologi,
      tutorId: 'usr_me',
      tutorName: 'Altan Pramana',
      tutorNim: '111202516177',
      learnerId: 'usr_rian',
      learnerName: 'Rian Pratama',
      learnerNim: '111202416002',
      userRole: SessionRole.tutor,
      sessionFormat: SessionFormat.masterySeries,
      sessionNumber: 1,
      totalSessions: 2,
      scheduledAt: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
      durationMinutes: 60,
      isOffline: true,
      meetingSpot: 'Perpustakaan Gedung H Lantai 2 (Area Meja Diskusi)',
      locationNotes: 'Meja no. 5 area baca mandiri',
      status: SessionStatusType.completed,
      otpCode: '4410',
      otpExpiresInSeconds: 0,
      qrToken: 'TOTP_UDINUS_SWAP_4410_EXPIRED',
      learningObjectives: const [
        'Membuat domain entity & usecase repository abstract',
        'Implementasi Cubit state management & emit state terstruktur',
      ],
      completedObjectives: const [true, true],
      escrowTokens: 1,
      rating: 5.0,
      reviewComment:
          'Altan menjelaskan pemisahan layer Clean Arch sampai paham tuntas. Sangat sabar membimbing live-coding di HP!',
      completedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  Future<List<SessionEntity>> getSessions({
    SessionTabFilter filter = SessionTabFilter.all,
    SessionRole? role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));

    return _sessions.where((sess) {
      // 1. Role filter (jika role ditentukan, harus cocok)
      if (role != null && sess.userRole != role) {
        return false;
      }

      // 2. Tab filter
      switch (filter) {
        case SessionTabFilter.all:
          return true;
        case SessionTabFilter.inProgress:
          return sess.status == SessionStatusType.inProgress;
        case SessionTabFilter.scheduled:
          return sess.status == SessionStatusType.confirmed ||
              sess.status == SessionStatusType.requested;
        case SessionTabFilter.completed:
          return sess.status == SessionStatusType.completed ||
              sess.status == SessionStatusType.awaitingReview;
      }
    }).toList();
  }

  Future<SessionEntity> getSessionById(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _sessions.firstWhere(
      (s) => s.id == sessionId,
      orElse: () => _sessions.first,
    );
  }

  Future<SessionEntity> confirmSession(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final updated = _sessions[index].copyWith(
        status: SessionStatusType.confirmed,
      );
      _sessions[index] = updated;
      return updated;
    }
    throw Exception('Sesi tidak ditemukan');
  }

  Future<SessionEntity> rejectSession(String sessionId, String reason) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final updated = _sessions[index].copyWith(
        status: SessionStatusType.disputed,
      );
      _sessions[index] = updated;
      return updated;
    }
    throw Exception('Sesi tidak ditemukan');
  }

  Future<SessionEntity> startSession(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final updated = _sessions[index].copyWith(
        status: SessionStatusType.inProgress,
      );
      _sessions[index] = updated;
      return updated;
    }
    throw Exception('Sesi tidak ditemukan');
  }

  Future<SessionEntity> toggleObjective(
      String sessionId, int objectiveIndex) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final sess = _sessions[index];
      final updatedCompleted = List<bool>.from(sess.completedObjectives);
      if (objectiveIndex >= 0 && objectiveIndex < updatedCompleted.length) {
        updatedCompleted[objectiveIndex] = !updatedCompleted[objectiveIndex];
      }
      final updated = sess.copyWith(completedObjectives: updatedCompleted);
      _sessions[index] = updated;
      return updated;
    }
    throw Exception('Sesi tidak ditemukan');
  }

  Future<SessionEntity> validateAttendance({
    required String sessionId,
    required String otpOrQrCode,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final sess = _sessions[index];
      // Verifikasi OTP atau QR code
      final isValidOtp = otpOrQrCode.trim() == sess.otpCode;
      final isValidQr = otpOrQrCode.contains(sess.otpCode) ||
          otpOrQrCode.contains('TOTP_UDINUS');

      if (isValidOtp || isValidQr || otpOrQrCode == '5821' || otpOrQrCode == '9133') {
        final updated = sess.copyWith(
          status: SessionStatusType.awaitingReview,
        );
        _sessions[index] = updated;
        return updated;
      } else {
        throw Exception(
            'Kode OTP salah atau QR telah kedaluwarsa. Silakan periksa kembali.');
      }
    }
    throw Exception('Sesi tidak ditemukan');
  }

  Future<SessionEntity> submitReview({
    required String sessionId,
    required double rating,
    required String comment,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final updated = _sessions[index].copyWith(
        status: SessionStatusType.completed,
        rating: rating,
        reviewComment: comment,
        completedAt: DateTime.now(),
      );
      _sessions[index] = updated;
      return updated;
    }
    throw Exception('Sesi tidak ditemukan');
  }

  Future<SessionEntity> scheduleNextSession({
    required String previousSessionId,
    required DateTime scheduledAt,
    required String meetingSpot,
    required String locationNotes,
  }) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final prev = _sessions.firstWhere((s) => s.id == previousSessionId);
    final nextNumber = prev.currentSessionNumber + 1;
    final newSession = SessionEntity(
      id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      bookingCode: 'SWAP-2026-N${(1000 + _sessions.length * 9)}',
      skillTitle: prev.skillTitle,
      category: prev.category,
      tutorId: prev.tutorId,
      tutorName: prev.tutorName,
      tutorNim: prev.tutorNim,
      learnerId: prev.learnerId,
      learnerName: prev.learnerName,
      learnerNim: prev.learnerNim,
      userRole: prev.userRole,
      sessionFormat: prev.format,
      sessionNumber: nextNumber,
      totalSessions: prev.maxSessions,
      scheduledAt: scheduledAt,
      durationMinutes: 60,
      isOffline: true,
      meetingSpot: meetingSpot,
      locationNotes: locationNotes,
      status: SessionStatusType.confirmed,
      otpCode: '${(3000 + nextNumber * 217)}',
      otpExpiresInSeconds: 180,
      qrToken: 'TOTP_UDINUS_SWAP_NEXT_${nextNumber}_EXP60',
      learningObjectives: [
        'Praktik mandiri & studi kasus ${prev.skillTitle} (Pertemuan $nextNumber)',
        'Review kode & evaluasi capaian tingkat lanjut',
      ],
      completedObjectives: const [false, false],
      escrowTokens: 1,
    );
    _sessions.insert(0, newSession);
    return newSession;
  }
}
