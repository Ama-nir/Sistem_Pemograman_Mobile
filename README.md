# Qian — Aplikasi Catatan Utang Warung

**Qian** (欠, bahasa Mandarin: *berutang*) adalah aplikasi Android untuk pemilik warung
yang ingin mencatat utang pelanggan dengan rapi: siapa yang berutang, berapa jumlahnya,
kapan jatuh temponya, dan apakah sudah lunas. Aplikasi ini juga memberi notifikasi saat
utang jatuh tempo.

Dibuat untuk **Tugas Akhir Pemrograman Mobile** dengan tema *Utilitas dan UMKM*.

---

## Download APK

Download link APK:

> Satu APK untuk semua perangkat: HP Android (ARM 32/64-bit) dan emulator (x86_64).
> Minimal Android 6.0 (API 23).

---

## Anggota Kelompok

| Nama | NIM | Bagian yang dikerjakan |
|---|---|---|
| Syahrial Ahmad Yusuf | 3337240008 | Bagian Logika |
| Muhamad Haikal Syaifullah | 3337240033 | Bagian penampilan mostly view |
| Nama 3 | NIM 3 | Contoh: Detail, Lunaskan, notifikasi |

---

## Latar Belakang dan Pengguna

Banyak warung masih mencatat utang pelanggan di buku tulis. Catatan mudah hilang, sulit
dicari, dan pemilik sering lupa kapan pelanggan harus membayar.

**Pengguna sasaran:** pemilik warung kelontong atau usaha kecil yang memberi utang ke pelanggan.

---

## Fitur

- **Login dan Register** dengan email dan password; sesi tetap tersimpan setelah aplikasi ditutup.
- **Daftar pelanggan** lengkap dengan jumlah utang dan status berwarna:
  - **Lunas**: utang sudah Rp 0
  - **Aktif**: belum lunas, belum lewat tenggat
  - **Terlambat**: belum lunas dan sudah lewat tenggat
- **Tambah pelanggan**: nama, nomor HP, jumlah utang, tanggal masuk, dan tanggal tenggat.
- **Detail pelanggan**: semua info, keterangan sisa hari ("Jatuh tempo 3 hari lagi"), dan catatan tambahan.
- **Edit pelanggan**: ubah nomor HP, jumlah utang, tanggal, dan catatan (misalnya cicilan).
- **Lunaskan / Batalkan lunas**: satu tombol untuk menandai lunas (utang jadi Rp 0); bisa dibatalkan dan jumlah lama kembali.
- **Hapus pelanggan** dengan konfirmasi.
- **Notifikasi jatuh tempo** jam 08.00 di tanggal tenggat.
- **Bisa dibuka offline**: data tersimpan juga di HP (SQLite).
- **Validasi form** dan tampilan **loading, kosong, dan gagal**.

---

## Teknologi

| Kebutuhan | Yang dipakai |
|---|---|
| Framework | Flutter (Dart) |
| State management, routing, dependency injection | GetX (`get`) |
| Autentikasi | Firebase Authentication (`firebase_auth`) |
| Database online | Cloud Firestore (`cloud_firestore`) |
| Database lokal (offline) | SQLite (`sqflite`, `path`) |
| Notifikasi | `flutter_local_notifications`, `timezone` |
| Font | Lora (`google_fonts`) |

---

## Pemenuhan Syarat Teknis

| Syarat | Implementasi |
|---|---|
| Flutter dan APK rilis | Build dengan `flutter build apk --release` |
| GetX (controller, binding, route) | Folder `controllers/`, `bindings/`, `routes/` |
| CRUD lengkap ke Firestore | Tambah, lihat, edit, hapus pelanggan |
| Penyimpanan lokal (offline) | SQLite sebagai cache, data tetap tampil tanpa internet |
| Autentikasi dengan sesi tersimpan | Firebase Auth; pengguna yang sudah login langsung masuk ke daftar pelanggan |
| Fitur perangkat | Notifikasi lokal jatuh tempo |
| Minimal 5 halaman | Login, Register, Daftar Pelanggan, Tambah, Edit, Detail |
| Validasi form | Email, password, nama, nomor HP, jumlah utang, tanggal |
| Penanganan error | Tampilan loading, kosong, dan gagal (dengan tombol "Coba lagi") |
| Struktur folder terpisah | `models/`, `controllers/`, `views/`, `services/` |

---

## Struktur Folder

```
lib/
├── main.dart                     # Titik awal aplikasi, mendaftarkan service
├── firebase_options.dart         # Konfigurasi Firebase (dibuat oleh FlutterFire)
└── app/data/
    ├── bindings/                 # Menghubungkan controller ke halaman
    ├── controllers/              # Logika setiap halaman
    ├── models/                   # Model data Pelanggan
    ├── routes/                   # Daftar halaman dan nama rute
    ├── services/                 # Auth, Firestore, SQLite, Notifikasi
    ├── utils/                    # Tema, format angka/tanggal, validasi, pesan
    ├── views/                    # Tampilan halaman
    └── widgets/                  # Komponen tampilan yang dipakai ulang
```

**Alur arsitektur:**

```
View  →  Controller  →  Service  →  Firebase / SQLite
(tampilan)  (logika)     (akses data)
```

View hanya menampilkan data dan meneruskan aksi pengguna ke controller.
Semua logika ada di controller, model, dan service.

---

## Skema Data

### Cloud Firestore

Path: `users/{uid}/pelanggan/{idPelanggan}`

| Field | Tipe | Keterangan |
|---|---|---|
| `nama` | string | Nama pelanggan |
| `noHp` | string | Nomor HP, format `08…` |
| `jumlahHutang` | number | Sisa utang (0 = lunas) |
| `tanggalMasuk` | timestamp | Tanggal utang dicatat |
| `tanggalTenggat` | timestamp | Batas pembayaran |
| `catatan` | string | Catatan tambahan (opsional) |
| `hutangSebelumLunas` | number | Jumlah utang sebelum ditandai lunas (untuk Batalkan lunas) |
| `createdAt` / `updatedAt` | timestamp | Waktu dibuat / diubah |

Setiap pengguna hanya bisa membaca dan mengubah datanya sendiri (lihat Security Rules di bawah).

### SQLite (lokal)

Database `utang_warung.db`, tabel `pelanggan`:

| Kolom | Tipe |
|---|---|
| `id` | TEXT (primary key) |
| `uid` | TEXT |
| `nama` | TEXT |
| `no_hp` | TEXT |
| `jumlah_hutang` | INTEGER |
| `tanggal_masuk` | INTEGER (milidetik) |
| `tanggal_tenggat` | INTEGER (milidetik) |
| `catatan` | TEXT |
| `hutang_sebelum_lunas` | INTEGER |

---

## Firestore Security Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/pelanggan/{id} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

---

## Cara Menjalankan

**Yang dibutuhkan:** Flutter SDK (stable), Android SDK, dan emulator atau HP Android.

```bash
git clone https://github.com/<username>/Sistem_Pemograman_Mobile.git
cd Sistem_Pemograman_Mobile
flutter pub get
flutter run
```

Konfigurasi Firebase (`lib/firebase_options.dart` dan `android/app/google-services.json`)
sudah ada di repo. Kalau ingin memakai project Firebase sendiri:

1. Buat project di Firebase Console, aktifkan **Authentication → Email/Password**, dan buat **Cloud Firestore**.
2. Jalankan `flutterfire configure --platforms=android`.
3. Pasang Security Rules di atas.

---

## Build APK

**Di komputer sendiri:**

```bash
flutter build apk --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

**Lewat GitHub Actions:**

Buka tab **Actions** → **Build APK** → **Run workflow**. Setelah selesai, unduh APK dari bagian **Artifacts**.
Workflow ada di `.github/workflows/build_apk.yaml`.

---

## Tampilan Aplikasi

| Login | Daftar Pelanggan | Tambah | Detail |
|---|---|---|---|
| ![Login](screenshots/login.png) | ![Daftar](screenshots/list.png) | ![Tambah](screenshots/tambah.png) | ![Detail](screenshots/detail.png) |

---

## Penggunaan AI

Sesuai ketentuan tugas, kami mencantumkan bantuan AI yang digunakan:

- **Claude (Anthropic)** Membantu dalam menulis kode, menstruktur dan arahan build.
- Semua kode sudah dibaca, dijalanka.
