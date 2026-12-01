# SkillSwap (Peer-to-Peer Mobile Skill Sharing)

Aplikasi mobile peer-to-peer pertukaran keahlian mahasiswa berbasis **Ekonomi Token Tertutup (Zero Cash)** dan **Validasi Kehadiran Dua Arah (QR Code & OTP Fallback)**.

---

## 📚 Dokumentasi Proyek

- [CLAUDE.md](CLAUDE.md) — Panduan utama untuk AI Agents dan Developer (Invariants, Lifecycle State Machines, Coding Rules).
- [Enhanced PRD](docs/PRD_ENHANCED.md) — Product Requirements Document lengkap dengan analisis fitur dan skema database relasional.
- [Architecture & Standards](docs/ARCHITECTURE_RULES.md) — Arsitektur Feature-First Clean Architecture (Flutter) & Action-Service Layer (Laravel).

---

## 🚀 Fitur Utama

1. **Closed Token Economy:** 3 Starter Token saat registrasi, 1 Token = 1 Jam Belajar, tanpa uang tunai.
2. **Escrow Guarantee:** Penahanan 1 token saat booking, dicairkan setelah validasi kehadiran + review.
3. **Attendance Validation:** Dynamic QR Code di layar Learner di-scan oleh Tutor (dengan 4-digit OTP fallback).
4. **Auto-Release SLA (48 Jam):** Mencegah deadlock pencairan token jika Learner tidak mengisi review.
5. **Skill Request Board:** Reverse marketplace bagi mahasiswa yang ingin mem-posting kebutuhan belajar spesifik.
6. **Dispute Resolution:** Pelaporan masalah dengan lampiran bukti dan mediasi admin.

---

## 🛠️ Tech Stack

- **Mobile:** Flutter 3.x (Dart) dengan Feature-First Clean Architecture & BLoC state management.
- **Backend:** Laravel 11.x (REST API, Sanctum, FormRequests, Actions).
- **Database:** MySQL 8.0 (ACID transactions dengan `lockForUpdate()`).

