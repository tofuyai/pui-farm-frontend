# Panduan Pengembangan Flutter & Dokumentasi API: Bird Farm MIS

Dokumen ini dirancang sebagai panduan lengkap bagi developer untuk membangun aplikasi mobile pendamping sistem **Bird Farm MIS** menggunakan **Flutter** dan **VS Code**. Dokumen ini mencakup panduan setup environment, arsitektur aplikasi, konfigurasi Firebase realtime push notifications, serta spesifikasi lengkap REST API untuk role **Admin** dan **Karyawan**.

---

## DAFTAR ISI
1. [Panduan Setup Flutter di VS Code](#1-panduan-setup-flutter-di-vs-code)
2. [Arsitektur & Struktur Folder Proyek](#2-arsitektur--struktur-folder-proyek)
3. [Integrasi Firebase Cloud Messaging (FCM) Realtime](#3-integrasi-firebase-cloud-messaging-fcm-realtime)
4. [Dokumentasi REST API Lengkap](#4-dokumentasi-rest-api-lengkap)
   - [A. Standardisasi Response JSON](#a-standardisasi-response-json)
   - [B. API Autentikasi (Global)](#b-api-autentikasi-global)
   - [C. API Role Admin](#c-api-role-admin)
   - [D. API Role Karyawan](#d-api-role-karyawan)
5. [Contoh Kode Implementasi Dart (Flutter)](#5-contoh-kode-implementasi-dart-flutter)
   - [A. ApiService (Interceptors & Dio)](#a-apiservice-interceptors--dio)
   - [B. State Management (AuthProvider)](#b-state-management-authprovider)
   - [C. Firebase Notification Service](#c-firebase-notification-service)
   - [D. UI Form Input Produksi Telur](#d-ui-form-input-produksi-telur)

---

## 1. PANDUAN SETUP FLUTTER DI VS CODE

Untuk memulai pembuatan aplikasi Flutter dengan Visual Studio Code (VS Code), ikuti langkah-langkah sistematis berikut:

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
6. VS Code akan membuat struktur dasar proyek secara otomatis.

---

## 2. ARSITEKTUR & STRUKTUR FOLDER PROYEK

Untuk menjamin skalabilitas dan kemudahan maintenance aplikasi, kita menggunakan **Layered Architecture (Clean Architecture Ringkas)** yang memisahkan antara logika bisnis, data, dan antarmuka (UI).

### Struktur Folder `lib/` yang Direkomendasikan
```text
lib/
├── core/
│   ├── constants/         # URL API, aset gambar, warna, dan tema aplikasi
│   │   ├── api_endpoint.dart
│   │   └── app_colors.dart
│   ├── network/           # Konfigurasi HTTP Client (Dio/Http) & interceptor token
│   │   └── api_service.dart
│   ├── utils/             # Helper fungsi (format tanggal, angka, validator)
│   │   └── date_formatter.dart
│   └── widgets/           # Global re-usable widgets (custom button, textfield, dll)
│       └── custom_button.dart
├── features/
│   ├── auth/              # Fitur Autentikasi (Login & Profile)
│   │   ├── data/          # Model user dan API call untuk auth
│   │   ├── providers/     # State management session login
│   │   └── presentation/  # Tampilan Login & Profile
│   ├── dashboard/         # Fitur Dashboard (Admin & Karyawan)
│   │   ├── providers/
│   │   └── presentation/  # Dashboard Admin & Dashboard Karyawan (Role-based)
│   ├── tasks/             # Fitur Tugas / Task Management
│   │   ├── data/          # Model task & endpoint request
│   │   ├── providers/     # State management task realtime
│   │   └── presentation/  # Halaman CRUD (Admin) & List Tugas (Karyawan)
│   ├── production/        # Fitur Input Produksi Telur (Karyawan)
│   │   ├── data/
│   │   ├── providers/
│   │   └── presentation/  # Form input & riwayat produksi
│   └── notifications/     # Fitur Notifikasi Realtime
│       ├── data/
│       ├── providers/
│       └── presentation/  # Halaman notifikasi inbox
└── main.dart              # Entry point utama aplikasi & inisialisasi Firebase
```

### Library/Packages Wajib di `pubspec.yaml`
Tambahkan dependensi berikut pada file `pubspec.yaml` proyek Flutter Anda:
```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management & DI
  provider: ^6.1.1
  
  # Network & API Client
  dio: ^5.4.0
  
  # Local Storage untuk Token & Session
  shared_preferences: ^2.2.2
  
  # Firebase Core & Messaging (Push Notification)
  firebase_core: ^2.24.0
  firebase_messaging: ^14.7.10
  flutter_local_notifications: ^16.1.0
  
  # Desain & UI Helper
  google_fonts: ^6.1.0
  intl: ^0.19.0
  flutter_spinkit: ^5.2.0
```

---

## 3. INTEGRASI FIREBASE CLOUD MESSAGING (FCM) REALTIME

Firebase Cloud Messaging (FCM) digunakan agar Karyawan mendapatkan notifikasi jadwal kerja (*realtime push notification*) secara instan.

### Diagram Alur Token & Notifikasi Realtime
```mermaid
sequenceDiagram
    participant FlutterApp as Aplikasi Flutter (HP)
    participant FCM as Firebase Cloud Messaging
    participant Backend as Laravel API Backend

    FlutterApp->>FCM: 1. Request FCM Token perangkat
    FCM-->>FlutterApp: 2. Mengembalikan FCM Token unik
    FlutterApp->>Backend: 3. Kirim FCM Token ke API (PUT /profile/fcm-token)
    Backend-->>FlutterApp: 4. FCM Token tersimpan di Database User
    Note over Backend: Ada tugas baru atau waktu jadwal tiba
    Backend->>FCM: 5. Trigger Push Notification (membawa payload)
    FCM->>FlutterApp: 6. Push Notification muncul secara Realtime!
```

### Langkah Setup Firebase (Backend & Frontend)

Integrasi Firebase Cloud Messaging (FCM) membutuhkan setup di tiga tempat: **Firebase Console**, **Laravel Backend (Server-side)**, dan **Aplikasi Flutter (Client-side)**. Berikut panduan langkah demi langkahnya:

---

### A. KONFIGURASI DI FIREBASE CONSOLE

1. **Buat Proyek Firebase**:
   - Buka [Firebase Console](https://console.firebase.google.com/).
   - Klik **Add Project**, beri nama proyek Anda (contoh: `bird-farm-mis`).
   - Centang opsi *Enable Google Analytics* (opsional, disarankan), lalu klik **Create Project**.

2. **Dapatkan File Kredensial untuk Laravel Backend (Service Account JSON)**:
   Agar server Laravel Anda diizinkan mengirim notifikasi ke perangkat HP melalui Google FCM, Anda membutuhkan file kunci privat (*Service Account*).
   - Di Firebase Console, klik ikon roda gigi ⚙️ (Project Settings) di pojok kiri atas.
   - Masuk ke tab **Service accounts**.
   - Klik tombol **Generate new private key** di bagian bawah.
   - File JSON kunci privat akan terunduh otomatis ke komputer Anda (misalnya: `bird-farm-mis-firebase-adminsdk-xxxxx.json`). 
   - **Simpan file ini baik-baik!** File ini berisi kredensial rahasia untuk mengakses Firebase Anda.

3. **Mendapatkan Project ID**:
   - Di tab **General** pada menu Project Settings, catat nilai **Project ID** Anda (contoh: `bird-farm-mis`). Ini akan digunakan di konfigurasi backend.

---

### B. SETUP FIREBASE DI BACKEND (LARAVEL)

Agar Laravel bisa memicu push notification realtime saat tugas baru dibuat atau jadwal tiba, Anda dapat menggunakan library resmi PHP Firebase.

#### Langkah 1: Install Package Firebase di Laravel
Hubungkan ke terminal Laravel Anda, dan jalankan perintah:
```bash
composer require kreait/laravel-firebase
```

#### Langkah 2: Daftarkan Service Account JSON ke Laravel
1. Rename file JSON privat yang Anda unduh dari Firebase tadi menjadi `firebase-service-account.json`.
2. Letakkan file tersebut di dalam folder Laravel Anda pada path: `storage/app/firebase/firebase-service-account.json`.
3. Buka file `.env` Laravel Anda, lalu tambahkan baris konfigurasi berikut:
   ```env
   FIREBASE_CREDENTIALS=storage/app/firebase/firebase-service-account.json
   ```

#### Langkah 3: Contoh Logika Pengiriman Push Notification di Laravel
Anda bisa membuat sebuah Service khusus di Laravel (contoh: `app/Services/FCMService.php`) untuk mengirimkan notifikasi.

```php
<?php

namespace App\Services;

use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\Notification;
use Kreait\Firebase\Contract\Messaging;

class FCMService
{
    protected $messaging;

    public function __construct(Messaging $messaging)
    {
        $this->messaging = $messaging;
    }

    /**
     * Mengirim notifikasi ke satu user berdasarkan FCM Token
     */
    public function sendToDevice($deviceToken, $title, $body, $data = [])
    {
        if (empty($deviceToken)) return false;

        $message = CloudMessage::withTarget('token', $deviceToken)
            ->withNotification(Notification::create($title, $body))
            ->withData($data); // Data tambahan custom untuk dibaca Flutter

        try {
            $this->messaging->send($message);
            return true;
        } catch (\Exception $e) {
            \Log::error("FCM Send Error: " . $e->getMessage());
            return false;
        }
    }
}
```

*Cara Pemicuan di Controller/Console Task Laravel*:
```php
// Pemicuan saat tugas baru dibuat oleh Admin
$fcmService = app(\App\Services\FCMService::class);

// Ambil token seluruh karyawan aktif
$tokens = \App\Models\User::where('role', 'karyawan')
    ->whereNotNull('fcm_token')
    ->pluck('fcm_token');

foreach ($tokens as $token) {
    $fcmService->sendToDevice(
        $token, 
        "Tugas Baru: " . $task->title, 
        "Jadwal tugas pada " . $task->scheduled_datetime->format('H:i') . " WIB.",
        ['task_id' => (string) $task->id]
    );
}
```

---

### C. SETUP FIREBASE DI FRONTEND (FLUTTER)

Konfigurasi ini disiapkan agar aplikasi Flutter dapat mendaftarkan token unik perangkatnya ke Firebase.

#### Langkah 1: Persiapan Node.js & Firebase CLI
1. Pastikan Anda telah menginstal [Node.js](https://nodejs.org/) di komputer Anda.
2. Buka Terminal/CMD Anda, lalu instal **Firebase Tools** secara global:
   ```bash
   npm install -g firebase-tools
   ```
3. Login ke akun Google yang sama dengan akun Firebase Console Anda:
   ```bash
   firebase login
   ```

#### Langkah 2: Inisialisasi Proyek Flutter dengan FlutterFire CLI
1. Di terminal VS Code pada direktori root proyek Flutter Anda, jalankan perintah untuk mengaktifkan FlutterFire CLI secara global:
   ```bash
   dart pub global activate flutterfire_cli
   ```
2. Jalankan perintah konfigurasi otomatis:
   ```bash
   flutterfire configure
   ```
3. CLI akan menanyakan beberapa opsi:
   - **Select Firebase Project**: Pilih proyek Firebase yang telah Anda buat (`bird-farm-mis`).
   - **Select Platforms**: Centang platform target Anda (pilih **android** dan/atau **ios** menggunakan tombol Spacebar, lalu tekan Enter).
4. CLI akan bekerja secara otomatis untuk:
   - Mendaftarkan ID aplikasi Anda di Firebase Console.
   - Mengunduh file konfigurasi rahasia `google-services.json` dan menyimpannya di folder `android/app/` Flutter Anda secara otomatis.
   - Membuat file `lib/firebase_options.dart` di proyek Flutter yang berisi konfigurasi lengkap API key Firebase Anda.

#### Langkah 3: Inisialisasi Firebase di main.dart
Buka file `lib/main.dart` di proyek Flutter Anda, lalu sesuaikan kode inisialisasi awal agar Firebase aktif saat aplikasi pertama kali dijalankan:

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // File otomatis yang digenerate FlutterFire CLI
import 'core/services/notification_service.dart';
import 'package:provider/provider.dart';
import 'features/auth/providers/auth_provider.dart';

void main() async {
  // Pastikan binding Flutter diinisialisasi sebelum Firebase
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi Firebase Core
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inisialisasi Notification Service untuk FCM
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bird Farm Mobile',
      theme: ThemeData(
        primarySwatch: Colors.amber,
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(child: Text("Memuat Aplikasi...")),
      ),
    );
  }
}
```

---

### D. PENANGANAN NOTIFIKASI DI SISI FLUTTER

Secara garis besar, notifikasi push yang dikirim oleh backend Laravel akan diterima oleh Flutter dalam tiga status siklus hidup aplikasi (*lifecycle*):

1. **Foreground State** (Aplikasi sedang aktif dibuka dan berada di layar utama):
   Secara default, OS Android tidak memunculkan spanduk pop-up di atas layar jika aplikasi sedang aktif. Oleh karena itu, kita mendengarkan stream `FirebaseMessaging.onMessage` dan memicu spanduk manual menggunakan library `flutter_local_notifications`.
2. **Background State** (Aplikasi diminimalkan/ditinggal di background):
   Aplikasi dalam mode background akan menerima push notification yang langsung diproses oleh sistem operasi (Android/iOS) untuk menampilkan banner standar di laci notifikasi tanpa membutuhkan baris kode aktif di Flutter.
3. **Terminated State** (Aplikasi benar-benar tertutup rapat):
   Saat pengguna mengeklik notifikasi ketika aplikasi sedang mati, Flutter menggunakan method `FirebaseMessaging.instance.getInitialMessage()` di fase inisialisasi awal untuk menangkap payload data notifikasi tersebut dan langsung mengarahkan pengguna ke halaman spesifik (misal: halaman detail tugas).


---

## 4. DOKUMENTASI REST API LENGKAP

Berikut adalah spesifikasi teknis Endpoint API yang dikonsumsi oleh aplikasi Flutter. 

### A. Standardisasi Response JSON

Seluruh Endpoint API di Bird Farm MIS mengembalikan format JSON standar untuk mempermudah parsing di sisi Flutter.

#### 1. Response Sukses (HTTP Status 200 OK)
```json
{
  "success": true,
  "message": "Operasi berhasil diselesaikan.",
  "data": { ... }
}
```

#### 2. Response Sukses dengan Paginasi (Untuk List Data)
```json
{
  "success": true,
  "message": "Data berhasil dimuat.",
  "data": [ ... ],
  "meta": {
    "page": 1,
    "total": 45,
    "per_page": 15,
    "last_page": 3
  }
}
```

#### 3. Response Gagal (HTTP Status 400/401/422/500)
```json
{
  "success": false,
  "message": "Pesan kegagalan sistem atau validasi form."
}
```

---

### B. API AUTENTIKASI (GLOBAL)

Semua endpoint kecuali **Login** membutuhkan header otentikasi:
`Authorization: Bearer {token}`

#### 1. Login Akun
Mengautentikasi pengguna dan mengembalikan Token Akses (Sanctum) serta informasi Role.
* **URL**: `/api/auth/login`
* **Method**: `POST`
* **Request Body (JSON)**:
  ```json
  {
    "email": "karyawan1@birdfarm.com",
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
        "email": "karyawan1@birdfarm.com",
        "role": "karyawan"
      },
      "token": "3|abcdef123456789g..."
    }
  }
  ```

#### 2. Get Profile User Aktif
Mendapatkan info detail profile user yang sedang login saat ini.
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
      "email": "karyawan1@birdfarm.com",
      "role": "karyawan",
      "phone": "08123456789"
    }
  }
  ```

#### 3. Update FCM Token (Realtime Push Notification)
Mengirimkan FCM Token perangkat setelah Flutter berhasil melakukan register ke Firebase, agar tersimpan di baris database user.
* **URL**: `/api/profile/fcm-token`
* **Method**: `PUT`
* **Request Body (JSON)**:
  ```json
  {
    "fcm_token": "fX29zP1A9...token_panjang_dari_firebase_client"
  }
  ```
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "FCM token berhasil diperbarui."
  }
  ```

#### 4. Logout Akun
Menghapus token sesi aktif saat ini dari database server.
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

### C. API ROLE ADMIN

Fitur mobile untuk Admin difokuskan pada ringkasan pemantauan dan pengelolaan tugas karyawan (CRUD).

#### 1. Dashboard Admin Stats
Mengambil rangkuman metrik utama peternakan hari ini untuk dashboard Admin.
* **URL**: `/api/admin/dashboard`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Dashboard admin berhasil dimuat.",
    "data": {
      "total_tasks_today": 12,
      "pending_tasks": 4,
      "completed_tasks": 8,
      "egg_production_today": 350,
      "sick_birds_count": 2,
      "active_employees": 5
    }
  }
  ```

#### 2. Create Task (Admin Membuat Tugas)
Admin menjadwalkan tugas baru untuk dikerjakan bersama oleh Karyawan di lapangan.
* **URL**: `/api/tasks`
* **Method**: `POST`
* **Request Body (JSON)**:
  ```json
  {
    "title": "Pemberian Pakan Siang",
    "cage_id": 1,
    "type": "pakan",
    "scheduled_datetime": "2026-05-21 12:00:00"
  }
  ```
* **Response Sukses (201 Created)**:
  ```json
  {
    "success": true,
    "message": "Tugas berhasil dijadwalkan.",
    "data": {
      "id": 15,
      "title": "Pemberian Pakan Siang",
      "type": "pakan",
      "status": "pending",
      "scheduled_datetime": "2026-05-21 12:00:00",
      "cage": {
        "id": 1,
        "name": "Kandang A1"
      },
      "completed_by": null,
      "completed_at": null
    }
  }
  ```

#### 3. Update Task (Admin Mengedit Tugas)
Admin mengubah informasi tugas yang statusnya masih pending.
* **URL**: `/api/tasks/{task_id}`
* **Method**: `PUT`
* **Request Body (JSON)**:
  ```json
  {
    "title": "Pemberian Pakan Siang (Dipercepat)",
    "cage_id": 1,
    "type": "pakan",
    "scheduled_datetime": "2026-05-21 11:30:00"
  }
  ```
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Tugas berhasil diperbarui.",
    "data": {
      "id": 15,
      "title": "Pemberian Pakan Siang (Dipercepat)",
      "type": "pakan",
      "status": "pending",
      "scheduled_datetime": "2026-05-21 11:30:00",
      "cage": {
        "id": 1,
        "name": "Kandang A1"
      }
    }
  }
  ```

#### 4. Delete Task (Admin Menghapus Tugas)
* **URL**: `/api/tasks/{task_id}`
* **Method**: `DELETE`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Tugas berhasil dihapus."
  }
  ```

---

### D. API ROLE KARYAWAN

Fitur mobile karyawan dikhususkan untuk eksekusi tugas lapangan dan input data produksi secara realtime.

#### 1. Dashboard Karyawan Stats
Menampilkan progress kerja pribadi dan produksi telur mandiri hari ini.
* **URL**: `/api/karyawan/dashboard`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Dashboard karyawan berhasil dimuat.",
    "data": {
      "tasks_todo_today": 3,
      "tasks_completed_today": 5,
      "my_production_records_count": 2,
      "total_my_eggs_recorded": 150
    }
  }
  ```

#### 2. Get List Tugas Bersama
Mengambil daftar papan tugas bersama. Karyawan hanya bisa melihat tugas hari ini dengan filter tertentu (misalnya status: `pending` atau `selesai`).
* **URL**: `/api/tasks?status=pending&date=2026-05-21`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Daftar tugas berhasil dimuat.",
    "data": [
      {
        "id": 1,
        "title": "Pemberian Pakan Pagi",
        "type": "pakan",
        "status": "pending",
        "scheduled_datetime": "2026-05-21 08:00:00",
        "cage": {
          "id": 1,
          "name": "Kandang A1"
        },
        "completed_by": null,
        "completed_at": null
      }
    ],
    "meta": {
      "page": 1,
      "total": 1,
      "per_page": 15,
      "last_page": 1
    }
  }
  ```

#### 3. Mark Task as Done (Menyelesaikan Tugas)
Karyawan mengeklik tombol "Selesai" pada tugas tertentu di lapangan untuk sinkronisasi seketika.
* **URL**: `/api/tasks/{task_id}/done`
* **Method**: `PATCH`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Task berhasil ditandai selesai.",
    "data": {
      "id": 1,
      "title": "Pemberian Pakan Pagi",
      "status": "selesai",
      "completed_by": "Budi Karyawan",
      "completed_at": "2026-05-21 08:14:22"
    }
  }
  ```
* **Response Error (422 Unprocessable - Jika sudah dikerjakan karyawan lain)**:
  ```json
  {
    "success": false,
    "message": "Tugas ini sudah diselesaikan oleh karyawan lain."
  }
  ```

#### 4. Input Produksi Telur
Menu bagi Karyawan untuk menginput data jumlah telur yang dihasilkan per kandang hari ini.
* **URL**: `/api/production-records`
* **Method**: `POST`
* **Request Body (JSON)**:
  ```json
  {
    "cage_id": 1,
    "date": "2026-05-21",
    "egg_count": 120,
    "notes": "Produksi sangat stabil, telur bersih."
  }
  ```
* **Response Sukses (201 Created)**:
  ```json
  {
    "success": true,
    "message": "Data produksi telur berhasil disimpan.",
    "data": {
      "id": 42,
      "cage_id": 1,
      "recorded_by": 2,
      "date": "2026-05-21",
      "egg_count": 120,
      "notes": "Produksi sangat stabil, telur bersih.",
      "created_at": "2026-05-21 16:54:00"
    }
  }
  ```

#### 5. List Histori Produksi Telur
Menampilkan riwayat input produksi telur karyawan.
* **URL**: `/api/production-records`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Riwayat produksi telur berhasil dimuat.",
    "data": [
      {
        "id": 42,
        "cage_name": "Kandang A1",
        "date": "2026-05-21",
        "egg_count": 120,
        "recorded_by": "Budi Karyawan",
        "notes": "Produksi sangat stabil, telur bersih."
      }
    ]
  }
  ```

#### 6. Get Notifications Inbox (Notifikasi In-App)
Mengambil daftar history notifikasi yang masuk ke perangkat.
* **URL**: `/api/notifications`
* **Method**: `GET`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Notifikasi berhasil dimuat.",
    "data": [
      {
        "id": "notif-99",
        "title": "Jadwal Pakan Kandang A1",
        "message": "Waktunya pemberian pakan pukul 08:00 WIB.",
        "read_at": null,
        "created_at": "2026-05-21 08:00:02"
      }
    ]
  }
  ```

#### 7. Mark Notification as Read
* **URL**: `/api/notifications/{notification_id}/read`
* **Method**: `PATCH`
* **Response Sukses (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Notifikasi ditandai dibaca."
  }
  ```

---

## 5. CONTOH KODE IMPLEMENTASI DART (FLUTTER)

Berikut adalah cetak biru kode (*code implementation snippet*) Flutter modern untuk memudahkan Anda menyalin dan menerapkan logika utama.

### A. ApiService (Interceptors & Dio)
Buat file `lib/core/network/api_service.dart`. Kode ini secara otomatis melampirkan Bearer Token di setiap request jika token tersimpan di memori lokal (`SharedPreferences`).

```dart
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio _dio = Dio();
  static const String baseUrl = "http://192.168.1.10:8000/api"; // Ganti dengan IP local/server Anda

  ApiService() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
    
    // Menambahkan Interceptor Otomatis untuk Token Keamanan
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
          // Logika global handling error (misal: Token expired)
          if (e.response?.statusCode == 401) {
            // Sesi kedaluwarsa, lakukan logout otomatis di Flutter UI
          }
          return handler.next(e);
        },
      ),
    );
  }

  // Wrapper HTTP Method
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

---

### B. State Management (AuthProvider)
Buat file `lib/features/auth/providers/auth_provider.dart` untuk mengelola login session secara reaktif ke semua widget.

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

  // Otomatis cek token saat aplikasi pertama kali dibuka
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
    } catch (e) {
      _token = null;
      notifyListeners();
    }
  }

  // Fungsi Login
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
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  // Fungsi Logout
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

---

### C. Firebase Notification Service
Buat file `lib/core/services/notification_service.dart`. Kelas ini mengurus inisialisasi Firebase, mendengarkan notifikasi realtime, dan memicu dialog/spanduk lokal.

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../network/api_service.dart';

// Harus top-level function untuk background handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Background message received: ${message.messageId}");
}

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final ApiService _apiService = ApiService();
  final FlutterLocalNotificationsPlugin _localNotif = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Request Permission (Wajib untuk iOS dan Android 13+)
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 2. Setup Background Handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 3. Setup Local Notifications untuk Foreground Banner
    const AndroidInitializationSettings androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(android: androidInit);
    await _localNotif.initialize(initSettings);

    // 4. Listen saat aplikasi di Foreground (Aktif dibuka)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      if (notification != null && android != null) {
        _localNotif.show(
          notification.hashCode,
          notification.title,
          notification.body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'bird_farm_channel', // id
              'Bird Farm Realtime Notifications', // name
              importance: Importance.max,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
            ),
          ),
        );
      }
    });

    // 5. Otomatis kirim token terbaru ke server Laravel
    String? fcmToken = await _fcm.getToken();
    if (fcmToken != null) {
      await _uploadToken(fcmToken);
    }

    // Refresh token listener jika token FCM berubah
    _fcm.onTokenRefresh.listen((newToken) async {
      await _uploadToken(newToken);
    });
  }

  Future<void> _uploadToken(String token) async {
    try {
      await _apiService.put('/profile/fcm-token', data: {'fcm_token': token});
      print("FCM Token successfully updated on Laravel Server: $token");
    } catch (e) {
      print("Failed to upload FCM Token: $e");
    }
  }
}
```

---

### D. UI Form Input Produksi Telur
Buat file `lib/features/production/presentation/add_production_page.dart`. Halaman input produksi telur yang bersih, intuitif, dan responsif untuk Karyawan peternakan di lapangan.

```dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/network/api_service.dart';

class AddProductionPage extends StatefulWidget {
  const AddProductionPage({super.key});

  @override
  State<AddProductionPage> createState() => _AddProductionPageState();
}

class _AddProductionPageState extends State<AddProductionPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  
  int? _selectedCageId;
  final TextEditingController _eggCountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;

  // Dummy list kandang, realita bisa di-load dari GET /api/cages
  final List<Map<String, dynamic>> _cages = [
    {'id': 1, 'name': 'Kandang A1'},
    {'id': 2, 'name': 'Kandang A2'},
    {'id': 3, 'name': 'Kandang B1'},
  ];

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final response = await _apiService.post('/production-records', data: {
        'cage_id': _selectedCageId,
        'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
        'egg_count': int.parse(_eggCountController.text),
        'notes': _notesController.text,
      });

      if (response.data['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.data['message']),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Kembali ke dashboard dengan signal reload
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gagal menyimpan data produksi telur!"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Input Produksi Telur"),
        backgroundColor: Colors.amber[800],
      ),
      body: _isSubmitting
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Dropdown Pilih Kandang
                    DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: "Pilih Kandang",
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedCageId,
                      items: _cages.map((cage) {
                        return DropdownMenuItem<int>(
                          value: cage['id'],
                          child: Text(cage['name']),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedCageId = val),
                      validator: (val) => val == null ? "Kandang wajib dipilih" : null,
                    ),
                    const SizedBox(height: 16),

                    // Date Picker Input
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2025),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() => _selectedDate = picked);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: "Tanggal Produksi",
                          border: OutlineInputBorder(),
                        ),
                        child: Text(DateFormat('dd MMMM yyyy').format(_selectedDate)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Input Jumlah Telur
                    TextFormField(
                      controller: _eggCountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Jumlah Telur (Butir)",
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return "Jumlah telur wajib diisi";
                        if (int.tryParse(val) == null) return "Harus berupa angka";
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Input Catatan Tambahan
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Catatan Tambahan (Opsional)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Tombol Submit
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber[800],
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _submitData,
                      child: const Text(
                        "SIMPAN DATA PRODUKSI",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    )
                  ],
                ),
              ),
            ),
    );
  }
}
```

---

## KESIMPULAN & LANGKAH SELANJUTNYA
Dengan memadukan arsitektur **Clean Layered** di Flutter, integrasi **Dio Interceptors** untuk token Laravel Sanctum, dan **Firebase Cloud Messaging** untuk push notification secara instan, Anda dapat meluncurkan aplikasi mobile Bird Farm MIS yang sangat responsif, andal, dan *realtime*.

1. **Backend Integration**: Jalankan database migrations dan pastikan endpoint baru (seperti `/api/admin/dashboard` dan `/api/production-records`) sudah terdaftar dan mengembalikan response JSON yang cocok.
2. **Flutter Initialization**: Gunakan VS Code untuk memicu generate code Firebase, install packages, lalu mulailah merakit folder-folder sesuai panduan di atas.
3. **Live Testing**: Hubungkan device fisik/emulator ke jaringan Wi-Fi yang sama dengan komputer server backend untuk pengetesan API lokal.
