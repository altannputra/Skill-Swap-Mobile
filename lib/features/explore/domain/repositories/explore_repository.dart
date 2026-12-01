import '../../../home/domain/entities/active_session.dart';
import '../entities/booking_request.dart';
import '../entities/tutor_profile.dart';
import '../entities/tutor_skill.dart';

abstract class ExploreRepository {
  /// Mengambil daftar tutor mahasiswa terverifikasi dengan filter pencarian
  Future<List<TutorProfile>> getTutors({
    String? category,
    String? query,
    SkillProficiency? proficiency,
  });

  /// Mengambil profil detail tutor beserta portofolio KHS dan riwayat ulasan
  Future<TutorProfile> getTutorById(String id);

  /// Mengajukan booking sesi, menahan 1 token escrow, dan mengembalikan sesi aktif
  Future<ActiveSession> createBooking(BookingRequest request);
}
