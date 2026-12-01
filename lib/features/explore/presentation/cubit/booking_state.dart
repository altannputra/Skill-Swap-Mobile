import 'package:equatable/equatable.dart';
import '../../../home/domain/entities/active_session.dart';

abstract class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingSubmitting extends BookingState {}

class BookingSuccess extends BookingState {
  final ActiveSession session;

  const BookingSuccess(this.session);

  @override
  List<Object?> get props => [session];
}

class BookingError extends BookingState {
  final String message;

  const BookingError(this.message);

  @override
  List<Object?> get props => [message];
}
