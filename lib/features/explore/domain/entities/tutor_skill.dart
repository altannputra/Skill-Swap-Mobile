import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../sessions/domain/entities/session_entity.dart';

// ─────────────────────────────────────────────
// SkillCategory — Taxonomy Dua Level (Level 1)
// Tutor memilih kategori dari enum ini saat daftar skill.
// Filter di Explore page menggunakan enum ini.
// ─────────────────────────────────────────────
enum SkillCategory {
  semua('Semua', Icons.grid_view_rounded, null),
  teknologi('Teknologi & IT', Icons.computer_rounded, Color(0xFF2563EB)),
  bahasa('Bahasa & Komunikasi', Icons.translate_rounded, Color(0xFF7C3AED)),
  sains('Sains & Matematika', Icons.science_rounded, Color(0xFF0891B2)),
  bisnis('Bisnis & Manajemen', Icons.business_center_rounded, Color(0xFFF59E0B)),
  desain('Desain & Kreatif', Icons.palette_rounded, Color(0xFFF43F5E)),
  jaringan('Jaringan & Sistem', Icons.hub_rounded, Color(0xFF16A34A));

  final String label;
  final IconData icon;
  final Color? accentColor;
  const SkillCategory(this.label, this.icon, this.accentColor);
}

// ─────────────────────────────────────────────
// SkillProficiency — Tingkat kemahiran tutor
// ─────────────────────────────────────────────
enum SkillProficiency {
  beginner,
  intermediate,
  advanced,
}

extension SkillProficiencyX on SkillProficiency {
  String get label {
    switch (this) {
      case SkillProficiency.beginner:
        return 'Beginner';
      case SkillProficiency.intermediate:
        return 'Intermediate';
      case SkillProficiency.advanced:
        return 'Advanced';
    }
  }
}

// ─────────────────────────────────────────────
// SkillVerificationStatus — Status Kurasi Admin (SKPL-SKW-F02 & F03)
// ─────────────────────────────────────────────
enum SkillVerificationStatus {
  pending('Menunggu Verifikasi'),
  approved('Terverifikasi'),
  rejected('Perlu Perbaikan');

  final String label;
  const SkillVerificationStatus(this.label);
}

/// Bukti Kualifikasi & Portofolio Mahasiswa (SKPL-SKW-F03).
/// Menyimpan judul bukti (misal: "Juara 1 Lomba WebDev", "KHS Nilai A")
/// dan tautan link Google Drive / Web publik untuk verifikasi kredibel tanpa storage lokal.
class SkillProof extends Equatable {
  final String id;
  final String title;
  final String url;

  const SkillProof({
    required this.id,
    required this.title,
    required this.url,
  });

  @override
  List<Object?> get props => [id, title, url];
}

/// Keahlian yang diajarkan oleh tutor mahasiswa (SKPL-SKW-F02 & D2 `skills`).
/// [category] menggunakan [SkillCategory] enum — taxonomy tetap Level 1.
/// [title] adalah nama spesifik skill bebas (Level 2), mis. "Flutter", "Laravel 11".
/// [skillTags] opsional, untuk full-text search cross-kategori.
/// [objectiveTemplates] adalah 1–3 contoh capaian belajar yang ditulis tutor
/// sebagai panduan learner saat booking (Collaborative Template Pattern).
/// [sessionFormat] & [totalSessions] merefleksikan Dua Format Sesi (Quick Clinic vs. Mastery Series).
/// [verificationStatus] merefleksikan verifikasi mutu akademik oleh Admin UDINUS (Opsi 1: Strict Per-Skill).
/// [proofs] menyimpan daftar bukti kualifikasi multi-item via tautan Google Drive / Web (SKPL-SKW-F03).
class TutorSkill extends Equatable {
  final String id;
  final String title;
  final SkillCategory category;
  final SkillProficiency proficiency;
  final String description;
  final List<String> skillTags;
  final List<String> objectiveTemplates; // Template capaian dari tutor
  final String? portfolioUrl;
  final String? courseGrade;
  final SessionFormat? sessionFormat; // Quick Clinic vs Mastery Series
  final int? totalSessions; // 1 sesi (Klinik) atau 2-3 sesi (Seri)
  final List<String> syllabusOverview; // Silabus materi per pertemuan
  final SkillVerificationStatus verificationStatus;
  final String? rejectionReason;
  final List<SkillProof> proofs; // Multi-proof kualifikasi & link Google Drive

  const TutorSkill({
    required this.id,
    required this.title,
    required this.category,
    required this.proficiency,
    required this.description,
    this.skillTags = const [],
    this.objectiveTemplates = const [],
    this.portfolioUrl,
    this.courseGrade,
    this.sessionFormat = SessionFormat.quickClinic,
    this.totalSessions = 1,
    this.syllabusOverview = const [],
    this.verificationStatus = SkillVerificationStatus.approved,
    this.rejectionReason,
    this.proofs = const [],
  });

  bool get isApproved =>
      verificationStatus == SkillVerificationStatus.approved;
  bool get isPending =>
      verificationStatus == SkillVerificationStatus.pending;
  bool get isRejected =>
      verificationStatus == SkillVerificationStatus.rejected;

  int get sessionsCount => totalSessions ?? 1;

  SessionFormat get format =>
      sessionFormat ??
      (sessionsCount > 1
          ? SessionFormat.masterySeries
          : SessionFormat.quickClinic);

  bool get isMultiSession =>
      sessionsCount > 1 || format == SessionFormat.masterySeries;

  String get formatBadge =>
      isMultiSession ? 'Seri Belajar ($sessionsCount Sesi)' : 'Klinik Cepat (1 Sesi)';

  String get formatShortLabel =>
      isMultiSession ? 'Seri ($sessionsCount Sesi)' : '1 Sesi';

  List<SkillProof> get allProofs {
    if (proofs.isNotEmpty) return proofs;
    final list = <SkillProof>[];
    if (courseGrade != null && courseGrade!.trim().isNotEmpty) {
      list.add(SkillProof(
        id: 'prf_legacy_grade',
        title: courseGrade!.trim(),
        url: portfolioUrl ?? '',
      ));
    } else if (portfolioUrl != null && portfolioUrl!.trim().isNotEmpty) {
      list.add(SkillProof(
        id: 'prf_legacy_port',
        title: 'Tautan Portofolio Karya',
        url: portfolioUrl!.trim(),
      ));
    }
    return list;
  }

  TutorSkill copyWith({
    String? id,
    String? title,
    SkillCategory? category,
    SkillProficiency? proficiency,
    String? description,
    List<String>? skillTags,
    List<String>? objectiveTemplates,
    String? portfolioUrl,
    String? courseGrade,
    SessionFormat? sessionFormat,
    int? totalSessions,
    List<String>? syllabusOverview,
    SkillVerificationStatus? verificationStatus,
    String? rejectionReason,
    List<SkillProof>? proofs,
  }) {
    return TutorSkill(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      proficiency: proficiency ?? this.proficiency,
      description: description ?? this.description,
      skillTags: skillTags ?? this.skillTags,
      objectiveTemplates: objectiveTemplates ?? this.objectiveTemplates,
      portfolioUrl: portfolioUrl ?? this.portfolioUrl,
      courseGrade: courseGrade ?? this.courseGrade,
      sessionFormat: sessionFormat ?? this.sessionFormat,
      totalSessions: totalSessions ?? this.totalSessions,
      syllabusOverview: syllabusOverview ?? this.syllabusOverview,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      proofs: proofs ?? this.proofs,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        category,
        proficiency,
        description,
        skillTags,
        objectiveTemplates,
        portfolioUrl,
        courseGrade,
        sessionFormat,
        totalSessions,
        syllabusOverview,
        verificationStatus,
        rejectionReason,
        proofs,
      ];
}
