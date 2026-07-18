# 💵 CashClass - Aplikasi Manajemen Kas Kelas

**CashClass** adalah aplikasi berbasis Flutter yang dirancang khusus untuk mempermudah pengelolaan keuangan kas kelas. Dengan antarmuka modern bertema gelap (*dark mode*) yang memanjakan mata, aplikasi ini membantu bendahara kelas mencatat pemasukan dan pengeluaran, memantau anggaran (*budgeting*), serta melihat laporan keuangan secara visual.

Aplikasi ini dilengkapi dengan integrasi **Firebase Firestore** untuk sinkronisasi data secara real-time di berbagai perangkat, serta dukungan **mode offline** secara otomatis apabila Firebase belum dikonfigurasi atau tidak terhubung ke internet.

---

## ✨ Fitur Utama

1. **Dashboard & Ringkasan Keuangan**: Menampilkan total saldo, total pemasukan, dan total pengeluaran secara langsung dengan format mata uang Rupiah yang rapi.
2. **Buku Kas Utama (Ledger)**:
   - Mencatat transaksi masuk (iuran bulanan, donasi, dll) beserta nama siswa pembayar.
   - Mencatat transaksi keluar (pembelian spidol, fotokopi, konsumsi rapat, dll) berdasarkan kategori.
   - Mengubah (*edit*) atau menghapus riwayat transaksi yang sudah ada.
3. **Analisis Laporan Visual**:
   - Visualisasi grafis persentase alokasi pengeluaran berdasarkan kategori.
   - Laporan tren keuangan mingguan/bulanan.
4. **Manajemen Anggaran (Budgeting)**:
   - Mengatur batas anggaran untuk kategori tertentu (misalnya batas konsumsi Rp 200.000).
   - Indikator visual tingkat pemakaian anggaran (aman, mendekati batas, atau melebihi anggaran).
5. **Autentikasi Bendahara**: Layanan login aman khusus untuk bendahara kelas.
6. **Dua Mode Penyimpanan**:
   - **Mode Cloud**: Sinkronisasi instan dengan cloud database Google Firebase Firestore.
   - **Mode Offline**: Penyimpanan data lokal interaktif jika konfigurasi Firebase dinonaktifkan atau belum diselesaikan.

---

## 🛠️ Spesifikasi Teknologi

Aplikasi ini dibangun menggunakan teknologi terkini:
- **Framework**: Flutter (Dart SDK `>=3.11.0 <4.0.0`)
- **Desain UI**: Dark Slate Theme (`0xFF0F172A`) dengan font modern **Plus Jakarta Sans** & **Outfit** (Google Fonts).
- **Backend / Database**: Cloud Firestore (`cloud_firestore: ^6.5.0`) & Firebase Core (`firebase_core: ^4.10.0`).
- **Ikon**: Google Material Icons & Cupertino Icons.

---

## 🚀 Panduan Memulai (Getting Started)

Ikuti langkah-langkah di bawah ini untuk menjalankan aplikasi CashClass di perangkat lokal Anda.

### 📋 Prasyarat
Pastikan Anda sudah menginstal alat-alat berikut:
- **Flutter SDK** (versi terbaru disarankan)
- **Dart SDK**
- Android Studio / Xcode / Chrome (sebagai emulator/simulator)
- Git (opsional)

---

### 💻 Instalasi dan Menjalankan Aplikasi

1. **Kloning Repositori**
   Jika Anda menggunakan Git, kloning proyek ini:
   ```bash
   git clone https://github.com/username/CashKelas_Kita.git
   cd CashKelas_Kita
   ```
   *Atau ekstrak file zip proyek ke direktori kerja Anda.*

2. **Unduh Dependensi**
   Jalankan perintah berikut di terminal untuk mengunduh semua paket (*package*) yang dibutuhkan:
   ```bash
   flutter pub get
   ```

3. **Jalankan Aplikasi**
   Jalankan perintah berikut untuk mendeteksi perangkat aktif dan menjalankan aplikasi:
   ```bash
   flutter run
   ```
   *Pilih platform target seperti Chrome (untuk web), Emulator Android, atau Simulator iOS.*

---

## 🔑 Kredensial Login Default

Untuk masuk ke dashboard bendahara, gunakan detail akun bawaan berikut pada halaman Login:
- **Email**: `bendahara@cashclass.com`
- **Password**: `admin123`

> [!NOTE]
> Secara default, input email dan password sudah terisi secara otomatis (*prefilled*) pada halaman Login untuk memudahkan Anda melakukan pengujian tanpa mengetik manual. Cukup tekan tombol **Masuk**.

---

## ☁️ Konfigurasi Firebase Firestore (Opsional)

Jika Anda ingin menyimpan data secara permanen di server Firebase Anda sendiri, Anda dapat mengaktifkannya dengan langkah berikut:

1. Buat proyek baru di [Firebase Console](https://console.firebase.google.com/).
2. Buat database **Cloud Firestore** dalam mode pengujian (*test mode*).
3. Daftarkan aplikasi Anda (Android/iOS/Web) di Firebase Console.
4. Buka file konfigurasi Firebase di proyek ini:
   [firebase_config.dart](file:///d:/CashKelas_Kita-main/lib/services/firebase_config.dart)
5. Masukkan informasi kunci API (*API Key*), App ID, dan Project ID milik Anda sendiri pada variabel `currentPlatform`:
   ```dart
   static const FirebaseOptions currentPlatform = FirebaseOptions(
     apiKey: "MASUKKAN_API_KEY_ANDA_DISINI",
     appId: "MASUKKAN_APP_ID_ANDA_DISINI",
     messagingSenderId: "SENDER_ID_ANDA",
     projectId: "PROJECT_ID_ANDA",
     storageBucket: "STORAGE_BUCKET_ANDA",
   );
   ```
6. Pastikan status `useFirebase` bernilai `true`:
   ```dart
   static const bool useFirebase = true;
   ```

> [!TIP]
> Jika `useFirebase` disetel ke `false` atau kredensial Firebase tidak valid, aplikasi akan otomatis beralih ke **mode offline** (menggunakan data contoh/sementara di memori lokal) agar aplikasi tetap dapat diuji dengan lancar.

---

## 📁 Struktur Kode Sumber

Berikut adalah gambaran struktur kode di dalam direktori `lib/` agar memudahkan pengembangan lebih lanjut:

- 📂 **`lib/`**
  - 📄 [main.dart](file:///d:/CashKelas_Kita-main/lib/main.dart) - Titik masuk (*entry point*) aplikasi, inisialisasi Firebase, konfigurasi tema gelap global, serta definisi rute navigasi.
  - 📂 **`screens/`** - Berisi antarmuka halaman aplikasi:
    - 📄 [login_screen.dart](file:///d:/CashKelas_Kita-main/lib/screens/login_screen.dart) - Halaman autentikasi masuk dengan animasi gradasi emerald.
    - 📄 [dashboard_screen.dart](file:///d:/CashKelas_Kita-main/lib/screens/dashboard_screen.dart) - Pusat pengendali dengan 4 tab: Buku Kas (Ledger), Laporan Keuangan (Reports), Anggaran (Budget), dan Pengaturan (Settings).
    - 📄 [add_transaction_screen.dart](file:///d:/CashKelas_Kita-main/lib/screens/add_transaction_screen.dart) - Halaman form pencatatan pemasukan / pengeluaran baru.
    - 📄 [edit_transaction_screen.dart](file:///d:/CashKelas_Kita-main/lib/screens/edit_transaction_screen.dart) - Halaman form pembaruan data transaksi yang sudah tersimpan.
  - 📂 **`services/`** - Logika integrasi data:
    - 📄 [firebase_config.dart](file:///d:/CashKelas_Kita-main/lib/services/firebase_config.dart) - Pengaturan kredensial koneksi Firebase.
    - 📄 [transaction_service.dart](file:///d:/CashKelas_Kita-main/lib/services/transaction_service.dart) - Pengendali utama (*State Manager*) transaksi menggunakan pola `ChangeNotifier` untuk memanipulasi data lokal atau Cloud Firestore secara real-time.
  - 📂 **`utils/`** - Kode utilitas pendukung:
    - 📄 [formatters.dart](file:///d:/CashKelas_Kita-main/lib/utils/formatters.dart) - Pemformat input teks angka/mata uang secara langsung sewaktu mengetik.

---

## 📝 Kontribusi
Aplikasi ini dikembangkan untuk mempermudah kegiatan bendahara kelas secara modern. Silakan ajukan *Pull Request* atau laporkan masalah (*Issue*) jika Anda ingin menambahkan fitur baru!
