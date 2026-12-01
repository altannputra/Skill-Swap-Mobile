import 'package:equatable/equatable.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../explore/domain/entities/tutor_skill.dart';

enum SessionRole {
  learner,
  tutor,
}

enum SessionFormat {
  quickClinic,   // 1 Jam (1 Pertemuan) - Tanya jawab / bugfix / review instan
  masterySeries, // 2-3 Jam (2-3 Pertemuan) - Kurikulum bertahap per-milestone
}

/// Entitas utama Sesi Belajar Kampus (SKPL-SKW-F04, F06, F07, F08, F09, F11).
class SessionEntity extends Equatable {
  final String id;
  final String bookingCode;
  final String skillTitle;
  final SkillCategory category;
  final String tutorId;
  final String tutorName;
  final String tutorNim;
  final String learnerId;
  final String learnerName;
  final String learnerNim;
  final SessionRole userRole; // Peran pengguna saat ini dalam sesi ini
  final SessionFormat? sessionFormat; // Format kelas: Klinik Cepat vs Seri Kurikulum (nullable for hot-reload resilience)
  final DateTime scheduledAt;
  final int? durationMinutes;
  final bool isOffline;
  final String meetingSpot; // 4 titik temu resmi kampus UDINUS
  final String locationNotes; // Meja spesifik
  final SessionStatusType status;
  final String otpCode; // 4-digit OTP fallback
  final int? otpExpiresInSeconds; // Countdown OTP (180s)
  final String qrToken; // Dynamic QR TOTP payload (refresh tiap 60s)
  final List<String> learningObjectives;
  final List<bool> completedObjectives;
  final int? escrowTokens;
  final int? sessionNumber; // Sesi ke-n (contoh: Pertemuan 1)
  final int? totalSessions; // Total pertemuan yang disepakati (contoh: 1 atau 3)
  final double? rating;
  final String? reviewComment;
  final DateTime? completedAt;

  const SessionEntity({
    required this.id,
    required this.bookingCode,
    required this.skillTitle,
    required this.category,
    required this.tutorId,
    required this.tutorName,
    required this.tutorNim,
    required this.learnerId,
    required this.learnerName,
    required this.learnerNim,
    required this.userRole,
    this.sessionFormat = SessionFormat.quickClinic,
    required this.scheduledAt,
    this.durationMinutes = 60,
    required this.isOffline,
    required this.meetingSpot,
    required this.locationNotes,
    required this.status,
    required this.otpCode,
    this.otpExpiresInSeconds = 180,
    required this.qrToken,
    required this.learningObjectives,
    required this.completedObjectives,
    this.escrowTokens = 1,
    this.sessionNumber = 1,
    this.totalSessions = 1,
    this.rating,
    this.reviewComment,
    this.completedAt,
  });

  int get currentSessionNumber => sessionNumber ?? 1;
  int get maxSessions => totalSessions ?? 1;
  int get duration => durationMinutes ?? 60;
  int get tokens => escrowTokens ?? 1;
  int get otpExpiry => otpExpiresInSeconds ?? 180;

  /// Format sesi dengan fallback aman (aman dari hot reload null heap issue)
  SessionFormat get format =>
      sessionFormat ??
      (maxSessions > 1
          ? SessionFormat.masterySeries
          : SessionFormat.quickClinic);

  /// Apakah kelas ini merupakan seri kurikulum berseri (lebih dari 1 sesi)
  bool get isMultiSession => maxSessions > 1 || format == SessionFormat.masterySeries;

  /// Apakah masih ada pertemuan lanjutan yang belum dijadwalkan
  bool get hasNextSession => isMultiSession && currentSessionNumber < maxSessions;

  /// Label badge pertemuan selanjutnya
  String get nextSessionBadge => 'Pertemuan ${currentSessionNumber + 1} dari $maxSessions';

  /// Label format sesi untuk UI chip
  String get formatLabel => isMultiSession ? 'Seri Belajar' : 'Klinik Cepat';

  /// Label jumlah pertemuan (misal: "Pertemuan 1 dari 1" atau "Pertemuan 2 dari 3")
  String get sessionNumberBadge =>
      'Pertemuan $currentSessionNumber dari $maxSessions';

  /// Persentase capaian belajar yang telah diceklis
  double get progressPercentage {
    if (learningObjectives.isEmpty) return 0.0;
    final done = completedObjectives.where((c) => c).length;
    return done / learningObjectives.length;
  }

  /// Apakah semua capaian belajar sudah diceklis
  bool get allObjectivesCompleted {
    return completedObjectives.isNotEmpty &&
        completedObjectives.every((c) => c);
  }

  SessionEntity copyWith({
    String? id,
    String? bookingCode,
    String? skillTitle,
    SkillCategory? category,
    String? tutorId,
    String? tutorName,
    String? tutorNim,
    String? learnerId,
    String? learnerName,
    String? learnerNim,
    SessionRole? userRole,
    SessionFormat? sessionFormat,
    DateTime? scheduledAt,
    int? durationMinutes,
    bool? isOffline,
    String? meetingSpot,
    String? locationNotes,
    SessionStatusType? status,
    String? otpCode,
    int? otpExpiresInSeconds,
    String? qrToken,
    List<String>? learningObjectives,
    List<bool>? completedObjectives,
    int? escrowTokens,
    int? sessionNumber,
    int? totalSessions,
    double? rating,
    String? reviewComment,
    DateTime? completedAt,
  }) {
    return SessionEntity(
      id: id ?? this.id,
      bookingCode: bookingCode ?? this.bookingCode,
      skillTitle: skillTitle ?? this.skillTitle,
      category: category ?? this.category,
      tutorId: tutorId ?? this.tutorId,
      tutorName: tutorName ?? this.tutorName,
      tutorNim: tutorNim ?? this.tutorNim,
      learnerId: learnerId ?? this.learnerId,
      learnerName: learnerName ?? this.learnerName,
      learnerNim: learnerNim ?? this.learnerNim,
      userRole: userRole ?? this.userRole,
      sessionFormat: sessionFormat ?? format,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isOffline: isOffline ?? this.isOffline,
      meetingSpot: meetingSpot ?? this.meetingSpot,
      locationNotes: locationNotes ?? this.locationNotes,
      status: status ?? this.status,
      otpCode: otpCode ?? this.otpCode,
      otpExpiresInSeconds: otpExpiresInSeconds ?? this.otpExpiresInSeconds,
      qrToken: qrToken ?? this.qrToken,
      learningObjectives: learningObjectives ?? this.learningObjectives,
      completedObjectives: completedObjectives ?? this.completedObjectives,
      escrowTokens: escrowTokens ?? this.escrowTokens,
      sessionNumber: sessionNumber ?? this.sessionNumber,
      totalSessions: totalSessions ?? this.totalSessions,
      rating: rating ?? this.rating,
      reviewComment: reviewComment ?? this.reviewComment,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        bookingCode,
        skillTitle,
        category,
        tutorId,
        tutorName,
        tutorNim,
        learnerId,
        learnerName,
        learnerNim,
        userRole,
        sessionFormat,
        scheduledAt,
        durationMinutes,
        isOffline,
        meetingSpot,
        locationNotes,
        status,
        otpCode,
        otpExpiresInSeconds,
        qrToken,
        learningObjectives,
        completedObjectives,
        escrowTokens,
        sessionNumber,
        totalSessions,
        rating,
        reviewComment,
        completedAt,
      ];
}
