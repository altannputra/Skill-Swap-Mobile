import '../../../home/domain/entities/active_session.dart';
import '../entities/booking_request.dart';
import '../repositories/explore_repository.dart';

class CreateBookingUseCase {
  final ExploreRepository _repository;
  const CreateBookingUseCase(this._repository);

  Future<ActiveSession> call(BookingRequest request) {
    if (request.learningObjectives.isEmpty) {
      throw ArgumentError('Minimal harus ada 1 target capaian belajar.');
    }
    if (request.learningObjectives.length > 3) {
      throw ArgumentError('Maksimal 3 target capaian belajar.');
    }
    if (request.meetingMode == MeetingMode.offline &&
        request.meetingSpot.trim().isEmpty) {
      throw ArgumentError('Titik temu resmi kampus wajib dipilih untuk sesi tatap muka.');
    }
    return _repository.createBooking(request);
  }
}
