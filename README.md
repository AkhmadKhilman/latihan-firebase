# Flutter Firebase Authentication & Push Notification (FCM)

Repositori ini berisi implementasi aplikasi Flutter yang mengintegrasikan **Firebase Authentication** dan **Firebase Cloud Messaging (FCM)**. Aplikasi ini mendemonstrasikan alur autentikasi pengguna (Login & Logout), manajemen _state_ sesi secara _real-time_, tampilan metadata pengguna, serta penerimaan _push notification_ (baik secara personal via FCM Token maupun _broadcast_ via Topic) pada berbagai kondisi siklus hidup aplikasi (_Foreground_, _Background_, dan _Terminated_).

## 📥 Download APK

Jika kamu hanya ingin mencoba aplikasinya tanpa harus melakukan _compile_ kode sumbernya, kamu bisa langsung mengunduh file APK yang sudah jadi melalui halaman **Releases**.

👉 [**Klik di sini untuk mengunduh APK terbaru**](https://github.com/AkhmadKhilman/latihan-firebase/releases/download/v.1.0.0/Dashboard.Khilman.-.Notification.apk) _(Sesuaikan tautan ini nanti, atau arahkan user untuk klik menu "Releases" di sebelah kanan halaman GitHub ini)_.

## 🔑 Data Login

Untuk masuk ke dalam aplikasi, silakan gunakan akun percobaan berikut:

- **Email:** `khilman3570@gmail.com`
- **Password:** `admin123`

## ✨ Fitur Utama

### 🔐 Autentikasi & Manajemen Pengguna

- **Manajemen Sesi Otomatis (Reactive Routing):** Menggunakan `StreamBuilder` untuk mendengarkan perubahan status autentikasi (`authStateChanges`). Mengarahkan pengguna secara otomatis ke _Dashboard_ jika sesi aktif, atau ke halaman _Login_ jika belum masuk.
- **Validasi Form & Error Handling:** Pengecekan input secara langsung pada sisi klien serta penanganan _exception_ spesifik dari Firebase (seperti `too-many-requests` dan `user-disabled`) melalui `SnackBar`.
- **Dashboard Pengguna (Profile):** Menampilkan informasi pengguna dari Firebase meliputi Foto Profil, UUID, _Display Name_, Email, Status Verifikasi, dan Waktu Terakhir Login.
- **Fungsi Logout:** Mengakhiri sesi pengguna dengan aman dan kembali ke layar Login.

### 🔔 Push Notification (Firebase Cloud Messaging)

- **Manajemen FCM Token:** Mengambil alamat unik perangkat (`getToken()`) secara otomatis, menampilkannya di halaman Dashboard (`FcmTokenCard`), serta dilengkapi tombol salin (_Copy to Clipboard_) untuk dikirimkan atau digunakan pada server backend.
- **Penanganan Notifikasi 3 Kondisi Aplikasi:**
  - **Foreground (Aplikasi Dibuka):** Menggunakan `flutter_local_notifications` untuk memunculkan _heads-up notification_ (pop-up) karena Android tidak menampilkannya secara otomatis saat aplikasi aktif di layar.
  - **Background (Aplikasi di Latar Belakang):** Ditangani secara otomatis oleh sistem Android melalui _notification channel_ khusus (`high_importance_channel`).
  - **Terminated (Aplikasi Tertutup):** Tetap mampu menerima notifikasi dari sistem meskipun aplikasi telah ditutup (_swiped_ dari _Recent Apps_).
- **Navigasi Halaman Detail (`NotificationDetailScreen`):** Ketika notifikasi di-klik pada kondisi apa pun, aplikasi akan terbuka dan langsung mengarahkan pengguna ke halaman detail yang menampilkan judul (`title`), isi pesan (`body`), serta seluruh muatan data tambahan (_data payload_).
- **Topic Subscription:** Perangkat otomatis berlangganan (_subscribe_) ke topik `kelas` untuk mendukung pengiriman pesan massal (_broadcast_) sekaligus dari backend.

## 🛠️ Teknologi yang Digunakan

- **Framework:** [Flutter](https://flutter.dev/)
- **Bahasa Pemrograman:** Dart
- **Backend/BaaS:**
  - [Firebase Authentication](https://firebase.google.com/docs/auth)
  - [Firebase Cloud Messaging (FCM HTTP v1 API)](https://firebase.google.com/docs/cloud-messaging)
  - **Server Backend Terpasang:** Pengirim _push notification_ ke FCM HTTP v1 API menggunakan _endpoint_ `POST /messages:send`
- **Packages:**
  - `firebase_core` (Inisialisasi Firebase)
  - `firebase_auth` (Layanan Autentikasi)
  - `firebase_messaging` (Menerima pesan FCM, mengambil token, & mendeteksi klik notifikasi)
  - `flutter_local_notifications` (Menampilkan notifikasi lokal saat aplikasi _foreground_)

## 📸 Pratinjau Layar (Screenshots)

### 1. Antarmuka Utama Aplikasi

|                 Halaman Login                 |             Halaman Dashboard & FCM Token             |
| :-------------------------------------------: | :---------------------------------------------------: |
| `![Login](latihan-firebase/assets/login.png)` | `![Dashboard](latihan-firebase/assets/dashboard.png)` |

### 2. Hasil Pengujian Penerimaan Notifikasi (3 Skenario)

_(Ganti path gambar di bawah ini dengan file tangkap layar hasil pengujian kamu)_

|            1. Aplikasi Dibuka (_Foreground_)            |         2. Aplikasi Latar Belakang (_Background_)          |                3. Aplikasi Tertutup (_Terminated_)                |
| :-----------------------------------------------------: | :--------------------------------------------------------: | :---------------------------------------------------------------: |
|      `![Foreground](assets/notif_foreground.png)`       |       `![Background](assets/notif_background.jpeg)`        |           `![Terminated](assets/notif_terminated.jpeg)`           |
| _Pop-up notifikasi muncul saat aplikasi aktif di layar_ | _Notifikasi masuk di status bar saat aplikasi di-minimize_ | _Notifikasi tetap masuk meski aplikasi di-swipe dari Recent Apps_ |

## 🚀 Cara Instalasi dan Penggunaan (Untuk Developer)

Ikuti langkah-langkah berikut untuk menjalankan project ini di komputer lokal kamu.

### 1. Persyaratan Sistem

- Flutter SDK telah terinstal dan terkonfigurasi.
- Android SDK Platform 37 (dibutuhkan oleh `flutter_local_notifications` versi terbaru) & minimal Android API Level 24 (`minSdk = 24`).
- Perangkat Android fisik atau Emulator dengan **Google Play Services**.
- [Firebase CLI](https://firebase.google.com/docs/cli) dan [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup).

### 2. Kloning Repositori & Unduh Dependencies

```bash
git clone https://github.com/AkhmadKhilman/latihan-firebase.git
cd nama-repo-kamu
flutter pub get
```

### 3. Konfigurasi Firebase & Cloud Messaging

1. Buat atau hubungkan project di [Firebase Console](https://console.firebase.google.com/) menggunakan perintah:
   ```bash
   flutterfire configure
   ```
2. Masuk ke **Authentication** > **Sign-in method**, lalu aktifkan **Email/Password** dan buat akun uji coba di tab **Users**.
3. Masuk ke **Project Settings** > tab **Cloud Messaging**, pastikan **Firebase Cloud Messaging API (V1)** berstatus **Enabled** (jika belum, aktifkan melalui Google Cloud Console).

### 4. Konfigurasi Android Native

Pastikan konfigurasi berikut sudah sesuai di dalam folder `android/`:

- **`android/app/build.gradle.kts`**: Mengaktifkan `isCoreLibraryDesugaringEnabled = true`, menetapkan `compileSdk = 37`, dan menambahkan dependensi `desugar_jdk_libs`.
- **`android/app/src/main/AndroidManifest.xml`**: Menambahkan izin `<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>` (untuk Android 13+) serta `<meta-data>` default channel dengan nilai `high_importance_channel`.

### 5. Jalankan Aplikasi

```bash
flutter clean
flutter pub get
flutter run
```

Saat aplikasi pertama kali terbuka, pilih **Allow** pada dialog izin notifikasi, lalu login untuk melihat **FCM Token** kamu di halaman Dashboard.

## 🧪 Cara Menguji Push Notification via Backend

Pengujian pengiriman pesan dilakukan melalui **backend yang sudah terpasang** (atau dapat diverifikasi cepat via Firebase Console _Send test message_), yang berkomunikasi dengan **FCM HTTP v1 API** menggunakan OAuth 2.0 Bearer Access Token:

### 1. Alur Kerja Pengiriman Notifikasi

1. Aplikasi mengambil alamat unik perangkat melalui `FirebaseMessaging.instance.getToken()` (tercetak di _Debug Console_ dengan awalan `[FCM] TOKEN:` dan tampil pada kartu **FCM Token** di halaman Dashboard).
2. Backend yang sudah terpasang mengirim permintaan `POST` ke FCM HTTP v1 API (`https://fcm.googleapis.com/v1/projects/<PROJECT_ID>/messages:send`) dengan menyertakan `channel_id: "high_importance_channel"` dan `priority: "high"`.
3. Contoh struktur _payload_ gabungan (`notification` + `data`) yang dikirimkan oleh backend:
   - **Target Satu Perangkat (Token):**
     ```json
     {
       "message": {
         "token": "<FCM_TOKEN_PERANGKAT>",
         "notification": {
           "title": "Halo Mahasiswa",
           "body": "Ini notifikasi dari Backend"
         },
         "data": {
           "kategori": "pengumuman",
           "id_pesan": "001",
           "isi_lengkap": "Kuliah besok dimulai jam 19.00 di Lab 3"
         },
         "android": {
           "priority": "high",
           "notification": {
             "channel_id": "high_importance_channel"
           }
         }
       }
     }
     ```
   - **Target Banyak Perangkat (Topic `kelas`):** Mengganti field `"token"` menjadi `"topic": "kelas"`.

### 2. Pengujian 3 Kondisi Aplikasi

| Skenario                                      | Langkah Pengujian                                                                                          | Hasil yang Diharapkan                                                                                                                                         |
| :-------------------------------------------- | :--------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **A. Foreground**<br>_(Aplikasi Dibuka)_      | Biarkan aplikasi terbuka di layar Dashboard, lalu picu pengiriman notifikasi dari backend.                 | Notifikasi pop-up (_heads-up_) muncul via `flutter_local_notifications`. Saat di-klik, membuka `NotificationDetailScreen` berisi `title`, `body`, dan `data`. |
| **B. Background**<br>_(Aplikasi Di-minimize)_ | Tekan tombol **Home** (aplikasi berada di _Recent Apps_), lalu kirim notifikasi dari backend.              | Notifikasi muncul otomatis di _status bar_ Android. Saat di-klik, aplikasi kembali ke depan dan membuka `NotificationDetailScreen`.                           |
| **C. Terminated**<br>_(Aplikasi Tertutup)_    | Buka _Recent Apps_ lalu **swipe/geser** aplikasi untuk menutupnya, kemudian kirim notifikasi dari backend. | Notifikasi tetap masuk di _status bar_. Saat di-klik, aplikasi terbuka dari awal dan langsung menampilkan `NotificationDetailScreen`.                         |

## 📂 Struktur Kode

```text
lib/
├── main.dart                        # Entry point, inisialisasi Firebase, registrasi background handler, & UI Auth/Dashboard
├── firebase_options.dart            # Konfigurasi proyek Firebase (dihasilkan oleh FlutterFire CLI)
├── notification_service.dart        # Service inti FCM: izin, token, topic, listener 3 kondisi, & local notification
├── notification_detail_screen.dart  # Halaman UI untuk menampilkan title, body, dan data payload saat notifikasi di-klik
└── fcm_token_card.dart              # Widget kartu di Dashboard untuk menampilkan dan menyalin FCM Token
```

## 📝 Catatan Penting

- **Pengujian Kondisi _Terminated_:** Jangan menutup aplikasi menggunakan tombol **Stop (■)** di IDE (VS Code/Android Studio) atau melakukan **Force Stop** di pengaturan HP. Android memperlakukan aplikasi yang di-_force stop_ sebagai aplikasi mati paksa sehingga sistem tidak akan meneruskan pesan FCM hingga aplikasi dibuka kembali secara manual. Tutup aplikasi hanya dengan cara **menggeser (_swipe_) dari _Recent Apps_**.
- **Konfigurasi Channel Android:** Nama `high_importance_channel` harus konsisten antara `AndroidManifest.xml`, `NotificationService`, dan _payload_ dari backend agar notifikasi muncul sebagai _pop-up_ (_Importance.max_).
- **Foto Profil Pengguna:** Pastikan akun percobaan di Firebase memiliki URL foto profil yang valid agar `NetworkImage` tidak mengalami _Null Pointer Error_.

---

Dibuat dengan ❤️ menggunakan Flutter.
