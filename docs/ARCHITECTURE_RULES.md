# SkillSwap - Architectural Standards & Best Practices

Dokumen ini merupakan panduan arsitektur wajib (*Architecture Standards & Code Guidelines*) untuk pengembangan **SkillSwap**, baik pada sisi Client Mobile (**Flutter**) maupun Backend (**Laravel REST API**).

---

## 1. Arsitektur Mobile (Flutter) - Feature-First Clean Architecture

Struktur direktori Flutter menggunakan pendekatan **Feature-First + Clean Architecture** untuk memastikan *separation of concerns*, *testability*, dan *maintainability*.

### 1.1 Hierarki Direktori
```
lib/
├── app/                          # Inisialisasi aplikasi, routes, global providers
│   ├── app.dart
│   ├── routes.dart               # GoRouter configuration
│   └── observer.dart             # Bloc/Routing observer
├── core/                         # Shared utilities yang independen dari feature
│   ├── constants/                # ApiEndpoints, AppConstants, StorageKeys
│   ├── errors/                   # Failure, AppException, ErrorHandler
│   ├── network/                  # DioClient, AuthInterceptor, NetworkInfo
│   ├── theme/                    # AppColors, AppTypography, AppTheme
│   ├── utils/                    # QrHelper, OtpGenerator, DateFormatter, Validators
│   └── widgets/                  # Reusable UI Atoms (CustomButton, CustomTextField, StatusBadge)
└── features/                     # Fitur aplikasi (modular)
    ├── auth/
    ├── wallet/
    ├── booking/
    ├── attendance/
    ├── session/
    ├── review/
    └── dispute/
        ├── data/
        │   ├── datasources/      # RemoteDataSource (Dio) & LocalDataSource (SecureStorage)
        │   ├── models/           # DTOs (fromJson/toJson) yang meng-extend Domain Entity
        │   └── repositories/     # Implementasi konkret dari abstract repository
        ├── domain/
        │   ├── entities/         # Pure Dart business models (immutable)
        │   ├── repositories/     # Interface / Abstract class kontrak repository
        │   └── usecases/         # Single Responsibility Use Case class
        └── presentation/
            ├── bloc/             # State Management (BLoC / Cubit)
            ├── pages/            # Layar tampilan (Scaffold)
            └── widgets/          # Komponen UI spesifik fitur ini
```

### 1.2 Aturan Koding Flutter
1. **Aturan 3 Layer (Clean Architecture):**
   - **Domain:** Bebas dari dependensi Flutter SDK, Dio, atau package UI. Berisi Entity murni, Use Case, dan Interface Repository.
   - **Data:** Bertanggung jawab mengambil data mentah (JSON), mengonversi ke Model (DTO), menangani caching, dan mengembalikan `Either<Failure, Entity>`.
   - **Presentation:** UI Widgets dilarang keras memanggil Data Source atau API langsung. Semua aksi melewati BLoC/Cubit yang memanggil Use Case.
2. **State Management (BLoC):**
   - Setiap Event dan State harus turunan dari `Equatable` atau dianotasikan `@freezed` untuk mencegah re-render yang tidak perlu.
   - State wajib memiliki varian: `Initial`, `Loading`, `Success`, `Failure(message)`.
3. **Error Handling (Functional Error Handling):**
   - Gunakan `fpdart` atau `dartz` dengan return type `Either<Failure, T>`.
   - Hindari melempar `throw Exception` ke layar pengguna; tangkap di repository dan petakan ke objek `Failure` yang ramah pengguna.
4. **Offline & Camera Handling:**
   - Gunakan `mobile_scanner` dengan pengecekan permission kamera yang elegan (munculkan dialog penjelasan sebelum meminta izin kamera).

---

## 2. Arsitektur Backend (Laravel) - Action & Service Layer

Laravel tidak boleh menggunakan pendekatan *Fat Controller* atau *Fat Model*. Setiap logika bisnis, terutama mutasi saldo token dan verifikasi QR/OTP, diisolasi ke dalam **Action** atau **Domain Service**.

### 2.1 Hierarki Direktori
```
app/
├── Actions/                      # Single Responsibility Actions (misal: HoldEscrowAction)
├── Enums/                        # PHP 8.1 Enums (BookingStatus, EscrowStatus, TransactionType)
├── Events/                       # Domain Events (SessionCompleted, DisputeRaised)
├── Exceptions/                   # Custom Domain Exceptions (InsufficientTokenException)
├── Http/
│   ├── Controllers/Api/V1/       # Controller ramping (hanya validasi input & panggil Action)
│   ├── Middleware/               # CampusEmailVerified, RoleMiddleware
│   ├── Requests/                 # FormRequest untuk setiap mutasi data
│   └── Resources/V1/             # API Resources (JSON Transformation)
├── Models/                       # Eloquent Models (Relasi, Scope, Casts)
├── Repositories/                 # Abstract & Eloquent Repositories
└── Services/                     # Complex Services (TokenLedgerService, OtpValidationService)
```

### 2.2 Aturan Transaksi Dompet Token (CRITICAL ACID RULE)
Untuk mencegah *Race Condition* atau *Double-Spending* saat pengguna menekan tombol berkali-kali:
```php
// CONTOH WAJIB: app/Services/TokenLedgerService.php
namespace App\Services;

use App\Models\Wallet;
use App\Models\TokenTransaction;
use App\Enums\TransactionType;
use App\Exceptions\InsufficientTokenException;
use Illuminate\Support\Facades\DB;

class TokenLedgerService
{
    public function holdEscrow(int $userId, int $bookingId, int $amount = 1): void
    {
        DB::transaction(function () use ($userId, $bookingId, $amount) {
            // Lock baris wallet untuk mencegah race condition
            $wallet = Wallet::where('user_id', $userId)->lockForUpdate()->firstOrFail();

            if ($wallet->balance < $amount) {
                throw new InsufficientTokenException("Saldo token tidak mencukupi.");
            }

            // Kurangi balance, tambah locked_balance
            $wallet->balance -= $amount;
            $wallet->locked_balance += $amount;
            $wallet->save();

            // Catat mutasi ke tabel immutable ledger
            TokenTransaction::create([
                'wallet_id' => $wallet->id,
                'booking_id' => $bookingId,
                'type' => TransactionType::ESCROW_HOLD,
                'amount' => -$amount,
                'balance_after' => $wallet->balance,
                'description' => "Penahanan token escrow untuk pemesanan #{$bookingId}",
            ]);
        });
    }
}
```

### 2.3 Aturan OTP & QR Code
1. OTP dibuat dengan fungsi acak aman (`random_int(1000, 9999)`).
2. Simpan hash atau token OTP di database atau Redis dengan masa kedaluwarsa 10 menit.
3. Batasi percobaan verifikasi OTP maksimal 3 kali untuk mencegah serangan *brute force*. Jika gagal 3x berturut-turut, OTP dibatalkan dan Learner harus me-refresh QR code baru.

---

## 3. Standar Kontrak API (API Contract Guidelines)

### 3.1 Format Respons Standar
Semua endpoint REST API harus mengembalikan format JSON konsisten:

#### Respons Sukses (200 / 201)
```json
{
  "success": true,
  "message": "Validasi kehadiran berhasil.",
  "data": {
    "booking_id": 142,
    "status": "AWAITING_REVIEW",
    "verified_at": "2026-10-27T10:15:00Z"
  },
  "errors": null,
  "meta": {
    "timestamp": "2026-10-27T10:15:01Z",
    "version": "v1"
  }
}
```

#### Respons Gagal / Validasi (422 Unprocessable Content)
```json
{
  "success": false,
  "message": "Data yang dikirim tidak valid.",
  "data": null,
  "errors": {
    "otp_code": [
      "Kode OTP salah atau telah kadaluarsa."
    ]
  },
  "meta": {
    "timestamp": "2026-10-27T10:15:01Z",
    "version": "v1"
  }
}
```

### 3.2 HTTP Status Codes yang Digunakan
- `200 OK`: Permintaan GET/PUT/PATCH berhasil.
- `201 Created`: Pembuatan resource baru (Booking, User, Dispute) berhasil.
- `400 Bad Request`: Logika bisnis tidak valid (misal: scan QR sebelum sesi dimulai).
- `401 Unauthorized`: Token JWT/Sanctum tidak valid atau kadaluarsa.
- `403 Forbidden`: Mahasiswa mencoba memvalidasi sesi milik orang lain.
- `422 Unprocessable Content`: Validasi FormRequest gagal.
- `500 Internal Server Error`: Kesalahan server internal (log ke Sentry/Laravel log).

---

## 4. Keamanan & Verifikasi Kampus (Campus Security Rules)

1. **Email Domain Regex:**
   Sistem hanya menerima pendaftaran dengan pola domain kampus yang telah disetujui (contoh: `/^[a-zA-Z0-9._%+-]+@mhs\.dinus\.ac\.id$/` atau `/^[a-zA-Z0-9._%+-]+@.*\.ac\.id$/`).
2. **Rate Limiting:**
   - Auth endpoints (Login, Request OTP): 5 requests / menit.
   - Attendance validation: 10 requests / menit.
3. **Audit Log:**
   Setiap tindakan admin (menyelesaikan sengketa, refund token) harus dicatat pada tabel `admin_audit_logs`.
