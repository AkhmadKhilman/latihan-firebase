# Flutter Firebase Authentication, Push Notification (FCM) & REST API Integration

Repositori ini berisi implementasi aplikasi Flutter yang mengintegrasikan **Firebase Authentication**, **Firebase Cloud Messaging (FCM)**, dan **REST API Backend (`notification_api`)**.

Aplikasi ini mendemonstrasikan alur autentikasi pengguna (Login & Logout), manajemen _state_ sesi secara _real-time_, sinkronisasi profil pengguna & registrasi perangkat (_device_) secara otomatis ke database MySQL via REST API menggunakan **Firebase ID Token (Bearer Token)**, Kotak Masuk (_Inbox_) notifikasi dengan status baca (_read receipts_), serta penerimaan _push notification_ pada berbagai kondisi siklus hidup aplikasi (_Foreground_, _Background_, dan _Terminated_).

---

## 📥 Download APK

Jika kamu hanya ingin mencoba aplikasinya tanpa harus melakukan _compile_ kode sumbernya, kamu bisa langsung mengunduh file APK yang sudah jadi melalui halaman **Releases**.

👉 [**Klik di sini untuk mengunduh APK terbaru**](https://github.com/AkhmadKhilman/latihan-firebase/releases/download/v.1.0.0/Dashboard.User.for.Notification.apk) _(Sesuaikan tautan ini dengan rilis terbaru, atau klik menu "Releases" di sebelah kanan halaman GitHub ini)_.

---

## 🔑 Data Login

Untuk masuk ke dalam aplikasi, silakan gunakan akun percobaan berikut (atau akun lain yang terdaftar di Firebase Authentication):

- **Email:** `usertesting@example.com`
- **Password:** `user123`

---

## ✨ Fitur Utama

### 🔐 Autentikasi & Manajemen Pengguna (Terintegrasi Backend)

- **Manajemen Sesi Otomatis (_Reactive Routing_):** Menggunakan `StreamBuilder` untuk mendengarkan perubahan status autentikasi (`authStateChanges`) dengan `ValueKey(uid)` agar _state_ terisolasi saat berganti akun.
- **Auto-Registrasi User & Device ke Backend:** Saat berhasil login di aplikasi, Flutter secara otomatis memanggil `POST /api/me/login` dan `POST /api/me/devices` dengan melampirkan **Firebase ID Token** (`Authorization: Bearer <token>`). Data profil dan FCM Token HP pengguna langsung tercatat di database MySQL dan tampil di Web Admin.
- **Dashboard & Manajemen Profil (`DashboardScreen` & `ProfileScreen`):** Menampilkan data profil dari database (Nama, Email, NIM, Program Studi, Angkatan, No. HP, Role) serta fitur ubah profil (`PUT /api/me`) dengan validasi dua lapis (validasi lokal di Flutter & validasi server dengan penanganan `fieldErrors`).
- **Auto-Unregister Device saat Logout:** Saat pengguna menekan tombol Logout, aplikasi memanggil `DELETE /api/me/devices/<fcm_token>` sebelum `signOut()` agar perangkat tersebut tidak lagi menerima notifikasi milik akun sebelumnya.

### 🔔 Push Notification (FCM) & Kotak Masuk (_Inbox_)

- **Manajemen & Pembaruan FCM Token Otomatis:** Mengambil alamat unik perangkat (`getToken()`) secara otomatis, mendengarkan pembaruan token melalui `onTokenRefresh` untuk langsung disinkronkan ke backend, serta menyediakan kartu **Info Teknis: FCM Token** di Dashboard untuk keperluan pengujian manual.
- **Kotak Masuk Notifikasi (`InboxScreen`):**
  - Mengambil riwayat notifikasi pengguna dari server (`GET /api/me/notifications`).
  - Dilengkapi fitur _Pull-to-Refresh_, filter **"Belum dibaca saja"** (`?unread=1`), badge penghitung notifikasi belum dibaca di AppBar Dashboard, dan aksi **"Tandai semua dibaca"** (`PATCH /api/me/notifications/read-all`).
- **Penanganan Notifikasi 3 Kondisi Aplikasi:**
  - **Foreground (Aplikasi Dibuka):** Menggunakan `flutter_local_notifications` untuk memunculkan _heads-up notification_ (pop-up) sekaligus memperbarui _badge_ Kotak Masuk secara _real-time_ via `StreamController`.
  - **Background (Aplikasi di Latar Belakang):** Ditangani otomatis oleh sistem Android melalui _notification channel_ `high_importance_channel`.
  - **Terminated (Aplikasi Tertutup):** Tetap mampu menerima notifikasi dari sistem meskipun aplikasi telah ditutup (_swiped_ dari _Recent Apps_).
- **Halaman Detail & Read Receipt (`NotificationDetailScreen`):** Ketika notifikasi di-klik (baik dari _push notification_ maupun dari Kotak Masuk), aplikasi membuka halaman detail yang menampilkan `title`, `body`, serta seluruh _data payload_, sekaligus mengirim laporan `PATCH /api/me/notifications/<id>/read` ke backend agar status **"Dibaca"** langsung ter-update di Web Admin.
- **Topic Subscription:** Perangkat otomatis berlangganan (_subscribe_) ke topik `kelas` untuk mendukung pengiriman pesan massal (_broadcast_).

---

## 🏗️ Arsitektur & Alur Sistem

Aplikasi menerapkan arsitektur berlapis (**Screen (UI) → ApiService → http → Backend API**) sehingga komponen antarmuka terpisah dari logika jaringan dan pemrosesan JSON.

```text
┌───────────────────┐   HTTP + JSON (Bearer)   ┌────────────────────────┐      ┌─────────┐
│  Aplikasi Flutter │ ───────────────────────► │  notification_api      │ ───► │  MySQL  │
│  (login_firebase) │ ◄─────────────────────── │  (Flask)  /api/me/...  │ ◄─── │         │
└───────────────────┘                          │                        │      └─────────┘
         ▲                                     │  Web Admin  /api/...   │
         │ Push Notification                   └───────────┬────────────┘
         │                                                 │ POST messages:send
         │                                     ┌───────────▼────────────┐
         └──────────────────────────────────── │ Firebase Cloud Messaging│
                                               └────────────────────────┘
```

---

## 🛠️ Teknologi yang Digunakan

- **Framework & Bahasa:** [Flutter](https://flutter.dev/) & Dart
- **Backend & Database:**
  - **REST API & Web Admin (`notification_api`):** Python Flask + MySQL (Autentikasi ganda: `Bearer <Firebase ID Token>` untuk aplikasi mobile & `X-API-Key` untuk Web Admin)
  - **BaaS:** [Firebase Authentication](https://firebase.google.com/docs/auth) & [Firebase Cloud Messaging (FCM HTTP v1 API)](https://firebase.google.com/docs/cloud-messaging)
- **Packages Utama:**
  - `firebase_core` (Inisialisasi Firebase)
  - `firebase_auth` (Autentikasi & pengambilan JWT Firebase ID Token)
  - `firebase_messaging` (Menerima pesan FCM, mengambil & memperbarui token, serta mendeteksi klik notifikasi)
  - `flutter_local_notifications` (Menampilkan notifikasi lokal saat aplikasi _foreground_)
  - `http` (Komunikasi REST API `GET`, `POST`, `PUT`, `PATCH`, `DELETE`)

---

## 📸 Pratinjau Layar & Bukti Pengujian (Screenshots)

### 1. Antarmuka Utama Aplikasi

|       Halaman Login        |   Halaman Dashboard & FCM Token    |
| :------------------------: | :--------------------------------: |
| ![Login](assets/login.png) | ![Dashboard](assets/dashboard.png) |

### 2. Hasil Pengujian Penerimaan Notifikasi (3 Skenario)

|            1. Aplikasi Dibuka (_Foreground_)            |         2. Aplikasi Latar Belakang (_Background_)          |                3. Aplikasi Tertutup (_Terminated_)                |
| :-----------------------------------------------------: | :--------------------------------------------------------: | :---------------------------------------------------------------: |
|       ![Foreground](assets/notif_foreground.png)        |        ![Background](assets/notif_background.jpeg)         |            ![Terminated](assets/notif_terminated.jpeg)            |
| _Pop-up notifikasi muncul saat aplikasi aktif di layar_ | _Notifikasi masuk di status bar saat aplikasi di-minimize_ | _Notifikasi tetap masuk meski aplikasi di-swipe dari Recent Apps_ |

### 3. Integrasi Web Admin: Auto-Registrasi User & Device

Pengguna yang menginstal aplikasi dan melakukan login pada perangkat masing-masing akan otomatis terdaftar ke dalam sistem tanpa input manual di server. Data profil pengguna (`POST /api/me/login`) dan token perangkat (`POST /api/me/devices`) langsung tersinkronisasi ke Web Admin:

|                   Data User Terdaftar Otomatis                   |                      Data Device Terdaftar Otomatis                      |
| :--------------------------------------------------------------: | :----------------------------------------------------------------------: |
|                ![Data User](assets/web_users.png)                |                  ![Data Device](assets/web_devices.png)                  |
| _8 pengguna (termasuk 7 perangkat penguji) tercatat di database_ | _Setiap perangkat Android & FCM Token-nya terdaftar otomatis saat login_ |

### 4. Pengujian Pengiriman Pesan ke 7 Perangkat Pengguna & Pembaruan Riwayat

Pengujian pengiriman pesan dilakukan dari Web Admin menuju masing-masing perangkat pengguna yang telah terdaftar. Seluruh pesan berhasil terkirim dan dikonfirmasi dengan tangkapan layar (_screenshot_) dari 7 perangkat pengguna yang berbeda, serta status pembacaan (`Dibaca 1 / 1`) terbarui secara otomatis di halaman **Riwayat Notifikasi**:

|    Respon Pengguna 1 (Deny Dermawan)    | Respon Pengguna 2 (Chaerul Azriel Ardiansyah) |   Respon Pengguna 3 (Rafly Kurniawan)    | Respon Pengguna 4 (Raihan Nauval Aldrian) |
| :-------------------------------------: | :-------------------------------------------: | :--------------------------------------: | :---------------------------------------: |
|   ![User 1](assets/bukti_user_1.jpeg)   |      ![User 2](assets/bukti_user_2.jpeg)      |   ![User 3](assets/bukti_user_3.jpeg)    |    ![User 4](assets/bukti_user_4.jpeg)    |
| _Notifikasi masuk di HP Deny (`07:53`)_ |   _Notifikasi masuk di HP Azriel (`21:23`)_   | _Notifikasi masuk di HP Rafly (`20:38`)_ | _Notifikasi masuk di HP Raihan (`20:27`)_ |

|    Respon Pengguna 5 (M. Ilham Muttaqiem)    | Respon Pengguna 6 (Rinda Danar Madanti)  | Respon Pengguna 7 (Ilham Budi Handika)  |          Pembaruan Riwayat di Web Admin          |
| :------------------------------------------: | :--------------------------------------: | :-------------------------------------: | :----------------------------------------------: |
|     ![User 5](assets/bukti_user_5.jpeg)      |   ![User 6](assets/bukti_user_6.jpeg)    |   ![User 7](assets/bukti_user_7.jpeg)   |      ![Riwayat Web](assets/web_history.png)      |
| _Notifikasi masuk di HP Muttaqiem (`20:20`)_ | _Notifikasi masuk di HP Rinda (`20:19`)_ | _Notifikasi masuk di HP Budi (`21:45`)_ | _Status `1 ok` & indikator `Dibaca 1 / 1` aktif_ |

---

## 🚀 Cara Instalasi dan Penggunaan (Untuk Developer)

Ikuti langkah-langkah berikut untuk menjalankan proyek ini di komputer lokal kamu.

### 1. Persyaratan Sistem

- Flutter SDK telah terinstal dan terkonfigurasi.
- Backend `notification_api` (Flask + MySQL) sudah berjalan (lokal maupun via _tunneling_ seperti ngrok).
- Android SDK Platform 37 & minimal Android API Level 24 (`minSdk = 24`).
- Perangkat Android fisik atau Emulator dengan **Google Play Services**.
- [Firebase CLI](https://firebase.google.com/docs/cli) dan [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup).

### 2. Kloning Repositori & Unduh Dependencies

```bash
git clone https://github.com/AkhmadKhilman/latihan-firebase.git
cd latihan-firebase
flutter pub get
```

### 3. Konfigurasi Firebase & Cloud Messaging

1. Buat atau hubungkan project di [Firebase Console](https://console.firebase.google.com/) menggunakan perintah:
   ```bash
   flutterfire configure
   ```
2. Masuk ke **Authentication** > **Sign-in method**, lalu aktifkan **Email/Password** dan buat akun uji coba di tab **Users**.
3. Masuk ke **Project Settings** > tab **Cloud Messaging**, pastikan **Firebase Cloud Messaging API (V1)** berstatus **Enabled**.

### 4. Konfigurasi Android Native (`AndroidManifest.xml`)

Pastikan izin internet dan _cleartext traffic_ (untuk pengembangan HTTP lokal) sudah dikonfigurasi pada `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.INTERNET"/>

<application
    ...
    android:usesCleartextTraffic="true">
```

### 5. Konfigurasi Base URL API & Jalankan Aplikasi

Alamat backend diatur di `lib/api/api_config.dart` dan dapat diubah langsung saat menjalankan perintah `flutter run` menggunakan `--dart-define`:

```bash
# 1. Menjalankan di Emulator Android (10.0.2.2 mengarah ke localhost laptop)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api

# 2. Menjalankan di HP Fisik (gunakan IP WiFi laptop atau URL ngrok)
flutter run --dart-define=API_BASE_URL=https://posing-populate-senior.ngrok-free.dev/api
```

### 6. Menjalankan Unit Test Model

Untuk menguji proses _parsing_ JSON (`UserProfile.fromJson` dan `AppNotification.fromJson`) tanpa memerlukan koneksi server:

```bash
flutter test
```

---

## 🧪 Ringkasan Endpoint API yang Digunakan

Setiap permintaan dari aplikasi Flutter wajib menyertakan header `Authorization: Bearer <Firebase_ID_Token>`:

| Method   | Endpoint                          | Fungsi                                                             | Dipanggil Dari                      |
| :------- | :-------------------------------- | :----------------------------------------------------------------- | :---------------------------------- |
| `POST`   | `/api/me/login`                   | Mendaftarkan / memperbarui data user di MySQL saat login           | `DashboardScreen`                   |
| `GET`    | `/api/me`                         | Mengambil data profil user yang sedang aktif                       | `ApiService`                        |
| `PUT`    | `/api/me`                         | Memperbarui data profil (Nama, NIM, Prodi, Angkatan, No. HP)       | `ProfileScreen`                     |
| `POST`   | `/api/me/devices`                 | Mendaftarkan atau memperbarui FCM Token perangkat                  | `DashboardScreen`, `onTokenRefresh` |
| `DELETE` | `/api/me/devices/<token>`         | Menghapus token perangkat dari user saat proses logout             | `DashboardScreen` (Logout)          |
| `GET`    | `/api/me/notifications`           | Mengambil daftar notifikasi Kotak Masuk (`?unread=1` untuk filter) | `InboxScreen`, `DashboardScreen`    |
| `PATCH`  | `/api/me/notifications/<id>/read` | Menandai satu notifikasi sebagai sudah dibaca                      | `NotificationDetailScreen`          |
| `PATCH`  | `/api/me/notifications/read-all`  | Menandai seluruh notifikasi di Kotak Masuk sebagai sudah dibaca    | `InboxScreen`                       |

---

## 📂 Struktur Kode

```text
lib/
├── api/
│   ├── api_config.dart              # Konfigurasi Base URL (--dart-define) & timeout request
│   └── api_service.dart             # HTTP client terpusat, injeksi Bearer token, & penanganan ApiException
├── models/
│   ├── user_profile.dart            # Model data profil pengguna (fromJson)
│   └── app_notification.dart        # Model data notifikasi Kotak Masuk & pagination
├── screens/
│   ├── dashboard_screen.dart        # Halaman utama: sinkronisasi login/device, ringkasan profil, & badge notif
│   ├── profile_screen.dart          # Form edit profil dengan validasi lokal & server (fieldErrors)
│   └── inbox_screen.dart            # Daftar Kotak Masuk, filter belum dibaca, pull-to-refresh, & read-all
├── main.dart                        # Entry point, inisialisasi Firebase, & AuthWrapper dengan ValueKey(uid)
├── firebase_options.dart            # Konfigurasi proyek Firebase (hasil FlutterFire CLI)
├── notification_service.dart        # Service inti FCM: izin, token, topic, stream foreground, & token refresh
├── notification_detail_screen.dart  # Halaman detail notifikasi & pelaporan otomatis status dibaca (markAsRead)
└── fcm_token_card.dart              # Widget kartu di Dashboard untuk melihat dan menyalin FCM Token
test/
└── widget_test.dart                 # Unit test untuk parsing JSON model UserProfile & AppNotification
```

---

## 📝 Catatan Penting

- **Pengujian Kondisi _Terminated_:** Jangan menutup aplikasi menggunakan tombol **Stop (■)** di IDE atau melakukan **Force Stop** di pengaturan HP karena sistem Android akan memblokir pesan FCM hingga aplikasi dibuka kembali secara manual. Tutup aplikasi hanya dengan cara **menggeser (_swipe_) dari _Recent Apps_**.
- **Perbedaan Autentikasi:** Aplikasi Flutter menggunakan **Firebase ID Token (`Bearer`)** yang unik per pengguna dan otomatis diperbarui setiap 1 jam oleh `getIdToken()`, sedangkan Web Admin menggunakan **`X-API-Key`**.
- **Keamanan Produksi:** Atribut `android:usesCleartextTraffic="true"` hanya digunakan untuk pengujian HTTP lokal selama masa pengembangan. Gunakan protokol `HTTPS` saat aplikasi dirilis ke lingkungan produksi.

---

Dibuat dengan ❤️ menggunakan Flutter, Firebase, dan Flask REST API.
