import 'package:skill_swap/features/explore/domain/entities/tutor_skill.dart';
import 'package:skill_swap/features/sessions/domain/entities/session_entity.dart';
import 'package:skill_swap/features/profile/domain/entities/user_profile.dart';

class MockProfileDataSource {
  static final MockProfileDataSource _instance =
      MockProfileDataSource._internal();
  factory MockProfileDataSource() => _instance;
  MockProfileDataSource._internal();

  UserProfile _profile = UserProfile(
    id: 'usr_me',
    name: 'Altan Pramana',
    nim: '111202516177',
    email: '111202516177@mhs.dinus.ac.id',
    faculty: 'Fakultas Ilmu Komputer',
    major: 'Teknik Informatika S1',
    campus: 'UDINUS Semarang',
    bio:
        'Mahasiswa semester 4 TI UDINUS. Suka eksplorasi Mobile Development & Clean Architecture. Siap berbagi dasar Figma autolayout dan problem-solving logic.',
    trustScore: 100,
    sessionsCompleted: 14,
    teachingHours: 8,
    learningHours: 6,
    avatarSeed: '111202516177',
    joinedDate: DateTime(2025, 9, 1),
    favoriteMeetingSpots: const [
      'Perpustakaan Gedung H Lantai 2 (Area Diskusi)',
      'Gedung H Lantai 1 (Co-Working Space)',
      'Kantin Gedung D (Area Gazebo)',
      'Lab Komputer Gedung D Lantai 2',
    ],
    teachingSkills: [
      TutorSkill(
        id: 'sk_me_01',
        title: 'UI/UX Prototyping & Figma Autolayout',
        category: SkillCategory.desain,
        proficiency: SkillProficiency.advanced,
        sessionFormat: SessionFormat.masterySeries,
        totalSessions: 2,
        syllabusOverview: const [
          'Sesi 1: Auto-layout responsif, constraint, & sizing rules',
          'Sesi 2: Interactive component sets, variants, & prototype micro-interactions',
        ],
        description:
            'Membuat desain UI modern berbasis sistem desain tokens, autolayout multi-device, dan export siap kode Flutter.',
        skillTags: const ['figma', 'ui/ux', 'autolayout', 'design system'],
        objectiveTemplates: const [
          'Membuat autolayout responsif vertikal & horizontal',
          'Menyusun interaksi prototype 3 frame di Figma',
          'Eksplorasi testing prototype flow di Figma Mirror',
        ],
        courseGrade: 'Juara 1 UI/UX Competition DinusFest 2025',
        portfolioUrl: 'https://behance.net/altan-pramana-design',
        proofs: const [
          SkillProof(
            id: 'prf_me_01_a',
            title: 'Juara 1 UI/UX Design DinusFest 2025',
            url: 'https://drive.google.com/file/d/1Sertifikat-DinusFest-2025/view',
          ),
          SkillProof(
            id: 'prf_me_01_b',
            title: 'Portofolio Design Tokens Behance',
            url: 'https://behance.net/altan-pramana-design',
          ),
        ],
      ),
      TutorSkill(
        id: 'sk_me_02',
        title: 'Algoritma Pemrograman & Logika C++',
        category: SkillCategory.teknologi,
        proficiency: SkillProficiency.intermediate,
        sessionFormat: SessionFormat.quickClinic,
        totalSessions: 1,
        syllabusOverview: const [
          'Sesi 1: Pointer, array dinamis, & debugging logika rekursif',
        ],
        description:
            'Bimbingan asistensi tugas dan pemecahan kasus praktikum algoritma dasar untuk mahasiswa semester awal.',
        skillTags: const ['c++', 'algoritma', 'logika', 'asistensi'],
        objectiveTemplates: const [
          'Memahami konsep pointer dan alokasi memori heap',
          'Mampu menyelesaikan masalah sorting & searching dengan C++',
        ],
        courseGrade: 'Nilai: A (Algoritma dan Pemrograman)',
        proofs: const [
          SkillProof(
            id: 'prf_me_02_a',
            title: 'KHS Nilai A (Mata Kuliah Algoritma & Pemrograman)',
            url: 'https://drive.google.com/file/d/1KHS-Alpro-Semester-2/view',
          ),
        ],
      ),
      TutorSkill(
        id: 'sk_me_03',
        title: 'Dasar Git & GitHub Collaboration',
        category: SkillCategory.teknologi,
        proficiency: SkillProficiency.beginner,
        sessionFormat: SessionFormat.quickClinic,
        totalSessions: 1,
        verificationStatus: SkillVerificationStatus.pending,
        syllabusOverview: const [
          'Sesi 1: Git branch, pull request, merge conflict resolution',
        ],
        description:
            'Panduan kolaborasi tim proyek perangkat lunak dan pencegahan konflik branch di GitHub.',
        skillTags: const ['git', 'github', 'version control', 'kolaborasi'],
        objectiveTemplates: const [
          'Mampu membuat branch feature dan pull request mandiri',
          'Mampu menyelesaikan merge conflict sederhana di VS Code',
        ],
        courseGrade: 'Nilai: A (Rekayasa Perangkat Lunak)',
        proofs: const [
          SkillProof(
            id: 'prf_me_03_a',
            title: 'KHS Nilai A (Mata Kuliah Rekayasa Perangkat Lunak)',
            url: 'https://drive.google.com/file/d/1KHS-RPL-Semester-3/view',
          ),
          SkillProof(
            id: 'prf_me_03_b',
            title: 'Repository Proyek Kolaborasi GitHub',
            url: 'https://github.com/altan-pramana/udinus-rpl-project',
          ),
        ],
      ),
    ],
  );

  Future<UserProfile> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _profile;
  }

  Future<UserProfile> addTutorSkill(TutorSkill skill) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final updatedSkills = List<TutorSkill>.from(_profile.teachingSkills)
      ..insert(0, skill);
    _profile = _profile.copyWith(teachingSkills: updatedSkills);
    return _profile;
  }

  Future<UserProfile> verifySkill(String skillId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final updatedSkills = _profile.teachingSkills.map((s) {
      if (s.id == skillId) {
        return s.copyWith(verificationStatus: SkillVerificationStatus.approved);
      }
      return s;
    }).toList();
    _profile = _profile.copyWith(teachingSkills: updatedSkills);
    return _profile;
  }

  Future<UserProfile> updateBio(String newBio) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _profile = _profile.copyWith(bio: newBio);
    return _profile;
  }
}
