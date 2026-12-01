# CLAUDE.md - SkillSwap Engineering & Agent Directives

> **SkillSwap** is a peer-to-peer mobile skill exchange platform for university students powered by a closed token economy (zero fiat) and verifiable attendance (QR Code & OTP fallback).

---

## 1. Project Invariants (NEVER VIOLATE)

1. **Closed Token Economy:**
   - There is NO fiat money, payment gateway, top-up, or cash-out.
   - Initial grant: exactly **3 Starter Tokens** per verified student account.
   - Exchange rate: **1 Token = 1 Completed Learning Session**.
   - Balance changes MUST be recorded in a double-entry style `token_transactions` ledger inside a database transaction with pessimistic locking (`lockForUpdate()`).

2. **Escrow Guarantee:**
   - Booking a session holds 1 Token from Learner in `escrow`.
   - Token is released to Tutor ONLY after valid attendance validation AND review submission (or 48-hour review auto-release SLA).
   - If booking is declined, cancelled within policy, or expired, Token is 100% refunded to Learner.

3. **Attendance Verification Integrity:**
   - Attendance is proven via dynamic QR Code generated on Learner's device and scanned by Tutor's device (with 4-digit numeric OTP fallback for remote/online sessions).
   - Dynamic QR refreshes every 60 seconds (TOTP). The 4-digit numeric OTP fallback expires within 3 minutes (180 seconds) with a 3-attempt brute-force lock. Codes can only be verified once.
   - Session cannot be verified before the scheduled session start window (anti-collusion safeguard: min. 30 minutes after session start).

4. **Academic Safety & Trust:**
   - Registration strictly requires institution email validation (e.g. `@mhs.dinus.ac.id` or university domain regex).
   - Trust score decreases upon confirmed dispute or repeated ghosting/no-show.

---

## 2. Tech Stack & Versioning

- **Mobile App:** Flutter 3.x / Dart 3.x
  - State Management: `flutter_bloc` (preferred) or `riverpod`
  - Navigation: `go_router`
  - Networking: `dio` with interceptors (JWT auth + refresh token)
  - QR Code: `mobile_scanner` (camera scanner) & `qr_flutter` (generator)
  - Local Storage: `flutter_secure_storage` (auth tokens) + `shared_preferences`
- **Backend API:** Laravel 11.x (PHP 8.2+)
  - Authentication: Laravel Sanctum (Bearer Token)
  - Database: MySQL 8.0 (InnoDB for ACID transactions)
  - Real-time/Events: Laravel Pusher / WebSockets (for booking & OTP updates)
  - Cache/Queue: Redis (OTP TTL & Escrow auto-release scheduler)
- **Methodology:** Iterative Waterfall / V-Model with strict interface contracts.

---

## 3. Architecture Blueprint

### 3.1 Mobile (Flutter) - Feature-First Clean Architecture

```
lib/
├── app/                  # App initialization, routes (go_router), global themes
├── core/                 # Shared across all features
│   ├── constants/        # API endpoints, asset paths, UI constants
│   ├── errors/           # Failure, Exception, ErrorHandler
│   ├── network/          # Dio client, interceptors, network info
│   ├── theme/            # AppTheme, Colors, Typography
│   ├── utils/            # Formatters, validators (campus email), helpers
│   └── widgets/          # Atomic reusable UI components (Buttons, Inputs, Dialogs)
└── features/             # Business modules (feature-first)
    ├── auth/             # Login, SSO, campus email OTP verification
    ├── profile/          # User bio, skills offered/wanted, trust score
    ├── wallet/           # Token balance, transaction history ledger
    ├── explore/          # Tutor directory, search, category filters
    ├── skill_request/    # Reverse marketplace (Learner request board)
    ├── booking/          # Booking calendar, session requests, acceptance
    ├── session/          # Active session, timer, attendance QR & OTP
    ├── review/           # Mutual review & rating submission
    └── dispute/          # Report issue, submit evidence, dispute status
```

**Inside each feature folder:**
```
features/[feature_name]/
├── data/
│   ├── datasources/      # Remote API calls (Dio) & Local cache
│   ├── models/           # DTOs (fromJson/toJson) extending domain entities
│   └── repositories/     # Concrete implementation of domain repositories
├── domain/
│   ├── entities/         # Pure Dart business objects (immutable)
│   ├── repositories/     # Abstract repository contracts
│   └── usecases/         # Single-responsibility business actions
└── presentation/
    ├── bloc/             # Events, States, BLoC/Cubit logic
    ├── pages/            # Scaffold screens
    └── widgets/          # Feature-scoped UI subcomponents
```

### 3.2 Backend (Laravel) - Action & Service Layer

```
app/
├── Http/
│   ├── Controllers/Api/  # Thin controllers (orchestrator only)
│   ├── Requests/         # FormRequest validation for every input
│   └── Resources/        # API Resources (JSON transformers)
├── Actions/              # Single-purpose operations (e.g. EscrowHoldAction)
├── Services/             # Complex domain services (TokenLedgerService, OtpService)
├── Repositories/         # Eloquent query abstractions
├── Models/               # Eloquent Models with strict casts & relationships
└── Events/ & Listeners/  # Async side effects (Notifications, Audit logs)
```

---

## 4. State Machines & Business Lifecycles

### 4.1 Booking Status Lifecycle
```
[Requested] ──(Tutor Declines / Timeout 24h)──> [Cancelled] (Escrow Refunded 100%)
     │
     └──(Tutor Accepts)──> [Confirmed]
                              │
     ┌────────────────────────┴────────────────────────┐
     │                                                 │
(Learner cancels >24h)                       (Scheduled Time Reached)
     │                                                 │
     ▼                                                 ▼
[Cancelled] (Refunded)                           [In Progress]
                                                       │
                                   ┌───────────────────┴───────────────────┐
                                   ▼                                       ▼
                       (QR/OTP Attendance Valid)               (Problem Reported)
                                   │                                       │
                                   ▼                                       ▼
                           [Validating / Review]                       [Disputed]
                                   │                                       │
                         (Mutual Reviews Done)                 (Admin Mediation)
                                   │                                 ┌─────┴─────┐
                                   ▼                                 ▼           ▼
                              [Completed]                        [Refunded]  [Pushed]
```

### 4.2 Escrow & Token Transaction Types
- `INITIAL_GRANT`: System gives +3 tokens on verified registration.
- `EMERGENCY_FAUCET`: One-time +1 recovery token when balance == 0 & >= 1 skill offered.
- `ESCROW_HOLD`: -1 token debited from Learner wallet, transferred to escrow state.
- `ESCROW_RELEASE`: +1 token credited to Tutor wallet after validation + review.
- `ESCROW_REFUND`: +1 token returned to Learner wallet upon cancellation or dispute resolution.
- `ADMIN_ADJUSTMENT`: Manual balance correction with mandatory audit reason.

---

## 5. Standard API Response Envelope

All API responses must strictly conform to this format:

```json
{
  "success": true,
  "message": "Human-readable message",
  "data": { ... } | [ ... ] | null,
  "errors": null | { "field_name": ["Validation error message"] },
  "meta": {
    "timestamp": "2026-10-27T10:00:00Z",
    "version": "v1",
    "pagination": {
      "current_page": 1,
      "per_page": 15,
      "total": 45,
      "last_page": 3
    }
  }
}
```

---

## 6. Coding Standards & Agent Rules

### 6.1 Flutter / Dart Rules
1. **No Business Logic in Widgets:** Widgets only dispatch events/methods to BLoC/Cubit and render states.
2. **Immutability:** Use `Equatable` or `@freezed` for all States, Events, and Domain Entities.
3. **No Direct Model Exposure:** Never pass raw JSON or DTOs directly to the UI; always map to Domain Entities in the repository layer.
4. **Clean Error Handling:** Repositories must catch exceptions and return `Either<Failure, T>` (from `fpdart` or `dartz`). Never throw unhandled exceptions to presentation.
5. **Asset & Icon Safety:** No hardcoded strings for routes or endpoints. Use typed route definitions (`AppRoutes`) and endpoint constants (`ApiEndpoints`).

### 6.2 Laravel / Backend Rules
1. **Never Skip FormRequest:** Every incoming request payload must be validated via a dedicated `FormRequest` class.
2. **Pessimistic Locking on Wallets:**
   ```php
   DB::transaction(function () use ($learnerId, $tutorId, $sessionId) {
       $wallet = Wallet::where('user_id', $learnerId)->lockForUpdate()->firstOrFail();
       if ($wallet->balance < 1) {
           throw new InsufficientTokenException();
       }
       // deduct and record ledger
   });
   ```
3. **Audit Trail Guarantee:** Every token movement must write an immutable row into `token_transactions`. Balance must always match `SUM(credits) - SUM(debits)`.
4. **Thin Controllers:** Controllers must not contain business logic. Delegate to `Action` or `Service` classes.
5. **Security:** Sanitize all dispute text, enforce rate limits on OTP generation (3 attempts/10 minutes), and salt dynamic QR tokens.

---

## 7. Current Project Progress (Update Per Milestone)

> **Last updated:** 2026-11-18

### ✅ Completed
- **M0 — Flutter Home Shell (Mock UI)**
  - Design system: `AppColors` (Claymorphism-lite, Dinus Navy + Learning Blue `#2563EB`, NO purple primary), `AppTheme` (20dp card radius)
  - `HomeHeader`: Full-width Navy gradient, DiceBear Thumbs SVG avatar (NIM seed), white student ID card, animated Role Switcher pill (Learner ↔ Tutor)
  - `WalletHeroCard`: Token balance display, escrow indicator, clay shadows
  - `QuickActionsGrid`: DINUSVERSE-style 2×2 squircle icon grid (Green/Blue/Amber/Purple)
  - `AttendanceHeroCard`: Active session card with Proof of Learning checklist + OTP dialog (solo-demo ready)
  - `EmergencyFaucetBanner`: Shown when balance == 0, claims +1 token
  - `MainNavigationShell`: 5-tab bottom nav (Beranda, Presensi, Eksplor, Dompet, Profil)
  - `HomeController` + `MockHomeRepositoryImpl`: Full mock data layer, role switching, faucet, OTP validation
  - All widget tests passing (`flutter test`: 2/2), `flutter analyze`: No issues

### 🔄 In Progress
- Nothing currently in progress

### ⏭️ Next: M1 — Auth Feature (Flutter, mock only)
- Login page dengan validasi email `@mhs.dinus.ac.id`
- OTP email verification page (6-digit, 60s timer, resend)
- MockAuthRepository: simulasi login → initial grant 3 token
- Domain: `AuthEntity`, `LoginUseCase`, `VerifyOtpUseCase`
- Presentation: `LoginPage`, `OtpVerificationPage`, `AuthCubit`

### 📋 Remaining Milestones (ROADMAP.md priority order)
| # | Milestone | Status |
|---|---|---|
| M1 | Auth & Registrasi (Flutter mock) | ⏳ Next |
| M2 | Explore Katalog & Booking (Flutter mock) | ⏳ Pending |
| M3 | Session & Attendance QR/OTP (Flutter mock) | ⏳ Pending |
| M4 | Review & Escrow Release (Flutter mock) | ⏳ Pending |
| M5 | Laravel Backend (semua endpoint + DB migrations) | ⏳ Pending |

### 🗂️ Key Files
- `lib/features/home/` — semua kode M0 ada di sini
- `lib/core/theme/app_colors.dart` — design tokens
- `lib/core/theme/app_theme.dart` — MaterialApp theme
- `lib/core/widgets/gradient_card.dart` — reusable card base
- `docs/PRD_ENHANCED.md` — 11 Kebutuhan Fungsional (F01–F11)
- `docs/ARCHITECTURE_RULES.md` — coding standards Flutter & Laravel
- `ROADMAP.md` — milestone checklist lengkap

---

## 8. Common Development Commands

### Flutter
- Run tests: `flutter test`
- Build runner: `dart run build_runner build --delete-conflicting-outputs`
- Check lints: `flutter analyze`
- Format code: `dart format lib test`

### Laravel
- Migrate database: `php artisan migrate`
- Run tests: `php artisan test`
- Queue worker: `php artisan queue:work`
