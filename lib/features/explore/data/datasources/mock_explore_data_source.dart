import '../../../../core/widgets/status_badge.dart';
import '../../../home/domain/entities/active_session.dart';
import '../../../sessions/data/datasources/mock_session_data_source.dart';
import '../../../sessions/domain/entities/session_entity.dart';
import '../../domain/entities/booking_request.dart';
import '../../domain/entities/tutor_profile.dart';
import '../../domain/entities/tutor_skill.dart';

class MockExploreDataSource {
  final List<TutorProfile> _tutors = [
    // ── Tutor 01: Budi — Mobile Dev + Teknologi ──────────────────────────────
    TutorProfile(
      id: 'tut_01',
      name: 'Budi Santoso',
      nim: '111202315021',
      faculty: 'Fakultas Ilmu Komputer',
      major: 'Teknik Informatika S1',
      campus: 'UDINUS Semarang',
      trustScore: 100,
      rating: 4.9,
      totalSessions: 18,
      isVerified: true,
      bio:
          'Mahasiswa semester 6 TI UDINUS. Spesialis Flutter Mobile & Clean Architecture. Pengalaman asisten lab algoritma & pemrograman.',
      skills: const [
        TutorSkill(
          id: 'sk_01',
          title: 'Flutter & Clean Architecture',
          category: SkillCategory.teknologi,
          proficiency: SkillProficiency.advanced,
          sessionFormat: SessionFormat.masterySeries,
          totalSessions: 2,
          syllabusOverview: [
            'Sesi 1: Setup Domain Layer, Entity, & UseCase',
            'Sesi 2: BLoC State Management & Repository Implementation',
          ],
          description:
              'Pemisahan layer Data, Domain, Presentation, serta manajemen state BLoC/Cubit untuk aplikasi produksi.',
          skillTags: ['flutter', 'dart', 'mobile', 'bloc', 'clean architecture'],
          objectiveTemplates: [
            'Mampu membuat widget stateless & stateful dengan lifecycle yang benar',
            'Memahami pemisahan layer Domain, Data, dan Presentation (Clean Architecture)',
            'Mampu mengimplementasikan BLoC/Cubit untuk manajemen state sederhana',
          ],
          courseGrade: 'Nilai: A (Pemrograman Perangkat Bergerak)',
          portfolioUrl: 'https://github.com/udinus-student/flutter-clean-template',
        ),
        TutorSkill(
          id: 'sk_02',
          title: 'Kotlin Jetpack Compose Dasar',
          category: SkillCategory.teknologi,
          proficiency: SkillProficiency.intermediate,
          description:
              'Membangun UI deklaratif modern Android dengan State Hoisting dan Material 3.',
          skillTags: ['kotlin', 'android', 'jetpack', 'compose', 'material3'],
          objectiveTemplates: [
            'Memahami konsep Composable function dan rekomposisi',
            'Mampu membuat layout dasar: Column, Row, LazyColumn',
            'Memahami State Hoisting dan perbedaannya dengan stateful widget Flutter',
          ],
          courseGrade: 'Nilai: A (Pengembangan Aplikasi Mobile)',
        ),
      ],
      reviewCount: 14,
      recentReviews: [
        TutorReviewItem(
          learnerName: 'Rian Pratama',
          learnerNim: '111202416002',
          rating: 5.0,
          comment:
              'Penjelasan Clean Architecture sangat runtut dan mudah dipahami. Titik temu di Perpus Gedung H sangat kondusif.',
          date: DateTime.now().subtract(const Duration(days: 3)),
        ),
        TutorReviewItem(
          learnerName: 'Nadia Salsabila',
          learnerNim: '111202516177',
          rating: 4.8,
          comment:
              'Budi sabar banget membimbing latihan BLoC state sampai running di HP.',
          date: DateTime.now().subtract(const Duration(days: 9)),
        ),
      ],
    ),

    // ── Tutor 02: Siti — Web Dev ──────────────────────────────────────────────
    TutorProfile(
      id: 'tut_02',
      name: 'Siti Rahmawati',
      nim: '111202314980',
      faculty: 'Fakultas Ilmu Komputer',
      major: 'Teknik Informatika S1',
      campus: 'UDINUS Semarang',
      trustScore: 100,
      rating: 5.0,
      totalSessions: 22,
      isVerified: true,
      bio:
          'Fokus pada Backend Engineering dengan Laravel 11 & MySQL. Sering mengajar query optimization dan integrasi REST API.',
      skills: const [
        TutorSkill(
          id: 'sk_03',
          title: 'Laravel 11 REST API & ACID Ledger',
          category: SkillCategory.teknologi,
          proficiency: SkillProficiency.advanced,
          sessionFormat: SessionFormat.masterySeries,
          totalSessions: 3,
          syllabusOverview: [
            'Sesi 1: Action-Service Pattern & Migrations',
            'Sesi 2: Database ACID Transactions & Locking',
            'Sesi 3: Sanctum Auth & Endpoint Testing',
          ],
          description:
              'Implementasi Action-Service Pattern, database transaction dengan pessimistic locking, dan Sanctum Auth.',
          skillTags: ['laravel', 'php', 'rest api', 'mysql', 'backend', 'web'],
          objectiveTemplates: [
            'Mampu membuat CRUD API dengan Laravel Resource & Form Request Validation',
            'Memahami konsep database transaction dan kapan menggunakannya',
            'Mampu mengimplementasikan autentikasi API menggunakan Laravel Sanctum',
          ],
          courseGrade: 'Nilai: A (Rekayasa Perangkat Lunak)',
          portfolioUrl: 'https://github.com/udinus-student/laravel-token-ledger',
        ),
        TutorSkill(
          id: 'sk_03b',
          title: 'Statistika & Analisis Data Dasar',
          category: SkillCategory.sains,
          proficiency: SkillProficiency.intermediate,
          description:
              'Distribusi data, uji hipotesis, korelasi Pearson & Spearman untuk kebutuhan skripsi dan tugas akhir.',
          skillTags: ['statistika', 'spss', 'analisis data', 'skripsi'],
          objectiveTemplates: [
            'Memahami perbedaan uji parametrik dan non-parametrik',
            'Mampu melakukan uji normalitas data dengan Shapiro-Wilk / Kolmogorov-Smirnov',
            'Mampu menginterpretasikan output korelasi Pearson untuk bab hasil penelitian',
          ],
          courseGrade: 'Nilai: A (Statistika & Probabilitas)',
        ),
      ],
      reviewCount: 19,
      recentReviews: [
        TutorReviewItem(
          learnerName: 'Fajar Nugroho',
          learnerNim: '112202314112',
          rating: 5.0,
          comment:
              'Materi database transaction dan race condition dijelaskan dengan analogi perbankan yang jelas.',
          date: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ],
    ),

    // ── Tutor 03: Dimas — Desain & Kreatif ───────────────────────────────────
    TutorProfile(
      id: 'tut_03',
      name: 'Dimas Aditya',
      nim: '112202314112',
      faculty: 'Fakultas Ilmu Komputer',
      major: 'Sistem Informasi S1',
      campus: 'UDINUS Semarang',
      trustScore: 98,
      rating: 4.8,
      totalSessions: 12,
      isVerified: true,
      bio:
          'UI/UX Designer & Product Enthusiast. Mahir membuat wireframe, design system token, dan prototipe interaktif di Figma.',
      skills: const [
        TutorSkill(
          id: 'sk_04',
          title: 'Figma Design System & Claymorphism',
          category: SkillCategory.desain,
          proficiency: SkillProficiency.advanced,
          sessionFormat: SessionFormat.masterySeries,
          totalSessions: 2,
          syllabusOverview: [
            'Sesi 1: Design Tokens, Typography, & Color System',
            'Sesi 2: Responsive Autolayout & Component Sets',
          ],
          description:
              'Belajar membuat color tokens, typography scales, autolayout, dan komponen siap ekspor Flutter.',
          skillTags: ['figma', 'ui/ux', 'design system', 'prototyping', 'desain'],
          objectiveTemplates: [
            'Mampu membuat komponen button, card, dan input field yang reusable di Figma',
            'Memahami konsep Auto Layout dan kapan menggunakannya',
            'Mampu mengekspor desain ke spesifikasi developer (ukuran, warna, spacing)',
          ],
          courseGrade: 'Juara 1 UI/UX Competition DinusFest 2025',
          portfolioUrl: 'https://behance.net/dimas-udinus-design',
        ),
        TutorSkill(
          id: 'sk_05',
          title: 'User Research & Usability Testing',
          category: SkillCategory.desain,
          proficiency: SkillProficiency.intermediate,
          description:
              'Metodologi wawancara pengguna dan evaluasi heuristik untuk tugas akhir RPL.',
          skillTags: ['ux research', 'usability', 'heuristic', 'interview', 'skripsi'],
          objectiveTemplates: [
            'Memahami 10 Heuristic Nielsen dan cara menerapkannya untuk evaluasi UI',
            'Mampu menyusun panduan wawancara pengguna untuk riset UX tugas akhir',
            'Mampu menganalisis hasil usability testing dengan System Usability Scale (SUS)',
          ],
          courseGrade: 'Nilai: A (Interaksi Manusia dan Komputer)',
        ),
      ],
      reviewCount: 10,
      recentReviews: [
        TutorReviewItem(
          learnerName: 'Bima Satria',
          learnerNim: '111202415890',
          rating: 4.8,
          comment:
              'Komponen Figma yang diajarkan rapi dan gampang diterjemahkan ke kode Flutter.',
          date: DateTime.now().subtract(const Duration(days: 5)),
        ),
      ],
    ),

    // ── Tutor 04: Farhan — Data & AI + Sains ─────────────────────────────────
    TutorProfile(
      id: 'tut_04',
      name: 'Farhan Maulana',
      nim: '111202214300',
      faculty: 'Fakultas Ilmu Komputer',
      major: 'Teknik Informatika S1',
      campus: 'UDINUS Semarang',
      trustScore: 100,
      rating: 4.9,
      totalSessions: 15,
      isVerified: true,
      bio:
          'Data Science & Machine Learning enthusiast. Senang berbagi cara olah data dengan Pandas, Scikit-Learn, dan visualisasi.',
      skills: const [
        TutorSkill(
          id: 'sk_06',
          title: 'Python Data Analysis & Pandas',
          category: SkillCategory.teknologi,
          proficiency: SkillProficiency.intermediate,
          description:
              'Pembersihan data, eksplorasi data analitik (EDA), dan visualisasi dengan Matplotlib & Seaborn.',
          skillTags: ['python', 'pandas', 'data science', 'matplotlib', 'eda'],
          objectiveTemplates: [
            'Mampu membaca, membersihkan, dan mengeksplorasi dataset CSV menggunakan Pandas',
            'Memahami teknik dasar EDA: distribusi, korelasi, dan deteksi outlier',
            'Mampu membuat visualisasi data yang komunikatif dengan Matplotlib/Seaborn',
          ],
          courseGrade: 'Nilai: A (Kecerdasan Buatan)',
          portfolioUrl: 'https://github.com/udinus-student/python-eda-case',
        ),
        TutorSkill(
          id: 'sk_06b',
          title: 'Matematika Diskrit & Logika Proposisi',
          category: SkillCategory.sains,
          proficiency: SkillProficiency.advanced,
          description:
              'Himpunan, relasi, fungsi, graf, dan logika untuk persiapan UTS/UAS mahasiswa semester 1–3.',
          skillTags: ['matematika diskrit', 'logika', 'graf', 'himpunan', 'uts'],
          objectiveTemplates: [
            'Memahami operasi himpunan: union, intersect, komplemen, dan power set',
            'Mampu menyelesaikan soal logika proposisi: truth table dan equivalensi logis',
            'Memahami representasi graf dan traversal BFS/DFS secara konseptual',
          ],
          courseGrade: 'Nilai: A (Matematika Diskrit)',
        ),
      ],
      reviewCount: 11,
      recentReviews: [],
    ),

    // ── Tutor 05: Arif — Jaringan ─────────────────────────────────────────────
    TutorProfile(
      id: 'tut_05',
      name: 'Arif Wibowo',
      nim: '111202213998',
      faculty: 'Fakultas Ilmu Komputer',
      major: 'Teknik Informatika S1',
      campus: 'UDINUS Semarang',
      trustScore: 97,
      rating: 4.7,
      totalSessions: 9,
      isVerified: true,
      bio:
          'Asisten praktikum jaringan komputer. Menguasai Cisco Packet Tracer, subnetting IP, dan routing OSPF.',
      skills: const [
        TutorSkill(
          id: 'sk_07',
          title: 'Subnetting VLSM & Cisco Routing',
          category: SkillCategory.jaringan,
          proficiency: SkillProficiency.intermediate,
          description:
              'Teknik perhitungan subnetting cepat untuk ujian sertifikasi dan praktikum jaringan.',
          skillTags: ['jaringan', 'subnetting', 'cisco', 'ospf', 'networking'],
          objectiveTemplates: [
            'Mampu menghitung subnetting VLSM untuk topologi jaringan sederhana',
            'Memahami konsep routing statis dan dinamis serta perbedaannya',
            'Mampu mengkonfigurasi routing OSPF pada Cisco Packet Tracer',
          ],
          courseGrade: 'Nilai: A (Jaringan Komputer Lanjut)',
        ),
        TutorSkill(
          id: 'sk_07b',
          title: 'Linux Server & Shell Scripting Dasar',
          category: SkillCategory.jaringan,
          proficiency: SkillProficiency.beginner,
          description:
              'Pengenalan administrasi server Linux: navigasi terminal, permission, dan skrip bash sederhana.',
          skillTags: ['linux', 'bash', 'shell', 'server', 'terminal'],
          objectiveTemplates: [
            'Mampu menavigasi filesystem Linux menggunakan perintah dasar (ls, cd, chmod)',
            'Memahami konsep file permission dan ownership di Linux',
            'Mampu membuat shell script sederhana untuk otomasi tugas berulang',
          ],
          courseGrade: 'Nilai: B+ (Sistem Operasi)',
        ),
      ],
      reviewCount: 7,
      recentReviews: [],
    ),

    // ── Tutor 06: Reza — Bahasa & Bisnis ─────────────────────────────────────
    TutorProfile(
      id: 'tut_06',
      name: 'Reza Firmansyah',
      nim: '111202513001',
      faculty: 'Fakultas Ekonomi & Bisnis',
      major: 'Manajemen S1',
      campus: 'UDINUS Semarang',
      trustScore: 96,
      rating: 4.8,
      totalSessions: 7,
      isVerified: true,
      bio:
          'Mahasiswa Manajemen aktif organisasi & kompetisi bisnis. Fasih Bahasa Inggris (TOEFL 550) dan presentasi bisnis internasional.',
      skills: const [
        TutorSkill(
          id: 'sk_08',
          title: 'Business English & Presentation',
          category: SkillCategory.bahasa,
          proficiency: SkillProficiency.intermediate,
          description:
              'Melatih kemampuan presentasi bisnis dalam Bahasa Inggris: pitch, negotiation, dan email formal.',
          skillTags: ['english', 'bahasa inggris', 'toefl', 'presentation', 'business'],
          objectiveTemplates: [
            'Mampu membuat dan mempresentasikan elevator pitch produk dalam 2 menit',
            'Memahami struktur email bisnis formal: inquiry, complaint, dan follow-up',
            'Mampu bernegosiasi sederhana menggunakan ekspresi dan vocab bisnis yang tepat',
          ],
          courseGrade: 'TOEFL Score: 550 (ITP Resmi)',
        ),
        TutorSkill(
          id: 'sk_09',
          title: 'Manajemen Proyek & Business Canvas',
          category: SkillCategory.bisnis,
          proficiency: SkillProficiency.intermediate,
          description:
              'Menyusun Business Model Canvas, analisis SWOT, dan perencanaan proyek sederhana untuk mata kuliah kewirausahaan.',
          skillTags: ['bmc', 'business plan', 'manajemen', 'swot', 'kewirausahaan'],
          objectiveTemplates: [
            'Mampu mengisi 9 blok Business Model Canvas untuk ide bisnis sendiri',
            'Memahami analisis SWOT dan cara menggunakannya untuk strategi bisnis',
            'Mampu menyusun timeline proyek sederhana menggunakan Gantt Chart',
          ],
          courseGrade: 'Nilai: A (Kewirausahaan)',
        ),
      ],
      reviewCount: 6,
      recentReviews: [],
    ),
  ];

  Future<List<TutorProfile>> fetchTutors({
    String? category,
    String? query,
    SkillProficiency? proficiency,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    return _tutors.where((tutor) {
      // 1. Filter kategori — cocokkan dengan SkillCategory.label
      if (category != null && category.isNotEmpty) {
        final matchesCategory = tutor.skills.any(
          (s) => s.category.label.toLowerCase() == category.toLowerCase(),
        );
        if (!matchesCategory) return false;
      }

      // 2. Filter tingkat kemahiran
      if (proficiency != null) {
        final matchesProficiency = tutor.skills.any(
          (s) => s.proficiency == proficiency,
        );
        if (!matchesProficiency) return false;
      }

      // 3. Filter query pencarian (nama, skill title, tags, NIM, prodi)
      if (query != null && query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        final matchName = tutor.name.toLowerCase().contains(q);
        final matchNim = tutor.nim.toLowerCase().contains(q);
        final matchMajor = tutor.major.toLowerCase().contains(q);
        final matchSkills = tutor.skills.where((s) => s.isApproved).any(
          (s) =>
              s.title.toLowerCase().contains(q) ||
              s.description.toLowerCase().contains(q) ||
              s.skillTags.any((tag) => tag.toLowerCase().contains(q)),
        );
        if (!matchName && !matchNim && !matchMajor && !matchSkills) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  Future<TutorProfile> fetchTutorById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _tutors.firstWhere(
      (t) => t.id == id,
      orElse: () => _tutors.first,
    );
  }

  Future<ActiveSession> submitBooking(BookingRequest request) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final bookingCode =
        'SWAP-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

    // Simpan juga ke MockSessionDataSource agar sinkron dengan tab Sesi & Presensi
    final sessionEntity = SessionEntity(
      id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      bookingCode: bookingCode,
      skillTitle: request.skillTitle,
      category: SkillCategory.values.firstWhere(
        (c) => c.label == request.category,
        orElse: () => SkillCategory.teknologi,
      ),
      tutorId: request.tutorId,
      tutorName: request.tutorName,
      tutorNim: request.tutorNim,
      learnerId: request.learnerId,
      learnerName: request.learnerName,
      learnerNim: request.learnerNim,
      userRole: SessionRole.learner,
      sessionFormat: request.sessionFormat,
      sessionNumber: request.sessionNumber,
      totalSessions: request.totalSessions,
      scheduledAt: request.scheduledAt,
      durationMinutes: request.durationMinutes,
      isOffline: request.meetingMode == MeetingMode.offline,
      meetingSpot: request.meetingSpot,
      locationNotes: request.locationNotes,
      status: SessionStatusType.requested,
      otpCode: '5821',
      otpExpiresInSeconds: 180,
      qrToken: 'TOTP_UDINUS_SWAP_5821_EXP60',
      learningObjectives: request.learningObjectives,
      completedObjectives:
          List.filled(request.learningObjectives.length, false),
      escrowTokens: 1,
    );
    MockSessionDataSource().addSession(sessionEntity);

    return ActiveSession(
      id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      bookingCode: bookingCode,
      skillTitle: request.skillTitle,
      category: request.category,
      partnerName: request.tutorName,
      partnerRole: 'Tutor',
      partnerNim: request.tutorNim,
      scheduledAt: request.scheduledAt,
      durationMinutes: request.durationMinutes,
      meetingMode: request.meetingMode,
      locationDetails: request.meetingMode == MeetingMode.offline
          ? '${request.meetingSpot} (${request.locationNotes})'
          : 'Google Meet: https://meet.google.com/dnu-swap-ses',
      status: SessionStatusType.requested,
      otpCode: '5821', // 4-digit fallback OTP
      isReadyForAttendance: false,
      learningObjectives: request.learningObjectives,
      completedObjectives:
          List.filled(request.learningObjectives.length, false),
    );
  }
}
