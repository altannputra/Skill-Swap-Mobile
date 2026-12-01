# GEMINI.md - SkillSwap Permanent Engineering & Design Directives

Dokumen ini adalah aturan permanen (*Always-On Project Rules*) untuk agen AI (Antigravity) dalam mengembangkan proyek **SkillSwap**. Wajib ditaati pada setiap pembuatan, modifikasi, dan refaktorisasi kode.

---

## 1. Konteks Bisnis & Invarian Inti (NEVER VIOLATE)

1. **Closed Token Economy (Zero Fiat):**
   - Tidak ada uang tunai, rupiah, payment gateway, top-up, atau cash-out.
   - Nilai barter: **1 Token = 1 Jam Sesi Belajar**.
   - Modal awal: Tepat **3 Starter Token** saat registrasi akun mahasiswa baru.
   - Trust score: Dimulai dari 100 poin.

2. **Smart Escrow Guarantee:**
   - Pemesanan sesi (*Booking*) menahan 1 token milik Learner ke status penjaminan (`ESCROW_HOLD`).
   - Token dicairkan ke Tutor (`ESCROW_RELEASE`) HANYA setelah validasi kehadiran (QR TOTP 60s / OTP 4-digit 180s) DAN ulasan diserahkan (atau SLA 48 jam auto-release).
   - Jika ditolak / timeout 24 jam / dibatalkan sesuai kebijakan: Token 100% dikembalikan ke Learner (`ESCROW_REFUND`).

3. **Konteks Sivitas Akademika UDINUS:**
   - Kampus: **Universitas Dian Nuswantoro (UDINUS)**.
   - Format Email Resmi: `[NIM]@mhs.dinus.ac.id` (contoh: `111202516177@mhs.dinus.ac.id`).
   - Jika user hanya mengetik NIM (contoh: `111202516177`), sistem otomatis menambahkan akhiran `@mhs.dinus.ac.id`.
   - Titik temu resmi kampus:
     - *Perpustakaan Gedung H Lantai 2 (Area Diskusi)*
     - *Gedung H Lantai 1 (Co-Working Space)*
     - *Kantin Gedung D (Area Gazebo)*
     - *Lab Komputer Gedung D Lantai 2*

4. **Proof of Learning (SKPL-SKW-F09):**
   - Setiap pemesanan sesi mencantumkan 1–3 target capaian belajar terukur yang wajib disepakati dan diceklis bersama saat sesi berlangsung.
   - Pada mode sesi, Tutor bertindak sebagai penilai kompetensi (evaluator) yang berhak mencentang target, sedangkan Learner memvalidasi ketercapaian secara transparan.

5. **Dua Format Sesi & Milestone-Based Escrow (SKPL-SKW-F04 & F05):**
   - **Invarian Nilai:** Tetap berlaku mutlak **1 Token = 1 Jam Sesi Belajar (60 Menit) = 1 Pertemuan**.
   - **Format 1 - Quick Clinic (1 Sesi = 1 Token):** Pemecahan masalah spesifik (*targeted problem solving*), konsultasi asistensi tugas, debugging kode, atau review portofolio desain.
   - **Format 2 - Mastery Curriculum Series (2 s.d. 3 Sesi = 1 Token/Sesi):** Kurikulum materi berjenjang dari fondasi hingga praktik mandiri. Batas wajar maksimal 3 pertemuan agar tidak membebani komitmen akademik mahasiswa.
   - **Milestone-Based Escrow Hold (Anti-Sandera):** Sistem **DILARANG KERAS** memotong atau menahan token borongan di awal untuk kelas multi-sesi. Token ditahan strictly **1 token per pertemuan** saat sesi tersebut dijadwalkan.
   - **Opt-Out Policy:** Setelah pertemuan ke-n selesai dan token dicairkan, Learner berhak penuh untuk tidak melanjutkan ke pertemuan berikutnya tanpa denda/penalti, dan saldo token sesi selanjutnya tetap utuh di dompet Learner.
   - **Proof of Learning Terfokus:** Checklist capaian belajar pada kartu sesi HANYA menampilkan target materi milik pertemuan yang sedang aktif, menjamin evaluasi berjalan realistis dalam 60 menit.

6. **Autentikasi Mahasiswa & Verifikasi OTP 1 Kali (SKPL-SKW-F01):**
   - **Field Formulir Registrasi:**
     - Nama Lengkap (`name` - sesuai identitas KTM).
     - NIM (`nim` - format baku UDINUS, contoh: `111202516177`).
     - Email Kampus (`email` - domain wajib `@mhs.dinus.ac.id`, sistem otomatis meng-autofill akhiran domain saat mahasiswa mengetik NIM).
     - Fakultas & Program Studi (`faculty` & `major` - dropdown terstandar UDINUS).
     - Password & Konfirmasi Password (`password` - minimal 8 karakter).
   - **Alur OTP 1 Kali (Aktivasi Akun Registrasi Baru):**
     - Sistem mengirimkan kode 6-digit OTP aktivasi ke email kampus mahasiswa saat form registrasi disubmit.
     - Kode OTP ini **HANYA DIGUNAKAN 1 KALI** di awal untuk memverifikasi validitas kepemilikan email kampus (`email_verified_at`).
     - Begitu OTP berhasil diverifikasi: akun berstatus aktif, modal awal **3 Starter Token** (`INITIAL_GRANT`) otomatis dikreditkan ke dompet, dan **Trust Score 100 poin** diinisialisasi.
   - **Alur Login Rutin (Email + Password, Tanpa OTP):**
     - Untuk sesi login harian/rutin, mahasiswa **HANYA memasukkan Email Kampus (atau NIM) dan Password**.
     - **DILARANG** mewajibkan OTP pada login harian agar UX login mahasiswa cepat, praktis, dan tidak merepotkan sivitas akademika saat berada di kampus. OTP di sesi belajar hanya berlaku pada validasi presensi tatap muka (4-digit OTP / TOTP QR).

---

## 2. Aturan Desain Visual & UI/UX (STRICT RULES)

1. **ZERO EMOJIS / EMOTES RULE:**
   - **DILARANG KERAS** menggunakan emoji Unicode (seperti 👋, 🎁, 💡, 🎉, ✅, ❌, 🛡️, 🚀, dll.) di seluruh kode Dart, komponen UI, text string, dialog, maupun notifikasi SnackBar/Toast.
   - **WAJIB** menggunakan ikon Material Design asli (`Icons.xxx`).

2. **Design Language: Claymorphism-lite × Dinus Navy:**
   - **Header:** Full-width deep Dinus Navy gradient (`#0D1B4B` ke `#1A3270`) dengan sudut bawah membulat (28–32dp) dan soft shadow.
   - **Surface & Cards:** Pure white (`#FFFFFF`) dengan border radius 20–22dp, border periwinkle halus (`#DDE3F4`), dan *2-layer soft clay shadow* (`Color(0x14000000)` blur 16-18dp + `Color(0x06000000)` blur 4dp).
   - **Background:** Warm off-white dengan sentuhan learning blue `#F0F4FF`.
   - **Warna Aksen:**
     - Learning Blue (`#2563EB`) — Aksen primer.
     - Dinus Green (`#16A34A`) — Presensi / sukses.
     - Token Gold / Amber (`#F59E0B`) — Saldo token.
     - Escrow Purple (`#7C3AED`) — Penahanan escrow.
     - Dinus Coral (`#F43F5E`) — Notifikasi / error.

3. **Style: Minimalis, Fun & Tactile:**
   - Layout bersih dengan spasi lega (*whitespace*), tanpa elemen visual yang menumpuk.
   - Bentuk squircle (14–16dp) untuk ikon fitur, chip status, dan tombol aksi.
   - Sentuhan menyenangkan: DiceBear avatar, segmented pill control, dan autofill demo instan untuk kemudahan sidang pengujian.

---

## 3. Aturan Arsitektur Mobile (Flutter - Feature-First Clean Architecture)

1. **Struktur Direktori Fitur (`lib/features/[feature_name]/`):**
   - `domain/`: Entities (immutable, Equatable), Repositories (abstract contracts), UseCases (single responsibility). Bebas dependensi Flutter UI/Dio.
   - `data/`: Models (DTOs), DataSources (Remote/Local/Mock), Repositories (konkret).
   - `presentation/`: BLoC/Cubit, Pages (Scaffold), Widgets (scoped subcomponents).
2. **Aturan Presentasi:**
   - Widget UI dilarang memanggil Data Source atau API secara langsung.
   - Semua aksi dan mutasi data harus melalui State Management (BLoC/Cubit) yang memanggil UseCase.
3. **Penyelarasan Navigasi Shell:**
   - 5 Tab navigasi utama pada `MainNavigationShell`:
     1. Beranda (`HomePage`)
     2. Presensi (`SessionAttendancePage`)
     3. Eksplor (`ExplorePage`)
     4. Dompet (`WalletLedgerPage`)
     5. Profil (`ProfilePage`)
