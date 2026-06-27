# Panduan Pengembangan Flutter & Dokumentasi API: Bird Farm MIS (Edisi Mobile Karyawan & Admin Dashboard)

Dokumen ini dirancang sebagai panduan lengkap bagi developer untuk membangun dan merevisi aplikasi mobile pendamping sistem **Bird Farm MIS** menggunakan **Flutter** dan **VS Code** menggunakan asisten AI seperti **Claude Code**. 

Dokumen ini mencakup panduan setup environment, arsitektur aplikasi berbasis iOS (Cupertino Style), serta spesifikasi lengkap REST API terbaru yang memprioritaskan fitur operasional **Karyawan** dan pemantauan **Admin**.

---

## DAFTAR ISI
1. [Panduan Setup Flutter di VS Code](#1-panduan-setup-flutter-di-vs-code)
2. [Arsitektur & Struktur Folder Proyek (iOS/Cupertino Style)](#2-arsitektur--struktur-folder-proyek-ioscupertino-style)
3. [Dokumentasi REST API Lengkap](#3-dokumentasi-rest-api-lengkap)
   - [A. Standardisasi Response JSON](#a-standardisasi-response-json)
   - [B. API Autentikasi (Global)](#b-api-autentikasi-global)
   - [C. API Role Admin (Hanya Dashboard Pemantauan)](#c-api-role-admin-hanya-dashboard-pemantauan)
   - [D. API Role Karyawan (Fitur Utama Operasional)](#d-api-role-karyawan-fitur-utama-operasional)
4. [Contoh Kode Implementasi Dart (Cupertino Style)](#4-contoh-kode-implementasi-dart-cupertino-style)
   - [A. ApiService (Dio Client & Interceptor)](#a-apiservice-dio-client--interceptor)
   - [B. AuthProvider (State Management)](#b-authprovider-state-management)
   - [C. Cupertino Main Navigation (Bottom Tab Bar)](#c-cupertino-main-navigation-bottom-tab-bar)
5. [Prompt Emas untuk Claude Code (Revisi UI & Integrasi)](#5-prompt-emas-untuk-claude-code-revisi-ui--integrasi)

---

## 1. PANDUAN SETUP FLUTTER DI VS CODE

Untuk memulai pembuatan atau pembaruan aplikasi Flutter dengan Visual Studio Code (VS Code), ikuti langkah-langkah sistematis berikut:

### Langkah 1: Instalasi SDK & Dependency
1. **Download Flutter SDK**: Unduh Flutter SDK terbaru dari [situs resmi Flutter](https://docs.flutter.dev/get-started/install/windows).
2. **Ekstrak SDK**: Ekstrak file zip ke direktori khusus (misalnya: `C:\src\flutter`). *Jangan mengekstrak di dalam direktori Program Files yang membutuhkan hak akses administrator.*
3. **Konfigurasi Environment Path**:
   - Cari "Edit the system environment variables" di pencarian Windows.
   - Klik **Environment Variables**.
   - Pada panel *User variables*, cari `Path`, edit, dan klik **New**.
   - Masukkan path direktori bin Flutter (contoh: `C:\src\flutter\bin`).
4. **Instalasi Java & Android Studio**:
   - Instal Android Studio untuk mendapatkan **Android SDK**, **Platform-Tools**, dan **Build-Tools**.
   - Buka Android Studio, masuk ke *SDK Manager* -> *SDK Tools* -> centang **Android SDK Command-line Tools (latest)** dan klik Apply/Install.
5. **Verifikasi Instalasi**: Buka terminal/cmd dan jalankan perintah:
   ```bash
   flutter doctor
   ```
   Pastikan Android toolchain, VS Code, dan device target sudah berstatus centang hijau (`[✓]`). Jika ada lisensi Android yang belum disetujui, jalankan `flutter doctor --android-licenses` dan ketik `y` untuk semua persetujuan.

### Langkah 2: Setup VS Code
1. Buka VS Code.
2. Masuk ke menu **Extensions** (`Ctrl + Shift + X`).
3. Cari dan instal ekstensi berikut:
   - **Flutter** (oleh Dart Code) - *Menginstal otomatis ekstensi Dart.*
   - **Awesome Flutter Snippets** (opsional, mempermudah pembuatan widget).
   - **Error Lens** (opsional, mempermudah pelacakan error sintaks secara inline).

### Langkah 3: Membuat Proyek Flutter Baru
1. Di VS Code, buka Command Palette dengan menekan `Ctrl + Shift + P`.
2. Ketik dan pilih: `Flutter: New Project`.
3. Pilih template **Application**.
4. Tentukan folder penyimpanan proyek Flutter baru Anda.
5. Beri nama proyek dengan huruf kecil dan underscore (contoh: `bird_farm_mobile`).

---

## 2. ARSITEKTUR & STRUKTUR FOLDER PROYEK (iOS/Cupertino Style)

Untuk menghadirkan tampilan premium yang serasi dengan gaya **iOS (Cupertino Style)** dan arsitektur kode yang bersih, gunakan struktur folder **Layered Architecture** berikut.

### Struktur Folder `lib/` yang Direkomendasikan
```text
lib/
├── core/
│   ├── constants/         # URL API, aset gambar, warna iOS HSL, dan tema
│   │   ├── api_endpoint.dart
│   │   └── app_theme.dart  # Konfigurasi CupertinoThemeData
│   ├── network/           # Konfigurasi HTTP Client (Dio) & interceptor token
│   │   └── api_service.dart
│   ├── utils/             # Helper fungsi (format tanggal, rupiah, validator)
│   │   └── formatters.dart
│   └── widgets/           # Global re-usable Cupertino widgets
│       ├── ios_button.dart
│       └── ios_text_field.dart
├── features/
│   ├── auth/              # Fitur Autentikasi (Sleek iOS Login Page)
│   │   ├── data/          # Model user dan API call untuk auth
│   │   ├── providers/     # State management session login
│   │   └── presentation/  # Tampilan Login dengan gaya iOS Modern
│   ├── dashboard/         # Fitur Dashboard Utama (Role-based)
│   │   ├── providers/
│   │   └── presentation/  
│   │       ├── admin_dashboard_page.dart     # Dashboard Pemantauan Admin (Ringkasan & Chart)
│   │       └── employee_dashboard_page.dart  # Dashboard Kerja Karyawan (Quick Action & Progress)
│   ├── tasks/             # Fitur Papan Tugas Karyawan (Dengan Filter Lengkap)
│   │   ├── data/          # Model task & endpoint request
│   │   ├── providers/     # State management task
│   │   └── presentation/  # Halaman List Tugas, Filter iOS Sheet, & Detail Tugas
│   ├── production/        # Fitur Produksi Telur (Karyawan)
│   │   ├── data/          # Model & API call telur
│   │   ├── providers/     # State input & history
│   │   └── presentation/  # Form Input Produksi (iOS Style) & Histori
│   ├── health/            # Fitur Kesehatan Ayam & Kandang (Karyawan)
│   │   ├── data/          # Model & API call kesehatan
│   │   ├── providers/     # State input & history kesehatan
│   │   └── presentation/  # Form Input Kesehatan (iOS Style) & Histori Sickness
│   ├── notifications/     # Fitur Inbox Notifikasi (In-App)
│   │   └── presentation/  # Tampilan notifikasi bergaya iOS Notification Center
│   └── profile/           # Fitur Profile & Settings
│       └── presentation/  # Halaman detail akun & tombol log out bergaya iOS Settings Group
└── main.dart              # Entry point utama aplikasi & inisialisasi CupertinoApp
```

### Library/Packages Wajib di `pubspec.yaml`
Tambahkan dependensi berikut pada file `pubspec.yaml` proyek Flutter Anda:
```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # iOS Cupertino Icons
  cupertino_icons: ^1.0.8
  
  # State Management & DI
  provider: ^6.1.1
  
  # Network & API Client
  dio: ^5.4.0
  
  # Local Storage untuk Token & Session
  shared_preferences: ^2.2.2
  
  # Desain & UI Helper
  google_fonts: ^6.1.0
  intl: ^0.19.0
  flutter_spinkit: ^5.2.0
  fl_chart: ^0.66.0 # Sangat penting untuk grafik di Dashboard Admin
```

---

## 3. DOKUMENTASI REST API LENGKAP

Seluruh endpoint REST API di bawah ini diakses dengan menggunakan base URL `/api` dan wajib menyertakan header keamanan berikut setelah pengguna berhasil masuk:
`Authorization: Bearer {token}`
`Accept: application/json`

### A. Standardisasi Response JSON

Semua endpoint mengembalikan struktur data JSON yang konsisten:

#### 1. Response Sukses (HTTP Status 200 OK / 201 Created)
```json
{
  "success": true,
  "message": "Pesan sukses operasi.",
  "data": { ... } // Berupa objek atau list data
}
```

#### 2. Response Gagal (HTTP Status 400/401/403/422/500)
```json
{
  "success": false,
  "message": "Penjelasan kegagalan validasi atau kesalahan server."
}
```

---

### B. API AUTENTIKASI (GLOBAL)

#### 1. Login Akun
Mengautentikasi pengguna berdasarkan email dan password, lalu mengembalikan data user, role, dan token akses.
* **URL**: `/api/auth/login`
* **Method**: `POST`
* **Request Body (JSON)**:
  ```json
  {
    "email": "budi.karyawan@birdfarm.com",
    "password": "password123"
  }
  ```
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Login berhasil.",
    "data": {
      "user": {
        "id": 2,
        "name": "Budi Karyawan",
        "email": "budi.karyawan@birdfarm.com",
        "role": "karyawan",
        "phone": "08123456789"
      },
      "token": "3|abcdef123456789g..."
    }
  }
  ```

#### 2. Get Profile User Aktif
Mendapatkan informasi detail profil dari token pengguna yang sedang aktif saat ini.
* **URL**: `/api/auth/profile`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Profil berhasil dimuat.",
    "data": {
      "id": 2,
      "name": "Budi Karyawan",
      "email": "budi.karyawan@birdfarm.com",
      "role": "karyawan",
      "phone": "08123456789"
    }
  }
  ```

#### 3. Logout Akun
Mencabut token sesi aktif saat ini dari database server.
* **URL**: `/api/auth/logout`
* **Method**: `POST`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Logout berhasil."
  }
  ```

---

### C. API ROLE ADMIN (HANYA DASHBOARD PEMANTAUAN)

Sesuai dengan spesifikasi terbaru, aplikasi mobile untuk **Admin hanya berfokus pada dashboard pemantauan** kondisi peternakan secara realtime, sedangkan manajemen CRUD data dilakukan di web admin.

#### 1. Dashboard Admin Stats
Mengambil metrik ringkasan produksi telur, tingkat kesehatan ayam, jumlah kandang bermasalah, dan rasio penyelesaian tugas karyawan.
* **URL**: `/api/admin/dashboard`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Dashboard admin berhasil dimuat.",
    "data": {
      "egg_production": {
        "today_count": 480,
        "yesterday_count": 450,
        "weekly_chart_data": [
          {"date": "2026-05-16", "count": 420},
          {"date": "2026-05-17", "count": 440},
          {"date": "2026-05-18", "count": 460},
          {"date": "2026-05-19", "count": 430},
          {"date": "2026-05-20", "count": 450},
          {"date": "2026-05-21", "count": 480}
        ]
      },
      "tasks_summary": {
        "total_today": 15,
        "completed_today": 12,
        "pending_today": 2,
        "in_progress_today": 1
      },
      "health_summary": {
        "sick_birds_today": 5,
        "dead_birds_today": 1,
        "total_cages_monitored": 10,
        "warning_cages_count": 2
      },
      "active_employees_count": 6
    }
  }
  ```

---

### D. API ROLE KARYAWAN (FITUR UTAMA OPERASIONAL)

Karyawan merupakan pengguna utama aplikasi mobile untuk mencatat aktivitas harian kandang, merespons tugas, dan melaporkan produksi secara instan.

#### 1. Dashboard Karyawan Stats
Menampilkan daftar tugas mendesak hari ini serta ringkasan singkat pencapaian input produksi mereka.
* **URL**: `/api/karyawan/dashboard`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Dashboard karyawan berhasil dimuat.",
    "data": {
      "my_tasks_completed_today": 4,
      "my_tasks_todo_today": 2,
      "my_egg_records_today": 3,
      "my_total_eggs_recorded_today": 280
    }
  }
  ```

#### 2. Get List Tugas (Dengan Filter Lengkap)
Karyawan dapat melihat seluruh daftar tugas kerja bersama dengan kemampuan melakukan filter berdasarkan tanggal, tipe tugas, dan status.
* **URL**: `/api/tasks?date=2026-05-22&status=pending&type=pakan`
* **Parameter Query (Opsional)**:
  - `date`: Format `YYYY-MM-DD` (default: hari ini).
  - `status`: Pilihan status (`pending`, `diterima`, `selesai`).
  - `type`: Jenis tugas (`pakan`, `kebersihan`, `kesehatan`, `vaksin`).
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Daftar tugas berhasil dimuat.",
    "data": [
      {
        "id": 8,
        "title": "Pemberian Pakan Siang",
        "type": "pakan",
        "status": "pending",
        "scheduled_datetime": "2026-05-22 12:00:00",
        "cage": {
          "id": 3,
          "name": "Kandang B Bawah"
        },
        "accepted_by": null,
        "completed_by": null,
        "completed_at": null
      }
    ]
  }
  ```

#### 3. Terima Tugas (Accept Task)
Sebelum mengerjakan tugas bersama, karyawan wajib memencet tombol "Terima Tugas" agar status berubah menjadi `diterima` (in-progress) sehingga menghindari duplikasi pengerjaan oleh karyawan lain.
* **URL**: `/api/tasks/{task_id}/accept`
* **Method**: `PATCH`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Tugas berhasil Anda terima untuk dikerjakan.",
    "data": {
      "id": 8,
      "title": "Pemberian Pakan Siang",
      "status": "diterima",
      "accepted_by": "Budi Karyawan"
    }
  }
  ```
* **Response Gagal (422 Unprocessable Entity - Jika sudah diambil orang lain)**:
  ```json
  {
    "success": false,
    "message": "Tugas ini sudah diterima oleh karyawan lain (Siti Aminah)."
  }
  ```

#### 4. Selesaikan Tugas (Complete Task)
Setelah selesai melakukan aktivitas di lapangan, karyawan menandai tugas tersebut sebagai `selesai`.
* **URL**: `/api/tasks/{task_id}/done`
* **Method**: `PATCH`
* **Request Body (JSON)**:
  ```json
  {
    "notes": "Pakan dedak 15kg habis diberikan, wadah minum sudah dibersihkan."
  }
  ```
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Tugas berhasil diselesaikan.",
    "data": {
      "id": 8,
      "title": "Pemberian Pakan Siang",
      "status": "selesai",
      "completed_by": "Budi Karyawan",
      "completed_at": "2026-05-22 12:35:10"
    }
  }
  ```

#### 5. Input Produksi Telur
Mencatat jumlah butir telur yang berhasil dipanen dari kandang tertentu pada tanggal tertentu.
* **URL**: `/api/production-records`
* **Method**: `POST`
* **Request Body (JSON)**:
  ```json
  {
    "cage_id": 3,
    "date": "2026-05-22",
    "egg_count": 145,
    "broken_egg_count": 3,
    "notes": "Telur ukuran sedang, kondisi bersih."
  }
  ```
* **Response Sukses (201 Created)**:
  ```json
  {
    "success": true,
    "message": "Produksi telur berhasil disimpan.",
    "data": {
      "id": 112,
      "cage_id": 3,
      "recorded_by": "Budi Karyawan",
      "date": "2026-05-22",
      "egg_count": 145,
      "broken_egg_count": 3,
      "notes": "Telur ukuran sedang, kondisi bersih.",
      "created_at": "2026-05-22 13:00:00"
    }
  }
  ```

#### 6. List Histori Produksi Telur (Karyawan)
Mengambil daftar catatan produksi telur yang pernah diinput oleh karyawan yang sedang aktif login.
* **URL**: `/api/production-records`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Riwayat produksi telur berhasil dimuat.",
    "data": [
      {
        "id": 112,
        "cage_name": "Kandang B Bawah",
        "date": "2026-05-22",
        "egg_count": 145,
        "broken_egg_count": 3,
        "notes": "Telur ukuran sedang, kondisi bersih."
      }
    ]
  }
  ```

#### 7. Input Kesehatan Kandang (Laporan Ayam Sakit / Mati)
Menu esensial karyawan untuk melaporkan status kesehatan ayam di kandang tertentu, meliputi gejala sakit, jumlah ayam sakit, jumlah kematian ayam, obat yang diberikan, dll.
* **URL**: `/api/health-records`
* **Method**: `POST`
* **Request Body (JSON)**:
  ```json
  {
    "cage_id": 3,
    "date": "2026-05-22",
    "sick_count": 4,
    "dead_count": 1,
    "symptoms": "Lesu, kotoran kapur putih, nafsu makan turun.",
    "treatment": "Karantina mandiri di kandang isolasi, pemberian vitamin B-Complex.",
    "notes": "Perlu dipantau ketat besok pagi."
  }
  ```
* **Response Sukses (201 Created)**:
  ```json
  {
    "success": true,
    "message": "Laporan kesehatan berhasil disimpan.",
    "data": {
      "id": 55,
      "cage_id": 3,
      "recorded_by": "Budi Karyawan",
      "date": "2026-05-22",
      "sick_count": 4,
      "dead_count": 1,
      "symptoms": "Lesu, kotoran kapur putih, nafsu makan turun.",
      "treatment": "Karantina mandiri di kandang isolasi, pemberian vitamin B-Complex.",
      "notes": "Perlu dipantau ketat besok pagi.",
      "created_at": "2026-05-22 13:10:00"
    }
  }
  ```

#### 8. List Histori Laporan Kesehatan
Mengambil seluruh daftar riwayat laporan kesehatan kandang yang pernah dibuat oleh karyawan.
* **URL**: `/api/health-records`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Riwayat kesehatan berhasil dimuat.",
    "data": [
      {
        "id": 55,
        "cage_name": "Kandang B Bawah",
        "date": "2026-05-22",
        "sick_count": 4,
        "dead_count": 1,
        "symptoms": "Lesu, kotoran kapur putih, nafsu makan turun.",
        "treatment": "Karantina mandiri di kandang isolasi, pemberian vitamin B-Complex.",
        "notes": "Perlu dipantau ketat besok pagi."
      }
    ]
  }
  ```

#### 9. Get In-App Notifications Inbox
Membaca daftar riwayat pemberitahuan penugasan dari sistem yang masuk ke inbox aplikasi.
* **URL**: `/api/notifications`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Daftar notifikasi berhasil dimuat.",
    "data": [
      {
        "id": 14,
        "title": "Tugas Baru Dibuat",
        "message": "Tugas 'Vaksinasi ND' telah ditambahkan untuk besok pagi.",
        "read_at": null,
        "created_at": "2026-05-22 19:30:00"
      }
    ]
  }
  ```

---

## 4. CONTOH KODE IMPLEMENTASI DART (CUPERTINO STYLE)

Untuk membuat antarmuka terasa premium bergaya native iOS, kita menggunakan **Cupertino Design Widgets** bawaan Flutter yang dibalut dengan interceptor Dio untuk melayani Sanctum JWT Token.

### A. ApiService (Dio Client & Interceptor)
Buat file `lib/core/network/api_service.dart`. File ini menyimpan token login secara lokal di `SharedPreferences` dan menyisipkannya secara otomatis di header HTTP.

```dart
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio _dio = Dio();
  static const String baseUrl = "http://192.168.1.100:8000/api"; // Ganti dengan IP server lokal Anda

  ApiService() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
    
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Accept'] = 'application/json';
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          if (e.response?.statusCode == 401) {
            // Sesi kedaluwarsa, trigger auto-logout di state management
          }
          return handler.next(e);
        },
      ),
    );
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    return await _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) async {
    return await _dio.post(path, data: data);
  }

  Future<Response> put(String path, {dynamic data}) async {
    return await _dio.put(path, data: data);
  }

  Future<Response> patch(String path, {dynamic data}) async {
    return await _dio.patch(path, data: data);
  }

  Future<Response> delete(String path) async {
    return await _dio.delete(path);
  }
}
```

### B. AuthProvider (State Management)
Buat file `lib/features/auth/providers/auth_provider.dart`.

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _token;
  Map<String, dynamic>? _user;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;
  Map<String, dynamic>? get user => _user;
  String get userRole => _user?['role'] ?? 'karyawan';

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('auth_token')) return;
    _token = prefs.getString('auth_token');
    
    try {
      final response = await _apiService.get('/auth/profile');
      if (response.data['success']) {
        _user = response.data['data'];
        notifyListeners();
      } else {
        await logout();
      }
    } catch (_) {
      _token = null;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (response.data['success']) {
        final data = response.data['data'];
        _token = data['token'];
        _user = data['user'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (_) {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<void> logout() async {
    try {
      await _apiService.post('/auth/logout');
    } catch (_) {}
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    notifyListeners();
  }
}
```

### C. Cupertino Main Navigation (Bottom Tab Bar)
Implementasi iOS Navigation Bar yang rapi di `lib/features/dashboard/presentation/main_navigation.dart` yang hanya menampilkan 5 menu utama sesuai request pengguna: **Dashboard, Tugas, Telur, Notifikasi, Profile**.

```dart
import 'package:flutter/cupertino.dart';
import 'employee_dashboard_page.dart';
import '../../tasks/presentation/tasks_list_page.dart';
import '../../production/presentation/egg_production_page.dart';
import '../../notifications/presentation/notifications_page.dart';
import '../../profile/presentation/profile_page.dart';

class MainNavigation extends StatelessWidget {
  const MainNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        activeColor: CupertinoColors.activeOrange,
        inactiveColor: CupertinoColors.systemGrey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.home),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.square_list),
            label: 'Tugas',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.circle_grid_3x3), // Mewakili telur/petak panen
            label: 'Telur',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.bell),
            label: 'Notifikasi',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person),
            label: 'Profile',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        switch (index) {
          case 0:
            return CupertinoTabView(builder: (_) => const EmployeeDashboardPage());
          case 1:
            return CupertinoTabView(builder: (_) => const TasksListPage());
          case 2:
            return CupertinoTabView(builder: (_) => const EggProductionPage());
          case 3:
            return CupertinoTabView(builder: (_) => const NotificationsPage());
          case 4:
            return CupertinoTabView(builder: (_) => const ProfilePage());
          default:
            return CupertinoTabView(builder: (_) => const EmployeeDashboardPage());
        }
      },
    );
  }
}
```

---

## 5. PROMPT EMAS UNTUK CLAUDE CODE (REVISI UI & INTEGRASI)

Salin seluruh teks di bawah ini ke asisten **Claude Code** Anda untuk memicu pembaruan aplikasi Flutter secara komprehensif, cepat, dan otomatis:

```text
Halo Claude Code! Saya sudah berhasil mengimplementasikan fitur login pada aplikasi Flutter mobile "Bird Farm MIS". Sekarang saya ingin merombak total seluruh UI aplikasi dengan gaya native iOS (Cupertino Style) yang sangat premium, rapi, dan responsif. 

Tolong ikuti panduan arsitektur dan persyaratan spesifik berikut ini secara utuh:

1. PERSYARATAN STYLE (TAMPILAN):
- Ubah semua widget yang menggunakan Material Design (Scaffold, AppBar, TextField, Button, Card, BottomNavigationBar, Dropdown) menjadi padanannya di iOS menggunakan "Cupertino Library" (CupertinoPageScaffold, CupertinoNavigationBar, CupertinoTextField, CupertinoButton, CupertinoScrollbar, CupertinoContextMenu, CupertinoTabBar, dll).
- Gunakan skema warna yang premium khas iOS dengan aksen oranye aktif (CupertinoColors.activeOrange), latar belakang putih abu-abu iOS yang bersih (CupertinoColors.systemGroupedBackground), dan efek glassmorphism (transparansi blur) pada panel navbar atas dan tabbar bawah jika memungkinkan.
- Tipografi menggunakan Google Fonts 'Inter' atau 'Outfit' yang halus dan berkelas dengan ukuran serta ketebalan yang bervariasi.

2. STRUKTUR BOTTOM NAVIGATION BAR (Navbutton):
- Ubah/buat bilah navigasi bawah (CupertinoTabBar) agar HANYA menampilkan 5 menu tombol:
  1) Dashboard
  2) Tugas
  3) Telur
  4) Notifikasi
  5) Profile

3. LOGIKA HALAMAN ROLE-BASED (KARYAWAN VS ADMIN):
Aplikasi mobile ini ditujukan dominan untuk KARYAWAN dengan hak akses operasional lapangan penuh, sedangkan ADMIN hanya memiliki Dashboard saja di aplikasi untuk melakukan pemantauan metrik secara pasif.
- Saat user login, cek data `user['role']` dari AuthProvider:
  * Jika ROLE = 'admin', arahkan ke `AdminDashboardPage` (halaman mandiri tanpa Bottom Navigation Bar, hanya menampilkan grafik fl_chart produksi telur mingguan, status rasio tugas karyawan, ringkasan jumlah ayam sakit/mati hari ini, dan tombol log out di atas).
  * Jika ROLE = 'karyawan', arahkan ke `MainNavigation` (dengan 5 tab bar di atas).

4. IMPLEMENTASI HALAMAN KARYAWAN (CUPERTINO STYLE):
Tolong revisi dan buat halaman-halaman berikut dengan struktur Cupertino yang sangat elegan:

A. Login Page:
- Desain minimalis elegan bernuansa peternakan modern.
- Menggunakan CupertinoTextField dengan placeholder yang bersih, border melengkung halus, ikon email/gembok di sebelah kiri, dan tombol CupertinoButton padat berwarna oranye untuk proses masuk.

B. Employee Dashboard Page (Tab 1):
- Menampilkan sapaan akrab berdasar waktu (misal: "Selamat Pagi, Budi!").
- Kartu progress kerja hari ini bergaya melingkar (Circular Progress) atau bar horizontal untuk menunjukkan berapa tugas yang sudah diselesaikan dari total tugas.
- Tombol Quick Actions berbentuk grid iOS rounded card:
  * "Catat Produksi" (membuka form input telur)
  * "Lapor Kesehatan" (membuka form input kesehatan ayam/kandang)
- Ringkasan metrik pribadi (jumlah telur dikumpulkan hari ini, tugas selesai hari ini).

C. Tugas List Page (Tab 2) - Dengan Fitur Filter Seperti Web Karyawan:
- Menampilkan daftar tugas harian bersama yang diambil dari API `GET /api/tasks`.
- Wajib memiliki baris tombol filter iOS bergaya Pill/Segmented Control di bagian atas list untuk menyaring daftar tugas berdasarkan:
  * Status: "Semua", "Pending" (Belum dikerjakan), "Diterima" (Sedang dikerjakan), "Selesai".
  * Tipe Tugas: "Pakan", "Kebersihan", "Kesehatan", "Vaksin".
  * Filter Tanggal: Tombol kalender cupertino (CupertinoDatePicker) untuk mengubah saringan tanggal (default: hari ini).
- Tiap item kartu tugas memiliki detail nama tugas, jam pengerjaan, nama kandang, dan indikator status berupa kapsul berwarna halus:
  * Pending (Abu-abu lembut) -> Menyediakan tombol Cupertino "Terima Tugas" (trigger PATCH /api/tasks/{id}/accept).
  * Diterima (Biru lembut) -> Menyediakan tombol Cupertino "Tandai Selesai" yang memunculkan CupertinoActionSheet/Dialog untuk memasukkan catatan pengerjaan (trigger PATCH /api/tasks/{id}/done).
  * Selesai (Hijau lembut) -> Menampilkan nama karyawan yang menyelesaikan dan jam selesainya.

D. Telur Page (Tab 3):
- Menampilkan dua sub-halaman (bisa berbentuk segmented control di bagian atas: "Input Baru" dan "Riwayat").
- Halaman "Input Baru" berupa form Cupertino utuh:
  * Pilih Kandang (Dropdown list via CupertinoPicker atau popup list).
  * Masukkan Jumlah Telur Utuh & Telur Pecah/Rusak (CupertinoTextField angka).
  * Pilih Tanggal (CupertinoDatePicker bergaya inline).
  * Catatan Tambahan (Text area).
  * Tombol CupertinoButton "Simpan Data Telur" yang memanggil POST /api/production-records.
- Halaman "Riwayat" menampilkan daftar list inputan telur pribadi karyawan di masa lalu yang ditarik dari GET /api/production-records lengkap dengan tanggal dan total telur terkumpul.

E. Lapor Kesehatan Page (Sub-halaman Quick Action Dashboard):
- Form Cupertino untuk menginput status kesehatan kandang (memanggil POST /api/health-records):
  * Pilih Kandang.
  * Masukkan Jumlah Ayam Sakit & Jumlah Ayam Mati (angka).
  * Deskripsi Gejala/Symptoms (misal: lesu, kotoran putih).
  * Pengobatan/Treatment yang diberikan (misal: isolasi mandiri, obat A).
  * Catatan Opsional.
- Sediakan juga tab/tampilan list histori riwayat laporan kesehatan yang pernah dibuat sebelumnya.

F. Notifications Page (Tab 4):
- List notifikasi masuk (inbox) dengan tampilan iOS Notification Center (kartu notifikasi dengan ikon lonceng, judul, pesan singkat, waktu relatif "5 menit yang lalu", dan tombol swipe-to-read atau ketuk untuk menandai sudah dibaca).

G. Profile Page (Tab 5):
- Avatar melingkar besar, nama lengkap, email, role, dan nomor telepon.
- Didesain mirip menu pengaturan iOS (CupertinoFormSection & CupertinoFormRow) yang berisikan info akun secara read-only.
- Tombol "Keluar" (Log Out) berwarna merah mencolok (CupertinoColors.destructiveRed) di bagian paling bawah dalam bentuk baris tombol iOS List.

5. INTEGRASI API & STATE MANAGEMENT:
- Pastikan semua integrasi API menggunakan `ApiService` berbasis Dio yang menyematkan Token Bearer secara otomatis di setiap request.
- Gunakan ChangeNotifier `AuthProvider` untuk mendistribusikan status login secara reaktif ke seluruh UI.
- Buat penanganan error loading yang mulus menggunakan CupertinoActivityIndicator (spinner iOS) di setiap proses fetch data.

Tolong rancang dan ubah file-file Flutter saya sekarang ya agar memiliki estetika premium ini!
```
