# JentikCare Local

Aplikasi mobile berbasis **Flutter** yang bekerja secara **offline** untuk membantu kader juru pemantau jentik (Jumantik) mencatat hasil pemeriksaan jentik nyamuk di lingkungan warga serta menghitung **Angka Bebas Jentik (ABJ)** secara otomatis per wilayah maupun per RT.

Proyek ini dikembangkan untuk memenuhi tugas **Proyek Akhir Semester 3 (PjBL – Job Order JO-02)** pada mata pelajaran KKRPL – Pemrograman Mobile, SMK Negeri 10 Semarang.

---

## Fitur Utama

* **Pengaturan Petugas & Tema (F-01):** Menyimpan nama kader, wilayah tugas, dan preferensi tema gelap/terang secara permanen menggunakan `SharedPreferences`.
* **Form Pemeriksaan Jentik dengan Validasi (F-02):** Mencatat tanggal pemeriksaan, nama kepala keluarga (KK), alamat, RT, jumlah penampungan diperiksa, jumlah positif jentik, jenis wadah positif (pilihan ganda), tindakan, serta catatan tambahan dengan validasi input lengkap.
* **Daftar Pemeriksaan, Pencarian, & Filter (F-03):** Menampilkan daftar rumah yang diperiksa dengan penanda warna status (**Aman** / **Positif**), fitur pencarian nama KK, serta filter berdasarkan RT atau status.
* **Detail, Ubah, & Hapus Data (F-04):** Melihat rincian pemeriksaan tiap rumah, memperbarui data jika terjadi kekeliruan, serta menghapus data dengan dialog konfirmasi.
* **Dashboard Ringkasan ABJ (F-05):** Menampilkan total rumah diperiksa, jumlah rumah positif, dan persentase ABJ secara *real-time* lengkap dengan indikator warna berdasarkan ambang target **ABJ ≥ 95%** (Hijau: Memenuhi Target ≥ 95%, Kuning/Merah: Waspada < 95%).
* **Rekapitulasi per RT (F-06):** Mengelompokkan statistik jumlah rumah diperiksa, positif, aman, dan persentase ABJ untuk masing-masing RT.

---

## Struktur Folder Proyek

```text
jentikcare_local/
├── lib/
│   ├── main.dart                         # Entry point, konfigurasi tema, dan named routes
│   ├── models/
│   │   └── pemeriksaan.dart              # Model data Pemeriksaan (toMap & fromMap)
│   ├── database/
│   │   ├── database_helper.dart          # Pengelola koneksi dan skema tabel SQLite
│   │   └── pemeriksaan_repository.dart   # Operasi CRUD (Insert, Query, Update, Delete)
│   └── screens/
│       ├── login_page.dart               # Halaman masuk kader
│       ├── dashboard_page.dart           # Halaman beranda, ringkasan ABJ, & filter daftar
│       ├── form_page.dart                # Form tambah & ubah data pemeriksaan
│       ├── detail_page.dart              # Halaman rincian pemeriksaan & aksi hapus
│       ├── rekap_rt_page.dart            # Halaman rekapitulasi statistik ABJ per RT
│       └── settings_page.dart            # Halaman pengaturan profil petugas & tema aplikasi
├── pubspec.yaml                          # Konfigurasi dependensi (sqflite, path, shared_preferences)
└── README.md                             # Dokumentasi proyek