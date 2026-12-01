import 'package:equatable/equatable.dart';
import '../../../home/domain/entities/active_session.dart';
import '../../../sessions/domain/entities/session_entity.dart';

/// Permintaan pemesanan sesi barter ilmu (SKPL-SKW-F04, F05, F09 & D3 `bookings`).
class BookingRequest extends Equatable {
  final String tutorId;
  final String tutorName;
  final String tutorNim;
  final String skillId;
  final String skillTitle;
  final String category;
  final String learnerId;
  final String learnerName;
  final String learnerNim;
  final DateTime scheduledAt;
  final int durationMinutes;
  final MeetingMode meetingMode;
  final String meetingSpot;
  final String locationNotes;
  final List<String> learningObjectives; // 1-3 target capaian
  final int escrowTokens; // default: 1
  final SessionFormat sessionFormat;
  final int sessionNumber;
  final int totalSessions;

  const BookingRequest({
    required this.tutorId,
    required this.tutorName,
    required this.tutorNim,
    required this.skillId,
    required this.skillTitle,
    required this.category,
    required this.learnerId,
    required this.learnerName,
    required this.learnerNim,
    required this.scheduledAt,
    this.durationMinutes = 60,
    required this.meetingMode,
    required this.meetingSpot,
    required this.locationNotes,
    required this.learningObjectives,
    this.escrowTokens = 1,
    this.sessionFormat = SessionFormat.quickClinic,
    this.sessionNumber = 1,
    this.totalSessions = 1,
  });

  @override
  List<Object?> get props => [
        tutorId,
        tutorName,
        tutorNim,
        skillId,
        skillTitle,
        category,
        learnerId,
        learnerName,
        learnerNim,
        scheduledAt,
        durationMinutes,
        meetingMode,
        meetingSpot,
        locationNotes,
        learningObjectives,
        escrowTokens,
        sessionFormat,
        sessionNumber,
        totalSessions,
      ];
}
