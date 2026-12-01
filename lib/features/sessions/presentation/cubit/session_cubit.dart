import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/repositories/session_repository.dart';
import '../../domain/usecases/confirm_session_usecase.dart';
import '../../domain/usecases/get_sessions_usecase.dart';
import '../../domain/usecases/reject_session_usecase.dart';
import '../../domain/usecases/schedule_next_session_usecase.dart';
import '../../domain/usecases/submit_review_usecase.dart';
import '../../domain/usecases/toggle_objective_usecase.dart';
import '../../domain/usecases/validate_attendance_usecase.dart';
import 'session_state.dart';

class SessionCubit extends Cubit<SessionState> {
  final GetSessionsUseCase _getSessions;
  final ConfirmSessionUseCase _confirmSession;
  final RejectSessionUseCase _rejectSession;
  final ToggleObjectiveUseCase _toggleObjective;
  final ValidateAttendanceUseCase _validateAttendance;
  final SubmitReviewUseCase _submitReview;
  final ScheduleNextSessionUseCase? _scheduleNextSession;

  SessionTabFilter _currentFilter = SessionTabFilter.all;
  SessionRole _currentRole = SessionRole.learner;

  SessionCubit({
    required GetSessionsUseCase getSessions,
    required ConfirmSessionUseCase confirmSession,
    required RejectSessionUseCase rejectSession,
    required ToggleObjectiveUseCase toggleObjective,
    required ValidateAttendanceUseCase validateAttendance,
    required SubmitReviewUseCase submitReview,
    ScheduleNextSessionUseCase? scheduleNextSession,
  })  : _getSessions = getSessions,
        _confirmSession = confirmSession,
        _rejectSession = rejectSession,
        _toggleObjective = toggleObjective,
        _validateAttendance = validateAttendance,
        _submitReview = submitReview,
        _scheduleNextSession = scheduleNextSession,
        super(SessionInitial());

  Future<void> loadSessions({
    SessionTabFilter? filter,
    SessionRole? role,
  }) async {
    if (filter != null) _currentFilter = filter;
    if (role != null) _currentRole = role;

    emit(SessionLoading());

    try {
      final sessions = await _getSessions(
        filter: _currentFilter,
        role: _currentRole,
      );

      emit(SessionLoaded(
        sessions: sessions,
        activeFilter: _currentFilter,
        activeRole: _currentRole,
      ));
    } catch (e) {
      emit(SessionError(e.toString()));
    }
  }

  void setFilter(SessionTabFilter filter) {
    _currentFilter = filter;
    loadSessions();
  }

  void setRole(SessionRole role) {
    _currentRole = role;
    loadSessions();
  }

  Future<void> confirmSession(String sessionId) async {
    try {
      await _confirmSession(sessionId);
      await loadSessions();
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          successMessage: () => 'Sesi barter belajar berhasil dikonfirmasi!',
        ));
      }
    } catch (e) {
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          errorMessage: () => e.toString(),
        ));
      }
    }
  }

  Future<void> rejectSession(String sessionId, String reason) async {
    try {
      await _rejectSession(sessionId, reason);
      await loadSessions();
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          successMessage: () =>
              'Sesi ditolak. 1 Token otomatis dikembalikan penuh ke dompet Learner.',
        ));
      }
    } catch (e) {
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          errorMessage: () => e.toString(),
        ));
      }
    }
  }

  Future<void> toggleObjective(String sessionId, int index) async {
    try {
      await _toggleObjective(sessionId, index);
      // Reload silently without full loading spinner
      final sessions = await _getSessions(
        filter: _currentFilter,
        role: _currentRole,
      );
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          sessions: sessions,
        ));
      }
    } catch (e) {
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          errorMessage: () => e.toString(),
        ));
      }
    }
  }

  Future<void> validateAttendance({
    required String sessionId,
    required String otpOrQrCode,
  }) async {
    try {
      await _validateAttendance(
        sessionId: sessionId,
        otpOrQrCode: otpOrQrCode,
      );
      await loadSessions();
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          successMessage: () =>
              'Presensi terverifikasi. Berikan ulasan untuk mencairkan 1 Token ke Tutor.',
        ));
      }
    } catch (e) {
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          errorMessage: () => e.toString().replaceFirst('Exception: ', ''),
        ));
      }
    }
  }

  Future<void> submitReview({
    required String sessionId,
    required double rating,
    required String comment,
  }) async {
    try {
      await _submitReview(
        sessionId: sessionId,
        rating: rating,
        comment: comment,
      );
      await loadSessions();
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          successMessage: () =>
              'Ulasan terkirim. 1 Token Belajar resmi cair ke dompet Tutor.',
        ));
      }
    } catch (e) {
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          errorMessage: () => e.toString(),
        ));
      }
    }
  }

  Future<void> scheduleNextSession({
    required String previousSessionId,
    required DateTime scheduledAt,
    required String meetingSpot,
    required String locationNotes,
  }) async {
    if (_scheduleNextSession == null) return;

    try {
      final newSess = await _scheduleNextSession(
        previousSessionId: previousSessionId,
        scheduledAt: scheduledAt,
        meetingSpot: meetingSpot,
        locationNotes: locationNotes,
      );
      await loadSessions();
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          successMessage: () =>
              'Pertemuan ${newSess.currentSessionNumber} dijadwalkan. 1 Token aman ditahan hingga sesi selesai.',
        ));
      }
    } catch (e) {
      if (state is SessionLoaded) {
        emit((state as SessionLoaded).copyWith(
          errorMessage: () => e.toString().replaceFirst('Exception: ', ''),
        ));
      }
    }
  }
}
