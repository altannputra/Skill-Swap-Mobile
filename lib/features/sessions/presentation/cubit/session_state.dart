import 'package:equatable/equatable.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/repositories/session_repository.dart';

abstract class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

class SessionInitial extends SessionState {}

class SessionLoading extends SessionState {}

class SessionLoaded extends SessionState {
  final List<SessionEntity> sessions;
  final SessionTabFilter activeFilter;
  final SessionRole activeRole;
  final String? successMessage;
  final String? errorMessage;

  const SessionLoaded({
    required this.sessions,
    this.activeFilter = SessionTabFilter.all,
    this.activeRole = SessionRole.learner,
    this.successMessage,
    this.errorMessage,
  });

  int get inProgressCount =>
      sessions.where((s) => s.status.name == 'inProgress').length;
  int get requestedCount =>
      sessions.where((s) => s.status.name == 'requested').length;
  int get confirmedCount =>
      sessions.where((s) => s.status.name == 'confirmed').length;
  int get scheduledCount => requestedCount + confirmedCount;
  int get completedCount =>
      sessions.where((s) => s.status.name == 'completed').length;

  SessionLoaded copyWith({
    List<SessionEntity>? sessions,
    SessionTabFilter? activeFilter,
    SessionRole? activeRole,
    String? Function()? successMessage,
    String? Function()? errorMessage,
  }) {
    return SessionLoaded(
      sessions: sessions ?? this.sessions,
      activeFilter: activeFilter ?? this.activeFilter,
      activeRole: activeRole ?? this.activeRole,
      successMessage:
          successMessage != null ? successMessage() : this.successMessage,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        sessions,
        activeFilter,
        activeRole,
        successMessage,
        errorMessage,
      ];
}

class SessionError extends SessionState {
  final String message;

  const SessionError(this.message);

  @override
  List<Object?> get props => [message];
}
