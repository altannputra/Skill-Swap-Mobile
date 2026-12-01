import '../../../../core/widgets/status_badge.dart';

enum MeetingMode {
  offline,
  online,
}

/// Domain entity representing an ongoing or upcoming session on the home screen.
class ActiveSession {
  final String id;
  final String bookingCode;
  final String skillTitle;
  final String category;
  final String partnerName;
  final String partnerRole; // "Tutor" or "Learner"
  final String partnerNim;
  final DateTime scheduledAt;
  final int durationMinutes;
  final MeetingMode meetingMode;
  final String locationDetails;
  final SessionStatusType status;
  final String otpCode; // 4-digit fallback
  final bool isReadyForAttendance;
  final List<String> learningObjectives;
  final List<bool> completedObjectives;

  const ActiveSession({
    required this.id,
    required this.bookingCode,
    required this.skillTitle,
    required this.category,
    required this.partnerName,
    required this.partnerRole,
    required this.partnerNim,
    required this.scheduledAt,
    required this.durationMinutes,
    required this.meetingMode,
    required this.locationDetails,
    required this.status,
    required this.otpCode,
    required this.isReadyForAttendance,
    this.learningObjectives = const [
      'Memahami arsitektur Feature-First Flutter',
      'Praktik integrasi BLoC State Management',
      'Setup Error Handling & Repository Pattern',
    ],
    this.completedObjectives = const [true, false, false],
  });

  ActiveSession copyWith({
    String? id,
    String? bookingCode,
    String? skillTitle,
    String? category,
    String? partnerName,
    String? partnerRole,
    String? partnerNim,
    DateTime? scheduledAt,
    int? durationMinutes,
    MeetingMode? meetingMode,
    String? locationDetails,
    SessionStatusType? status,
    String? otpCode,
    bool? isReadyForAttendance,
    List<String>? learningObjectives,
    List<bool>? completedObjectives,
  }) {
    return ActiveSession(
      id: id ?? this.id,
      bookingCode: bookingCode ?? this.bookingCode,
      skillTitle: skillTitle ?? this.skillTitle,
      category: category ?? this.category,
      partnerName: partnerName ?? this.partnerName,
      partnerRole: partnerRole ?? this.partnerRole,
      partnerNim: partnerNim ?? this.partnerNim,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      meetingMode: meetingMode ?? this.meetingMode,
      locationDetails: locationDetails ?? this.locationDetails,
      status: status ?? this.status,
      otpCode: otpCode ?? this.otpCode,
      isReadyForAttendance: isReadyForAttendance ?? this.isReadyForAttendance,
      learningObjectives: learningObjectives ?? this.learningObjectives,
      completedObjectives: completedObjectives ?? this.completedObjectives,
    );
  }
}
