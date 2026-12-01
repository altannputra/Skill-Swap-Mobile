# Spesifikasi Desain & Rencana Arsitektur Milestone 2
## Eksplorasi Katalog Keahlian & Booking Sesi Kampus (SkillSwap)

> **Dokumen Induk:** SKPL-SkillSwap-2026-001 (Revisi 2.1 UTS Standard) & `PRD_ENHANCED.md`  
> **Target Pengguna:** Mahasiswa Universitas Dian Nuswantoro (UDINUS)  
> **Prinsip Utama:** Zero-Fiat Economy (1 Token = 1 Sesi), 100% Real Material Icons (Tanpa Emoji), Claymorphism-lite × Dinus Navy.

---

## 1. Kebutuhan Fungsional Milestone 2

Berdasarkan SKPL v2.1 dan PRD Enhanced, Milestone 2 berfokus pada **Proses 1.0 (Manajemen Profil Keahlian)** dan **Proses 2.0 (Pemesanan Sesi & Escrow Token)**:

| ID Kebutuhan | Nama Fungsional | Deskripsi Alur & Aturan Bisnis |
|---|---|---|
| **SKPL-SKW-F02** | Katalog Keahlian & Kemahiran | Menampilkan keahlian mahasiswa per kategori (Mobile, Web, UI/UX, Data, dll.) dengan badge tingkat kemahiran (`BEGINNER`, `INTERMEDIATE`, `ADVANCED`). |
| **SKPL-SKW-F03** | Verifikasi Portofolio Calon Tutor | Menampilkan status tutor terverifikasi (`APPROVED`), reputasi akademik, nilai KHS/portofolio project, rating bintang (1–5), dan Trust Score. |
| **SKPL-SKW-F04** | Pencarian & Booking Titik Temu | Learner mencari tutor, memilih jadwal tatap muka/online, dan memilih titik temu resmi kampus UDINUS *upfront* dengan catatan meja spesifik. |
| **SKPL-SKW-F05** | Penjaminan Saldo Escrow (Lock 1 Token) | Sistem menahan 1 Token Learner ke status penjaminan (`ESCROW_HOLD`) saat booking diajukan. Saldo berkurang 1 sementara hingga sesi divalidasi. |
| **SKPL-SKW-F09** | Bukti Capaian Belajar (*Proof of Learning*) | Learner mencantumkan 1–3 target capaian materi saat booking yang menjadi kontrak belajar wajib diceklis saat sesi tatap muka selesai. |

---

## 2. Struktur Arsitektur Feature-First (`lib/features/explore/`)

Sesuai standar `docs/ARCHITECTURE_RULES.md` dan `GEMINI.md`:

```
lib/features/explore/
├── domain/
│   ├── entities/
│   │   ├── skill_category.dart        # Kategori keahlian (Mobile, Web, Design, dll.)
│   │   ├── tutor_skill.dart           # Keahlian yang diajarkan (judul, kemahiran, KHS/portofolio)
│   │   ├── tutor_profile.dart         # Profil lengkap tutor (NIM, trust score, total sesi, rating)
│   │   └── booking_request.dart       # Entitas tiket booking (jadwal, titik temu, target capaian)
│   ├── repositories/
│   │   └── explore_repository.dart    # Abstract contract repository
│   └── usecases/
│       ├── get_tutors_usecase.dart    # Mengambil daftar tutor dengan query & filter
│       ├── get_tutor_detail_usecase.dart # Mengambil detail lengkap tutor & portofolio
│       └── create_booking_usecase.dart   # Mengajukan booking & lock 1 token escrow
├── data/
│   ├── datasources/
│   │   └── mock_explore_data_source.dart # Mock data realistis mahasiswa UDINUS
│   ├── models/
│   │   ├── tutor_profile_model.dart
│   │   └── tutor_skill_model.dart
│   └── repositories/
│       └── mock_explore_repository_impl.dart
└── presentation/
    ├── cubit/
    │   ├── explore_cubit.dart         # State management katalog pencarian & filter
    │   ├── explore_state.dart
    │   ├── booking_cubit.dart         # State management formulir booking & escrow
    │   └── booking_state.dart
    ├── pages/
    │   ├── explore_page.dart          # Layar utama katalog tutor (Tab 3 & tombol Cari Tutor)
    │   ├── tutor_detail_page.dart     # Layar detail profil tutor & portofolio
    │   └── booking_page.dart          # Layar formulir booking titik temu kampus & escrow lock
    └── widgets/
        ├── tutor_card.dart            # Kartu profil tutor — multi-kategori badges, skill count
        ├── category_filter_chips.dart # Horizontal scroll filter berbasis SkillCategory enum + icon
        ├── campus_meeting_spot_picker.dart # Dropdown / picker titik temu resmi kampus UDINUS
        └── learning_objectives_input.dart  # Collaborative Template Pattern: template tutor + edit learner
```

---

## 3. Desain Komponen UI & Wireframe Layar

### 3.1 Layar 1: `ExplorePage` (Katalog Pencarian Tutor)
- **Top Dinus Navy Header:**
  - Judul *"Eksplorasi Keahlian"*, subjudul *"Katalog Tutor Mahasiswa UDINUS"*.
  - Search bar interaktif — full-text search meliputi nama, skill title, NIM, prodi, dan skillTags.
- **Horizontal Category Chips (SkillCategory Enum):**
  - Setiap chip menampilkan `icon` + `label` dari enum, dengan warna aksen unik per kategori.
  - Kategori: Semua · Teknologi & IT · Bahasa & Komunikasi · Sains & Matematika · Bisnis & Manajemen · Desain & Kreatif · Jaringan & Sistem.
  - **Filter logic:** tutor muncul jika minimal 1 skillnya cocok kategori dipilih (`skills.any`).
  - Filter tingkat kemahiran: *Beginner*, *Intermediate*, *Advanced* (toggle).
- **Tutor Cards List (`TutorCard`):**
  - Kartu putih radius 20dp dengan 2-layer clay shadow.
  - Avatar DiceBear Thumbs berdasarkan NIM mahasiswa.
  - Badge verifikasi tutor (`Icons.verified_rounded`).
  - **Multi-Category Badges:** Semua kategori unik dari skill tutor ditampilkan sebagai chip berwarna.
  - Pill Keahlian Utama + Badge Kemahiran (*Flutter BLoC • Advanced*).
  - Metrik: Trust Score, Rating, Total Sesi, jumlah skill.

---

### 3.2 Layar 2: `TutorDetailPage` (Detail Profil & Portofolio KHS)
- **Header Mahasiswa:**
  - Avatar 72dp, nama, NIM, Fakultas, kampus UDINUS.
  - Metrik reputasi: Trust Score, Rating, Total Sesi.
- **Daftar Skill dengan Category Badge:**
  - Setiap skill menampilkan `SkillCategory.icon + label` dan proficiency badge.
  - Template capaian belajar tutor (objectiveTemplates) ditampilkan sebagai preview.
- **Ulasan Mahasiswa:** Testimoni real tanpa emoji.
- **Sticky Bottom:** "Biaya: 1 Token" + tombol "Ajukan Booking Sesi".

---

### 3.3 Layar 3: `BookingPage` (Pemesanan Titik Temu & Kunci Escrow)
- **Mode Pertemuan:** Segmented control Offline ⇄ Online (GMeet).
- **Titik Temu Kampus Resmi (SKPL-SKW-F04):**
  - 4 titik temu UDINUS + catatan posisi meja spesifik.
- **Target Capaian Belajar — Collaborative Template Pattern (SKPL-SKW-F09):**
  - **Template dari Tutor:** Widget menampilkan `objectiveTemplates` dari `TutorSkill` yang dipilih.
  - Learner tap template → auto-isi ke slot yang kosong (dengan visual check hijau jika sudah dipilih).
  - Learner tetap bisa mengedit, menghapus, atau menambah target custom (maks. 3).
  - Tombol "Tambah Target Custom" tersedia jika slot < 3.
  - Ini menggabungkan guidance tutor + ownership learner (best practice pedagogi).
- **Kartu Escrow (SKPL-SKW-F05):**
  - Saldo saat ini, biaya -1 Token, sisa saldo. Smart escrow guarantee note.
- **Konfirmasi:** "Konfirmasi & Kunci 1 Token Escrow".

---

## 4. Keputusan Arsitektur Data — SkillCategory Taxonomy

### Dua Level Taxonomy

| Level | Entitas | Contoh | Siapa yang Tentukan |
|---|---|---|---|
| **Level 1** | `SkillCategory` (enum tetap) | `teknologi`, `bahasa`, `desain` | Sistem (fixed enum) |
| **Level 2** | `TutorSkill.title` (bebas) | "Flutter & Clean Arch", "Laravel 11" | Tutor (saat daftar) |

### Filter Logic
- Filter kategori: `tutor.skills.any((s) => s.category.label == selectedCategory.label)`
- Full-text search: title + description + skillTags
- Satu tutor bisa punya skill di **banyak kategori berbeda** — card-nya tetap muncul di semua kategori yang relevan.

---

## 5. Integrasi dengan Shell Navigasi Utama

1. **Tab 3 ("Eksplor")** pada `MainNavigationShell` langsung menampilkan `ExplorePage`.
2. Tombol **"Cari Tutor"** pada `QuickActionsGrid` di beranda langsung membuka `ExplorePage`.
3. Setelah booking berhasil:
   - Saldo dompet di beranda berkurang 1 token ke status *Locked in Escrow*.
   - Sesi baru muncul di `AttendanceHeroCard`.
