import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/booking_request.dart';
import '../../domain/usecases/create_booking_usecase.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final CreateBookingUseCase _createBooking;

  BookingCubit({required CreateBookingUseCase createBooking})
      : _createBooking = createBooking,
        super(BookingInitial());

  Future<void> submitBooking(BookingRequest request) async {
    emit(BookingSubmitting());
    try {
      final session = await _createBooking(request);
      emit(BookingSuccess(session));
    } catch (e) {
      emit(BookingError(e.toString()));
    }
  }

  void reset() {
    emit(BookingInitial());
  }
}
