import '../entities/session_entity.dart';

enum SessionTabFilter {
  all,
  inProgress,
  scheduled,
  completed,
}

abstract class SessionRepository {
  /// Mengambil daftar semua sesi belajar (SKPL-SKW-F04)
  Future<List<SessionEntity>> getSessions({
    SessionTabFilter filter = SessionTabFilter.all,
    SessionRole? role,
  });

  /// Mengambil detail satu sesi berdasarkan ID
  Future<SessionEntity> getSessionById(String sessionId);

  /// Konfirmasi penerimaan sesi oleh Tutor (SKPL-SKW-F06 SLA 24 jam)
  Future<SessionEntity> confirmSession(String sessionId);

  /// Penolakan sesi oleh Tutor -> 100% Token Refund ke Learner (SKPL-SKW-F06)
  Future<SessionEntity> rejectSession(String sessionId, String reason);

  /// Memulai sesi tatap muka (transisi ke In Progress - SKPL-SKW-F07)
  Future<SessionEntity> startSession(String sessionId);

  /// Ceklis target capaian belajar secara interaktif (SKPL-SKW-F09 Proof of Learning)
  Future<SessionEntity> toggleObjective(String sessionId, int objectiveIndex);

  /// Validasi presensi dua arah via QR/OTP (SKPL-SKW-F08)
  Future<SessionEntity> validateAttendance({
    required String sessionId,
    required String otpOrQrCode,
  });

  /// Memberikan ulasan bintang 1-5 dan memicu pencairan 1 Token Escrow ke Tutor (SKPL-SKW-F10 & F11)
  Future<SessionEntity> submitReview({
    required String sessionId,
    required double rating,
    required String comment,
  });

  /// Menjadwalkan milestone pertemuan lanjutan untuk kelas berseri (Mastery Series)
  Future<SessionEntity> scheduleNextSession({
    required String previousSessionId,
    required DateTime scheduledAt,
    required String meetingSpot,
    required String locationNotes,
  });
}
