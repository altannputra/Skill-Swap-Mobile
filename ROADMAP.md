# SkillSwap - Project Roadmap & Development Milestones (Standarisasi UTS RPL)

Dokumen ini adalah acuan kerja utama (*Single Source of Truth*) untuk pelacakan progres implementasi **SkillSwap**, baik pada sisi Client Mobile (**Flutter**) maupun Backend (**Laravel REST API**), disinkronkan secara ketat dengan **SKPL-SkillSwap-2026-001 (Revisi 2.1 / 2.2 for UTS)**.

---

## 📊 Status Ringkasan Proyek

- **Metodologi:** Iterative Waterfall / V-Model (Standar Rekayasa Perangkat Lunak)
- **Scope Baseline:** 11 Kebutuhan Fungsional Inti (SKPL-SKW-F01 s/d F11) & 4 Data Store Utama (D1 s/d D4)
- **Current Phase:** Persiapan Eksekusi Backend Milestone 1 (Laravel 11 REST API)
- **Tech Stack:**
  - Frontend: Flutter (Dart) — Feature-First Clean Architecture
  - Backend: Laravel 11.x (PHP 8.2+) — Action-Service Layer
  - Database: MySQL 8.0 (InnoDB ACID Transactions & Pessimistic Locking)

---

## 🎯 Milestone Checklist (Aligned with SKPL v2.1 Core Happy Path)

### 🔴 Milestone 1: The Core Value Loop (Paling Kritis / Core Engine)
> **Fokus:** Mengimplementasikan mesin transaksi barter token ekonomi tertutup (Escrow) dan validasi kehadiran (QR 60s & OTP 180s) sesuai DFD Level 1 (Proses 2.0 & 3.0) serta SKPL-SKW-F04, F05, F06, F07, F08, F11.

- [ ] **Backend - Database Migrations & Models (Data Stores D1, D2, D3 & Ledger):**
  - [ ] Migration tabel `users` (D1 - fields: `nim`, `faculty`, `major`, `balance` default 3, `trust_score` default 100).
  - [ ] Migration tabel `skills` (D2 - fields: `category_id`, `title`, `proficiency_level`, `portfolio_url`, `verification_status`).
  - [ ] Migration tabel `bookings` (D3 - fields: `booking_code`, `learner_id`, `tutor_id`, `skill_id`, `session_format` (quick_clinic / mastery_series), `current_session_number`, `total_planned_sessions`, `scheduled_start`, `scheduled_end`, `meeting_spot`, `location_notes`, `otp_code`, `otp_expires_at`, `otp_failed_attempts`, `learning_objectives`, `status`, `escrow_status`).
  - [ ] Migration tabel `token_transactions` (Ledger akuntansi immutable double-entry).
- [ ] **Backend - Business Logic & Services (Escrow & Presensi):**
  - [ ] Implementasi `TokenLedgerService` dengan `DB::transaction()` & `lockForUpdate()` (Invariant 1).
  - [ ] Action `HoldEscrowAction` (-1 token dari balance Learner ke status penjaminan per milestone pertemuan - F05).
  - [ ] Action `ReleaseEscrowAction` (+1 token ke balance Tutor saat presensi tervalidasi & review terisi - F11).
  - [ ] Action `RefundEscrowAction` (100% refund ke Learner jika booking ditolak/timeout 24 jam - F06).
  - [ ] Action `ScheduleNextMilestoneAction` (Buka slot penjadwalan pertemuan berikutnya untuk format Mastery Series).
  - [ ] Service `AttendanceValidationService` (F07 & F08: Dynamic QR TOTP 60s, OTP 4-digit CSPRNG expired 3 menit / 180s dengan brute-force lock 3x, guard sesi min. 30 menit).
- [ ] **Backend - API Endpoints & FormRequests:**
  - [ ] `POST /api/v1/bookings` (F04 & F05 - buat booking titik temu kampus & lock 1 token).
  - [ ] `POST /api/v1/bookings/{id}/confirm` & `/decline` (F06 - konfirmasi Tutor SLA 24 jam).
  - [ ] `POST /api/v1/attendance/generate` (F08 - generate Dynamic QR & OTP di sisi Learner).
  - [ ] `POST /api/v1/attendance/verify` (F08 - verifikasi input OTP di sisi Tutor).
- [ ] **Frontend (Flutter) - Integrasi API:**
  - [ ] Implementasi HTTP Remote DataSource (Dio) menggantikan MockHomeDataSource.
  - [ ] Integrasi dialog presensi OTP/QR ke endpoint API validasi real.
  - [ ] Tampilkan saldo real dan status sesi aktif dari backend.

---

### 🟠 Milestone 2: Fitur Pendukung Sidang & Anti-Bangkrut (Solo-Friendly)
> **Fokus:** Menghilangkan celah pertanyaan dosen penguji terkait akuntabilitas pembelajaran (*Proof of Learning*) dan memastikan kelancaran simulasi demo 1 smartphone.

- [ ] **Checklist Bukti Capaian Belajar / Proof of Learning (SKPL-SKW-F09):**
  - [ ] Backend: Dukungan penyimpanan array JSON `learning_objectives` pada tabel `bookings`.
  - [ ] Flutter: Tampilan checklist interaktif capaian materi sebelum dialog validasi presensi selesai.
  - [ ] Flutter: Dukungan format **Quick Clinic (1 Sesi)** vs **Mastery Curriculum Series (2-3 Sesi)** dengan penahanan token per milestone (*Next Milestone Booking*).
- [x] **Emergency Faucet (Pemulihan Saldo 0):**
  - [ ] Backend: Endpoint `POST /api/v1/wallet/emergency-faucet` (validasi saldo == 0 & memiliki minimal 1 skill).
  - [ ] Backend: Catat tipe mutasi `EMERGENCY_FAUCET` pada `token_transactions`.
  - [x] Flutter: Banner pemulihan otomatis jika saldo habis dan tombol klaim +1 token darurat (`EmergencyFaucetCard`).
- [ ] **Role Switcher (Demo Simulator Sidang):**
  - [ ] Flutter: Switcher instan Mode Learner ⇄ Mode Tutor di header app bar untuk simulasi interaksi 2 pengguna dalam 1 smartphone.

---

### 🟡 Milestone 3: Discovery & Profiling Keahlian (Proses 1.0 DFD)
> **Fokus:** Mahasiswa dapat mencari tutor berkualitas, melihat portofolio terverifikasi, dan menyepakati titik temu aman di lingkungan kampus (SKPL-SKW-F02, F03, F04).

- [ ] **Manajemen Profil & Verifikasi Kualifikasi Tutor (SKPL-SKW-F02 & F03):**
  - [ ] Backend: Endpoint `GET /api/v1/skills` (hanya menampilkan keahlian yang berstatus `APPROVED`).
  - [ ] Backend: Endpoint `POST /api/v1/skills` (input keahlian + tautan portofolio/KHS).
  - [ ] Backend: Endpoint internal Admin `POST /api/v1/admin/skills/{id}/verify` (`APPROVED` / `REJECTED`).
  - [ ] Flutter: Halaman katalog keahlian dengan filter kategori, tingkat kemahiran, dan badge verifikasi tutor.
  - [ ] Flutter: Form pendaftaran keahlian baru beserta input tautan portofolio/bukti nilai.
- [ ] **Formulir Pemesanan Sesi & Titik Temu Kampus (SKPL-SKW-F04):**
  - [ ] Flutter: Formulir pemesanan sesi lengkap dengan pilihan titik temu resmi kampus (*upfront selection*: Perpustakaan Lt. 2, Gedung H, Kantin) dan catatan meja spesifik.
  - [ ] Flutter: Tautan eksternal ke Google Maps web (`https://maps.google.com/?q=...`) untuk navigasi gedung kampus tanpa biaya SDK.

---

### 🟢 Milestone 4: Review, Trust Score & Evaluasi (Proses 4.0 DFD)
> **Fokus:** Menutup siklus barter token dengan penilaian kualitas belajar, pembaruan reputasi akademik, dan pencairan token escrow (SKPL-SKW-F10 & F11).

- [ ] **Review, Rating & Verifikasi Capaian (SKPL-SKW-F10 & D4 `reviews`):**
  - [ ] Backend: Migration tabel `reviews` (D4).
  - [ ] Backend: Endpoint `POST /api/v1/reviews` (bintang 1-5, komentar kedisiplinan, checklist capaian belajar terverifikasi).
  - [ ] Flutter: Formulir ulasan bintang 1-5 dan evaluasi sikap Tutor.
- [ ] **Pencairan Token Escrow & Trust Score (SKPL-SKW-F11):**
  - [ ] Backend: Mutasi kredit +1 token ke Tutor (`ESCROW_RELEASE`) pasca review diserahkan.
  - [ ] Backend: Penambahan Trust Score (+2 poin untuk sesi sukses).
  - [ ] Backend: Scheduled Task / Command `ReleaseExpiredEscrowJob` (Auto-Release SLA 48 Jam jika Learner pasif).

---

### 🔵 Milestone 5: Autentikasi Mahasiswa, Polishing & Persiapan Ujian RPL
> **Fokus:** Autentikasi email institusi UDINUS, kerapian UI, dan persiapan artefak pengujian untuk sidang (SKPL-SKW-F01 & NFR).

- [ ] **Autentikasi Mahasiswa UDINUS (SKPL-SKW-F01):**
  - [ ] Backend: Validasi format email institusi (`[NIM]@mhs.dinus.ac.id`) dan NIM unik sivitas akademika.
  - [ ] Backend: Endpoint `POST /api/v1/auth/register` (input: nama, nim, email autofill, fakultas, prodi, password).
  - [ ] Backend: Endpoint `POST /api/v1/auth/verify-email-otp` (verifikasi OTP 6-digit 1 kali aktivasi akun -> set `email_verified_at`, kreditkan 3 Starter Token `INITIAL_GRANT`, inisialisasi Trust Score 100 poin).
  - [ ] Backend: Endpoint `POST /api/v1/auth/login` (login rutin via Email Kampus/NIM + Password tanpa OTP -> kembalikan Sanctum Bearer Token).
  - [ ] Flutter: Layar Registrasi mahasiswa dengan autofill domain `@mhs.dinus.ac.id` saat input NIM.
  - [ ] Flutter: Layar Verifikasi OTP 1 Kali (Aktivasi Akun Registrasi).
  - [ ] Flutter: Layar Login Mahasiswa (Email/NIM + Password praktis tanpa OTP).
- [x] **Riwayat Mutasi Dompet (Ledger Screen):**
  - [x] Flutter: Layar riwayat mutasi token (kredit + / debit -) langsung dari `token_transactions` (`WalletLedgerPage`).
  - [x] Flutter: Edukasi Closed Economy & transparansi zero fiat (1 Token = 1 Jam).
- [x] **Profil Mahasiswa & Kualifikasi Tutor (SKPL-SKW-F02 & F03):**
  - [x] Flutter: Layar profil mahasiswa UDINUS (`ProfilePage`), meteran Trust Score (100 Poin), dan manajemen keahlian mengajar.
  - [x] Flutter: Form dan modal bottom sheet tambah keahlian baru beserta bukti nilai KHS/portofolio.
- [ ] **Dokumentasi & Artefak Pengujian:**
  - [ ] Dump skema database final D1 s/d D4 untuk Laporan RPL.
  - [ ] Skenario pengujian Black Box untuk 11 Kebutuhan Fungsional Inti (F01 s/d F11).

---

## 🔮 Phase 2 Backlog (Rencana Pengembangan Lanjutan / Deferred)

Fitur-fitur sekunder berikut resmi ditunda ke Tahap 2 pasca-UTS sesuai keputusan ruang lingkup akademik:
1. **Reverse Marketplace (Skill Request Board):** Tabel `skill_requests`.
2. **In-App Coordination Chat (WebSockets/REST):** Tabel `chat_messages`.
3. **Dispute Resolution & Sengketa Administratif:** Tabel `disputes`.
4. **Validasi KHS/Transkrip berbasis AI/OCR:** Otomatisasi pembacaan file PDF transkrip.
5. **Indoor Campus Navigation SDK:** Integrasi peta interaktif gedung dan geofencing GPS.

---

## 📝 Catatan Pembaruan Progres
| Tanggal | Dokumen Acuan | Keterangan Pembaruan | Status |
|---|---|---|---|
| 2026-10-27 | PRD v1.0 | Inisiasi arsitektur Flutter, Dark Theme, & mock UI | Selesai |
| 2026-10-28 | PRD v2.0 & SKPL v2 | Penambahan fitur solo-friendly (Faucet, Proof of Learning, Role Switcher) | Selesai |
| 2026-11-14 | SKPL v2.1 (Standarisasi UTS) | Penataan ulang ke 11 Kebutuhan Inti (F01-F11), 4 DFD Level 1, 4 Data Store (D1-D4), dan penundaan resmi Phase 2 | Selesai |
| 2026-11-22 | SKPL v2.2 & GEMINI.md | Implementasi 5 Tab Penuh (Home, Presensi, Eksplor, Dompet Ledger, Profil) & Dua Format Sesi (Quick Clinic vs Mastery Series) | Selesai |
