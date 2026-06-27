# Bird Farm MIS - Mobile Application

Aplikasi Flutter untuk sistem manajemen peternakan burung (Bird Farm Management Information System).

## Struktur Project

```
lib/
├── core/
│   ├── constants/
│   │   ├── api_endpoints.dart    # Endpoint API
│   │   ├── app_colors.dart       # Warna tema aplikasi
│   │   └── app_theme.dart        # Konfigurasi tema Material 3
│   ├── network/
│   │   └── api_service.dart      # Dio HTTP client dengan interceptors
│   ├── services/
│   │   └── notification_service.dart  # Placeholder Firebase FCM
│   ├── utils/
│   │   └── date_formatter.dart   # Helper format tanggal
│   └── widgets/
│       ├── custom_button.dart     # Tombol reusable
│       ├── custom_text_field.dart # TextField reusable
│       ├── loading_overlay.dart   # Loading indicator overlay
│       └── stat_card.dart         # Card statistik dashboard
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   └── user_model.dart    # Model User
│   │   ├── presentation/
│   │   │   └── login_page.dart    # Halaman Login
│   │   └── providers/
│   │       └── auth_provider.dart # State management auth
│   ├── dashboard/
│   │   ├── presentation/
│   │   │   └── main_navigation.dart  # Navigation utama (role-based)
│   │   └── widgets/
│   │       ├── admin_dashboard_content.dart
│   │       └── karyawan_dashboard_content.dart
│   ├── tasks/
│   │   ├── data/
│   │   │   └── task_model.dart    # Model Task & Cage
│   │   ├── presentation/
│   │   │   ├── task_list_page.dart   # Daftar tugas
│   │   │   └── add_task_page.dart   # Form tambah/edit tugas
│   │   └── providers/
│   │       └── task_provider.dart
│   ├── production/
│   │   ├── data/
│   │   │   └── production_record_model.dart
│   │   ├── presentation/
│   │   │   ├── add_production_page.dart      # Input produksi telur
│   │   │   └── production_history_page.dart  # Riwayat produksi
│   │   └── providers/
│   │       └── production_provider.dart
│   └── notifications/
│       ├── data/
│       │   └── notification_model.dart
│       ├── presentation/
│       │   └── notification_page.dart  # Halaman notifikasi
│       └── providers/
│           └── notification_provider.dart
└── main.dart                   # Entry point aplikasi
```

## Instalasi & Setup

### 1. Install Dependencies

```bash
cd bird_farm_mobile
flutter pub get
```

### 2. Konfigurasi Backend URL

Edit file `lib/core/constants/api_endpoints.dart`:

```dart
class ApiEndpoints {
  ApiEndpoints._();

  // Untuk emulator Android, gunakan 10.0.2.2
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Untuk device fisik, gunakan IP komputer server Laravel
  // static const String baseUrl = 'http://192.168.1.10:8000/api';
}
```

### 3. (Opsional) Setup Firebase untuk Push Notification

Ikuti langkah-langkah di `flutter_guide_and_api.md` untuk setup Firebase, atau:

1. Buat project di [Firebase Console](https://console.firebase.google.com)
2. Jalankan `flutterfire configure`
3. Aktifkan kode placeholder di `lib/core/services/notification_service.dart`

## Menjalankan Aplikasi

### Development
```bash
flutter run
```

### Release Build
```bash
flutter build apk --release
```

## Fitur

### Untuk Admin
- Dashboard dengan statistik harian
- CRUD Tugas (Create, Read, Update, Delete)
- Lihat notifikasi

### Untuk Karyawan
- Dashboard personal
- Daftar tugas harian
- Input produksi telur
- Riwayat produksi telur
- Notifikasi jadwal kerja

## Konfigurasi Tema

Warna tema utama bisa diubah di `lib/core/constants/app_colors.dart`:

```dart
static const Color primary = Color(0xFFFF8F00);  // Amber 800
static const Color secondary = Color(0xFF4CAF50); // Green 500
```

## Catatan Penting

1. **Token Auth**: Token disimpan di SharedPreferences dan otomatis di-attach di setiap request via Dio interceptor
2. **Dummy Data**: Beberapa dropdown (misal: daftar kandang) menggunakan data dummy. Load dari API sesuai kebutuhan
3. **Firebase**: Notification service masih placeholder. Implementasi Firebase FCM tinggal diikuti panduannya

## Troubleshooting

### Error: Unable to connect to server
- Pastikan backend Laravel sudah running
- Cek URL baseUrl di `api_endpoints.dart`
- Untuk emulator, gunakan `10.0.2.2` bukan `localhost`

### Error: Token expired
- Logout dan login ulang
- Cek endpoint `/api/auth/profile` di backend

### Error: Widget not found
- Jalankan `flutter pub get`
- Jika masih error, jalankan `flutter clean` lalu `flutter pub get` lagi
