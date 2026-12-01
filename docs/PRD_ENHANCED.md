# SkillSwap - Product Requirements Document (PRD) Enhanced

**Versi Dokumen:** 2.1 (Standarisasi UTS RPL & Solo-Developer Scope)  
**Status:** Approved for Core Development (UTS RPL Baseline)  
**Target Platform:** Mobile App (Flutter) & Backend (Laravel REST API + MySQL)  
**Konteks:** Peer-to-Peer Skill Sharing untuk Mahasiswa Perguruan Tinggi (UDINUS)  
**Dokumen Induk:** SKPL-SkillSwap-2026-001 (Revisi 2.1 / 2.2 for UTS)  

---

## 1. Executive Summary & Problem-Solution Fit

### 1.1 Masalah Utama
1. **Mentoring Satu Arah (Freeloader):** Pengguna hanya ingin menerima bimbingan gratis tanpa bersedia berbagi keahlian mereka.
2. **Ghosting & Ketidakhadiran:** Janji temu belajar sering dibatalkan sepihak tanpa konsekuensi, atau salah satu pihak tidak hadir di lokasi pertemuan fisik kampus.
3. **Review Deadlock:** Sesi telah selesai, namun salah satu pihak enggan mengisi ulasan sehingga pencairan token menggantung selamanya.
4. **Supply-Demand Mismatch:** Mahasiswa yang ingin belajar keahlian spesifik kesulitan mencari tutor terverifikasi yang kompeten.

### 1.2 Solusi Inti (Core Solution)
SkillSwap menerapkan **Ekonomi Token Tertutup (Zero Cash)** yang dikawal oleh sistem **Smart Escrow** dan **Validasi Kehadiran Dua Arah (Dynamic QR Code TOTP 60 Detik + 4-digit OTP Fallback 180 Detik)**. Setiap 1 jam belajar bernilai 1 Token. Sistem bertindak sebagai penengah (*smart broker*) yang menahan token hingga verifikasi kehadiran dan ulasan tuntas.

---

## 2. Pemodelan Sistem Baku (Standar UTS RPL & Yourdon/DeMarco)

Sesuai dokumen **SKPL v2.1 (Standarisasi UTS)**, sistem dirasionalisasikan ke alur utama (*Core Happy Path*) guna memenuhi standar baku ujian Rekayasa Perangkat Lunak:
- **3 Entitas Eksternal Murni:**
  1. **Mahasiswa (Learner):** Mencari keahlian, booking sesi titik temu kampus, menampilkan kode presensi OTP/QR, checklist capaian belajar, mengisi review.
  2. **Mahasiswa (Tutor):** Mendaftarkan keahlian & link portofolio KHS, konfirmasi booking (SLA 24h), input kode OTP presensi, verifikasi checklist belajar, menerima pencairan token (+1 token).
  3. **Admin (Dosen / Pengelola):** Mengelola master kategori, memvalidasi kualifikasi calon tutor (`verification_status: APPROVED`).
  *(Catatan: Logika scheduler/cron 24h & 48h adalah mekanisme internal proses, bukan entitas eksternal).*
- **4 Proses Utama DFD Level 1:**
  - **Proses 1.0:** Manajemen Pengguna & Profil Keahlian (F01, F02, F03)
  - **Proses 2.0:** Pemesanan Sesi & Escrow Token (F04, F05, F06)
  - **Proses 3.0:** Validasi Kehadiran & Capaian Belajar (F07, F08, F09)
  - **Proses 4.0:** Penilaian (Review) & Pencairan Token (F10, F11)
- **4 Data Store Relasional (D1 s/d D4):**
  - **D1: `users`** (Akun Mahasiswa, Saldo Token Aktif, Trust Score)
  - **D2: `skills`** (Katalog Keahlian Barter, Portofolio KHS, Status Verifikasi Admin)
  - **D3: `bookings`** (Tiket Sesi, Titik Temu Kampus, Presensi OTP/QR, Multi-Session, Escrow Status, Target Capaian)
  - **D4: `reviews`** (Rating 1-5 Bintang, Evaluasi Sikap, Bukti Capaian Belajar)

---

## 3. Matriks 11 Kebutuhan Fungsional Inti (Core Happy Path - SKPL v2.1)

| ID Kebutuhan | Nama Kebutuhan Fungsional | Deskripsi Alur & Aturan Bisnis | Proses DFD | Data Store Terkait |
|---|---|---|---|---|
| **SKPL-SKW-F01** | Registrasi Akun Mahasiswa & Starter 3 Token | Registrasi via email kampus terverifikasi (`@mhs.dinus.ac.id`), verifikasi kode OTP 6-digit 1 kali untuk aktivasi akun. Login harian hanya menggunakan Email/NIM + Password (tanpa OTP). Pasca verifikasi OTP akun otomatis memperoleh modal awal 3 Token dan inisialisasi Trust Score 100 poin. | 1.1 | D1 (`users`) |
| **SKPL-SKW-F02** | Manajemen Profil & Portofolio Keahlian Barter | Mahasiswa mendaftarkan keahlian yang siap diajarkan: taksonomi kategori, tingkat kemahiran (`BEGINNER`, `INTERMEDIATE`, `ADVANCED`), deskripsi materi, serta lampiran link portofolio project/KHS. | 1.2 | D2 (`skills`) |
| **SKPL-SKW-F03** | Verifikasi Kualifikasi Calon Tutor oleh Admin | Admin memeriksa berkas portofolio/nilai calon tutor. Keahlian memiliki status (`PENDING`, `APPROVED`, `REJECTED`) dan hanya yang berstatus `APPROVED` yang tayang di katalog publik. | 1.3 | D2 (`skills`) |
| **SKPL-SKW-F04** | Pencarian Katalog & Pemesanan Sesi (Booking Titik Temu) | Learner menelusuri katalog tutor terverifikasi, memilih jadwal tatap muka, dan menentukan titik temu kampus resmi *upfront* (Perpustakaan Lt. 2, Gedung H, Kantin) beserta catatan meja spesifik. | 2.1 | D2 (`skills`), D3 (`bookings`) |
| **SKPL-SKW-F05** | Penjaminan Saldo Escrow (Lock 1 Token per Jam) | Sistem mengunci (*hold*) 1 Token milik Learner ke status penjaminan (`ESCROW_HOLD`) secara atomik dan aman saat pemesanan diajukan. | 2.2 | D1 (`users`), D3 (`bookings`) |
| **SKPL-SKW-F06** | Konfirmasi Tutor SLA 24 Jam & Multi-Session Tracking | Tutor wajib merespons booking maksimal 24 jam (*Accept/Decline*). Jika timeout, sistem otomatis me-refund 100% token ke Learner. Sistem juga melacak nomor sesi berjalan (`current_session_number`) dan total rencana sesi (`total_planned_sessions`). | 2.3 | D3 (`bookings`) |
| **SKPL-SKW-F07** | Proteksi Durasi Sesi Minimal 30 Menit (Anti-Collusion) | Tombol presensi kehadiran hanya aktif minimal 30 menit setelah jadwal sesi dimulai. Sistem membatasi interaksi barter antar 2 akun yang sama maksimal 2x per 7 hari guna mencegah rotasi token fiktif. | 3.1 | D3 (`bookings`) |
| **SKPL-SKW-F08** | Validasi Kehadiran Dua Arah (OTP 4-Digit 180s & Dynamic QR) | Di lokasi pertemuan kampus, Learner menampilkan Dynamic QR Code (TOTP refresh 60s) dan kode cadangan 4-digit numerik OTP CSPRNG masa berlaku ketat 3 menit (180 detik). Tutor menginput kode OTP (maksimal 3x salah). | 3.2, 3.3 | D3 (`bookings`) |
| **SKPL-SKW-F09** | Checklist Bukti Capaian Belajar (*Proof of Learning*) | Learner mencantumkan 1–3 target capaian materi saat booking. Target ini wajib dicentang dan disepakati bersama oleh Tutor dan Learner saat sesi selesai sebagai bukti pertanggungjawaban akademik. | 3.3 | D3 (`bookings`), D4 (`reviews`) |
| **SKPL-SKW-F10** | Penilaian (Review) & Rating Bintang 1–5 | Pasca presensi kehadiran tervalidasi, Learner mengisi evaluasi bintang 1–5 dan ulasan sikap/kedisiplinan Tutor yang tersimpan permanen di basis data. | 4.1 | D4 (`reviews`) |
| **SKPL-SKW-F11** | Pencairan Token Escrow (+1 Token) & Pembaruan Trust Score | Sistem mencairkan 1 Token escrow ke saldo aktif Tutor setelah review diserahkan (atau via Auto-Release SLA 48 Jam jika Learner pasif), serta memberikan reward Trust Score (+2 poin) atas sesi sukses. | 4.2, 4.3 | D1 (`users`), D3 (`bookings`) |

---

## 4. Fitur Akselerasi Presentasi & Pengujian Solo Developer

Untuk mempermudah simulasi demonstrasi di hadapan dosen penguji dalam 1 smartphone:
1. **Role Switcher (Mode Learner ↔ Mode Tutor):**
   - Mengubah tampilan antarmuka secara instan dalam 1 klik tanpa perlu re-login.
   - Mode Learner: menampilkan QR Code dinamis dan kode 4-digit OTP.
   - Mode Tutor: menyediakan dialog input 4-digit OTP untuk langsung menyelesaikan sesi.
2. **Emergency Faucet (Pemulihan Saldo 0):**
   - Memberikan +1 token darurat jika saldo mahasiswa habis (0 token) dan memiliki minimal 1 keahlian aktif di profilnya agar tidak terjadi *token starvation*.
3. **Simulasi Saldo Cepat:**
   - Fitur tap pada saldo dompet untuk demonstrasi skenario saldo cukup vs saldo habis saat pengujian Black Box.

---

## 5. Desain Skema Database Relasional (MySQL)

Sesuai pemodelan data **SKPL v2.1 (Standarisasi UTS)**, skema basis data dirampingkan menjadi **4 Data Store Utama (D1 s/d D4)** untuk alur utama barter, dilengkapi tabel mutasi akuntansi (*double-entry ledger*) dan arsip rancangan fitur Phase 2:

```sql
-- ========================================================
-- DATA STORE UTAMA (CORE UTS HAPPY PATH: D1 s/d D4)
-- ========================================================

-- D1. Tabel Users & Wallets
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    email_verified_at TIMESTAMP NULL,
    password VARCHAR(255) NOT NULL,
    nim VARCHAR(50) NOT NULL UNIQUE,
    faculty VARCHAR(100) NOT NULL,
    major VARCHAR(100) NOT NULL,
    bio TEXT NULL,
    balance INT NOT NULL DEFAULT 3, -- Starter modal 3 token
    trust_score INT NOT NULL DEFAULT 100, -- Basis reputasi 100 poin
    is_suspended BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL
);

-- D2. Tabel Skills (Katalog Keahlian & Portofolio KHS)
CREATE TABLE skills (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    category_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(150) NOT NULL,
    proficiency_level ENUM('BEGINNER', 'INTERMEDIATE', 'ADVANCED') NOT NULL,
    description TEXT NULL,
    portfolio_url VARCHAR(255) NULL,
    verification_status ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'APPROVED',
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- D3. Tabel Bookings & Presensi (Pusat Transaksi Barter & Escrow)
CREATE TABLE bookings (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    booking_code VARCHAR(32) NOT NULL UNIQUE,
    learner_id BIGINT UNSIGNED NOT NULL,
    tutor_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    scheduled_start DATETIME NOT NULL,
    scheduled_end DATETIME NOT NULL,
    meeting_spot VARCHAR(100) NOT NULL, -- Pilihan titik temu kampus resmi upfront
    location_notes VARCHAR(255) NULL, -- Catatan meja spesifik
    otp_code VARCHAR(4) NOT NULL, -- 4-digit numeric OTP CSPRNG fallback
    otp_expires_at DATETIME NOT NULL, -- Masa berlaku ketat 3 menit (180 detik)
    otp_failed_attempts INT NOT NULL DEFAULT 0, -- Maksimal 3x salah (brute-force lock)
    current_session_number INT NOT NULL DEFAULT 1, -- Multi-session tracking
    total_planned_sessions INT NOT NULL DEFAULT 1,
    learning_objectives JSON NULL, -- 1-3 Target Capaian Belajar (Proof of Learning)
    status ENUM('REQUESTED', 'CONFIRMED', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'REQUESTED',
    escrow_status ENUM('HELD', 'RELEASED', 'REFUNDED') NOT NULL DEFAULT 'HELD',
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    FOREIGN KEY (learner_id) REFERENCES users(id),
    FOREIGN KEY (tutor_id) REFERENCES users(id),
    FOREIGN KEY (skill_id) REFERENCES skills(id)
);

-- D4. Tabel Reviews & Evaluasi (Penilaian & Bukti Belajar)
CREATE TABLE reviews (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    booking_id BIGINT UNSIGNED NOT NULL,
    reviewer_id BIGINT UNSIGNED NOT NULL,
    reviewee_id BIGINT UNSIGNED NOT NULL,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT NULL,
    proof_of_learning_verified BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NULL,
    FOREIGN KEY (booking_id) REFERENCES bookings(id),
    FOREIGN KEY (reviewer_id) REFERENCES users(id),
    FOREIGN KEY (reviewee_id) REFERENCES users(id)
);

-- ========================================================
-- TABEL PENDUKUNG AUDIT & INTEGRITAS AKUNTANSI (INVARIANT 1)
-- ========================================================

-- Kategori Keahlian Barter
CREATE TABLE categories (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(100) NOT NULL UNIQUE
);

-- Immutable Ledger Transaksi Token (Double-Entry Audit Trail)
CREATE TABLE token_transactions (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    booking_id BIGINT UNSIGNED NULL,
    type ENUM('INITIAL_GRANT', 'ESCROW_HOLD', 'ESCROW_RELEASE', 'ESCROW_REFUND', 'EMERGENCY_FAUCET', 'ADMIN_ADJUSTMENT') NOT NULL,
    amount INT NOT NULL, -- Positif untuk kredit, negatif untuk debit
    balance_after INT NOT NULL,
    description VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- ========================================================
-- TABEL ARSIP PENGEMBANGAN LANJUTAN (PHASE 2 / FUTURE WORK)
-- ========================================================

-- Sengketa & Arbitrase (Phase 2)
CREATE TABLE disputes (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    booking_id BIGINT UNSIGNED NOT NULL UNIQUE,
    complainant_id BIGINT UNSIGNED NOT NULL,
    reason VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    evidence_urls JSON NULL,
    verdict ENUM('PENDING', 'REFUND_LEARNER', 'RELEASE_TUTOR', 'DISMISSED') NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMP NULL,
    FOREIGN KEY (booking_id) REFERENCES bookings(id),
    FOREIGN KEY (complainant_id) REFERENCES users(id)
);

-- Log Chat Koordinasi (Phase 2)
CREATE TABLE chat_messages (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    booking_id BIGINT UNSIGNED NOT NULL,
    sender_id BIGINT UNSIGNED NOT NULL,
    message TEXT NOT NULL,
    is_quick_chip BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
    FOREIGN KEY (sender_id) REFERENCES users(id)
);

-- Reverse Marketplace Request Board (Phase 2)
CREATE TABLE skill_requests (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    requester_id BIGINT UNSIGNED NOT NULL,
    category_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(150) NOT NULL,
    preferred_schedule VARCHAR(100) NOT NULL,
    status ENUM('OPEN', 'OFFERED', 'FULFILLED', 'CANCELLED') NOT NULL DEFAULT 'OPEN',
    created_at TIMESTAMP NULL,
    FOREIGN KEY (requester_id) REFERENCES users(id) ON DELETE CASCADE
);
```

---

## 6. Kebutuhan Non-Fungsional (Non-Functional Requirements - SKPL-SKW-NF01 s/d NF06)

Sesuai dokumen spesifikasi **SKPL v2.1 (Standarisasi UTS)**, sistem memenuhi 6 parameter kualitas perangkat lunak:

| ID Kebutuhan | Parameter Kualitas | Deskripsi & Batasan Kinerja |
|---|---|---|
| **SKPL-SKW-NF01** | **Availability** | Sistem backend dan API menjamin tingkat ketersediaan (*uptime*) minimal 98% selama jam aktif perkuliahan mahasiswa. |
| **SKPL-SKW-NF02** | **Reliability & Fault Tolerance** | Kode OTP 4-digit numerik digenerate via CSPRNG dengan masa berlaku ketat 3 menit (180 detik) dan proteksi *brute-force* (terkunci pasca 3x kesalahan input berturut-turut). Dynamic QR TOTP berganti setiap 60 detik. Mekanisme internal proses secara handal mengeksekusi Auto-Release 48 jam dan Booking Acceptance Timeout 24 jam. |
| **SKPL-SKW-NF03** | **Usability & Ergonomy** | Antarmuka mobile dirancang responsif berbasis Material 3 (Flutter) dengan status visual penahanan escrow yang transparan dan alur pemesanan tuntas dalam maksimal 3 langkah interaksi. |
| **SKPL-SKW-NF04** | **Security & Data Integrity** | Seluruh mutasi token dompet wajib dibungkus dalam transaksi database ACID dengan mekanisme *pessimistic row-level locking* (`DB::transaction()` dan `lockForUpdate()`) guna menjamin pencegahan *race condition* atau duplikasi saldo (*double-spending*). |
| **SKPL-SKW-NF05** | **Performance & Response Time** | Waktu respon API verifikasi presensi kehadiran OTP maksimal 500 ms pada koneksi jaringan mobile kampus (4G/Wi-Fi). Kolom pencarian penting (`user_id`, `booking_code`, `status`, `scheduled_start`) wajib memiliki indeks basis data. |
| **SKPL-SKW-NF06** | **Offline & Network Resilience** | Aplikasi mobile mampu menampilkan QR Code dinamis dan kode OTP cadangan secara lokal di perangkat Learner sekalipun koneksi internet melambat, dengan verifikasi akhir dilakukan oleh perangkat Tutor ke server backend. |

---

## 7. Batasan Ruang Lingkup Solo Developer & Rencana Pengembangan Masa Depan (Deferred to Phase 2)

Untuk menjamin kelayakan implementasi, kualitas teknis, dan ketepatan waktu penyelesaian proyek Tugas Akhir oleh pengembang tunggal (*solo developer*), perancangan sistem SkillSwap menetapkan batasan arsitektur serta pemilahan fitur yang jelas antara **MVP Tahap 1 (Fokus Sidang & UTS)** dan **Rencana Pengembangan Lanjutan (Phase 2)**:

### 7.1 Batasan Arsitektur & Teknologi MVP (Tahap 1 - Core Happy Path)
1. **Platform Klien (Front-End):** Dibangun menggunakan framework Flutter untuk kompilasi langsung ke format instalasi Android (`.apk`). Tidak menargetkan platform iOS untuk menghindari biaya developer certificate berbayar.
2. **Platform Server (Back-End):** Menggunakan Laravel 11 REST API yang berkomunikasi via format pertukaran data JSON murni dengan arsitektur stateless (Laravel Sanctum token authentication).
3. **Database & Transaksi ACID:** MySQL dengan engine InnoDB, menerapkan isolation level strict dan pessimistic locking (`DB::transaction` & `lockForUpdate`) pada mutasi saldo token escrow.
4. **Penentuan Titik Temu Upfront:** Lokasi pertemuan ditentukan secara terstruktur melalui dropdown preset spot resmi kampus (Perpustakaan Lt. 2, Gedung H, Kantin Kampus) ditambah catatan meja spesifik di form booking. Navigasi arah menggunakan URL launcher eksternal ke Google Maps Web (`https://maps.google.com/?q=...`) tanpa memasang Google Maps Native SDK berbayar.
5. **Validasi Presensi Dua Arah & OTP 3 Menit:** Penggunaan Dynamic QR Code TOTP 60 detik dan kode cadangan 4-digit OTP CSPRNG 3 menit yang dievaluasi secara presisi oleh backend.

### 7.2 Fitur yang Dialihkan ke Pengembangan Masa Depan (Deferred to Phase 2 / Future Work)
Fitur-fitur sekunder berikut secara sengaja dialihkan ke Phase 2 guna menjaga kesederhanaan, keandalan, dan fokus penuh pada *Core Happy Path* barter keahlian:

| No | Fitur / Komponen | Batasan Tahap 1 (Fokus Sidang & UTS) | Rencana Pengembangan Tahap 2 (Next Work) | Alasan Penundaan & Mitigasi Dosen |
|---|---|---|---|---|
| 1 | **Validasi Transkrip & KHS Tutor** | Tutor mengunggah tautan portofolio (GitHub/Drive) atau bukti nilai; verifikasi disetujui secara administratif via endpoint Admin. | Integrasi AI/OCR (Optical Character Recognition) untuk mengekstrak dan memvalidasi nilai matkul min. B dan IPK ≥ 3.00 secara otomatis dari berkas PDF. | Mencegah ketergantungan API pihak ketiga berbayar dan error parsing format PDF transkrip yang beragam. |
| 2 | **Peta & Pelacakan Lokasi Titik Temu** | Dropdown titik temu resmi kampus aman (Perpustakaan Lt. 2, Gedung H, Kantin) + tombol tautan eksternal Google Maps web. | Denah interaktif kampus (*Indoor Campus Map*) dengan penanda posisi langsung (*live GPS geofencing* / BLE Beacon). | Mengeliminasi biaya API Google Maps SDK dan izin GPS perangkat yang rawan gagal koneksi di dalam ruangan kampus. |
| 3 | **Komunikasi Koordinasi Sesi** | Titik temu dan catatan meja telah disepakati pasti di form pemesanan sesi *upfront*. | Protokol komunikasi *full-duplex* WebSockets (Laravel Reverb / Pusher) dengan fitur *in-app chat*, *typing indicator*, dan pesan terkirim/dibaca instan. | Mengurangi beban pemeliharaan daemon server websocket di lingkungan pengujian lokal (*zero background process hang*). |
| 4 | **Papan Permintaan Belajar Terbuka (Request Board)** | Mahasiswa fokus menelusuri katalog keahlian terverifikasi yang ditawarkan oleh Tutor. | Fitur *Reverse Marketplace* (Learner mem-posting kebutuhan topik belajar dan menunggu tawaran Tutor masuk). | Mengurangi kompleksitas state management ganda (*two-sided marketplace*) pada tahap implementasi awal solo developer. |
| 5 | **Modul Arbitrase Sengketa Kompleks** | Sengketa dicegah secara preventif (guard durasi minimal 30 menit, SLA konfirmasi 24 jam, dan auto-release 48 jam). | Dashboard sengketa lengkap dengan fitur banding, upload berkas bukti foto/video, dan investigasi dosen penilai. | Menghemat waktu pengerjaan UI dashboard web admin yang tidak diuji langsung saat demonstrasi interaksi mahasiswa. |

---

## 8. Matriks Kerunutan (Traceability Matrix: Kebutuhan Fungsional vs DFD Level 1)

Matriks kerunutan memastikan seluruh 11 kebutuhan fungsional inti terpetakan secara utuh ke dalam 4 proses DFD Level 1:

| ID Kebutuhan | Nama Kebutuhan Fungsional | Pemetaan Proses DFD Level 1 | Data Store Terkait |
|---|---|---|---|
| **SKPL-SKW-F01** | Registrasi Akun Mahasiswa & Starter 3 Token | Proses 1.0 (Sub-proses 1.1) | D1 (`users`) |
| **SKPL-SKW-F02** | Manajemen Profil & Portofolio Keahlian Barter | Proses 1.0 (Sub-proses 1.2) | D2 (`skills`) |
| **SKPL-SKW-F03** | Verifikasi Kualifikasi Calon Tutor oleh Admin | Proses 1.0 (Sub-proses 1.3) | D2 (`skills`) |
| **SKPL-SKW-F04** | Pencarian Katalog & Pemesanan Sesi (Booking) | Proses 2.0 (Sub-proses 2.1) | D2 (`skills`), D3 (`bookings`) |
| **SKPL-SKW-F05** | Penjaminan Saldo Escrow (Lock 1 Token per Jam) | Proses 2.0 (Sub-proses 2.2) | D1 (`users`), D3 (`bookings`) |
| **SKPL-SKW-F06** | Konfirmasi Tutor SLA 24 Jam & Multi-Session Tracking | Proses 2.0 (Sub-proses 2.3) | D3 (`bookings`) |
| **SKPL-SKW-F07** | Proteksi Durasi Sesi Minimal 30 Menit (Anti-Collusion) | Proses 3.0 (Sub-proses 3.1) | D3 (`bookings`) |
| **SKPL-SKW-F08** | Validasi Kehadiran Dua Arah (OTP 4-Digit & Dynamic QR) | Proses 3.0 (Sub-proses 3.2, 3.3) | D3 (`bookings`) |
| **SKPL-SKW-F09** | Checklist Bukti Capaian Belajar (*Proof of Learning*) | Proses 3.0 (Sub-proses 3.3) | D3 (`bookings`), D4 (`reviews`) |
| **SKPL-SKW-F10** | Penilaian (Review) & Rating Bintang 1–5 | Proses 4.0 (Sub-proses 4.1) | D4 (`reviews`) |
| **SKPL-SKW-F11** | Pencairan Token Escrow (+1 Token) & Pembaruan Trust Score | Proses 4.0 (Sub-proses 4.2, 4.3) | D1 (`users`), D3 (`bookings`) |

