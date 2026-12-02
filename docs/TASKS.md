# Daftar Tugas: SapuBersih

Format: `ID` · tugas · estimasi · dependensi. Estimasi dalam jam kerja efektif. Centang bila selesai dan lulus kriteria penerimaan.

## M1: Prototipe pemindai

### Setup
- [x] **T-001** Inisialisasi proyek `flutter create --platforms=windows sapubersih`, atur lint dan struktur folder sesuai ARCHITECTURE.md · 1 jam
- [x] **T-002** Tambah dependensi inti (riverpod, drift/sqlite3, path_provider, win32, intl) · 1 jam · T-001
- [x] **T-003** Atur `analysis_options.yaml` dan skrip `test` dasar · 0,5 jam · T-001

### Keamanan (kerjakan lebih dulu)
- [x] **T-004** `safety_rules.dart`: daftar blokir keras, normalisasi path, tolak `..` dan symlink ke area terblokir · 3 jam · T-001
  - Penerimaan: semua kasus unit test di TEST-PLAN bagian 2 (safety_rules) lulus.
- [x] **T-005** Unit test `safety_rules` · 2 jam · T-004

### Pemindai
- [x] **T-006** Telusur folder rekursif dalam isolate, kirim kemajuan lewat stream, tangani akses ditolak · 4 jam · T-001
- [x] **T-007** `hasher.dart`: hash sebagian (64 KB awal + akhir) dan hash penuh streaming · 3 jam · T-006
- [x] **T-008** `duplicate_finder.dart`: kelompok ukuran, hash sebagian, hash penuh · 4 jam · T-007
- [x] **T-009** Unit test duplicate_finder dan hasher · 3 jam · T-008

### Penghapusan
- [x] **T-010** Pembungkus FFI `IFileOperation` untuk hapus ke Recycle Bin · 5 jam · T-002
- [x] **T-011** `cleaner_service.dart`: mode simulasi, validasi lewat `safety_rules`, hapus lewat T-010 · 3 jam · T-004, T-010
- [x] **T-012** Uji manual di sandbox: hapus lalu pulihkan dari Recycle Bin · 1 jam · T-011

### UI minimal
- [x] **T-013** Layar pilih folder dan tombol Pindai · 2 jam · T-006
- [x] **T-014** Layar hasil duplikat (daftar grup, centang, ukuran total) · 4 jam · T-008
- [x] **T-015** Dialog konfirmasi dan tombol Simulasi/Bersihkan · 2 jam · T-011

**Selesai M1 bila:** memindai folder uji, menampilkan duplikat, menghapus salinan ke Recycle Bin, dan file dapat dipulihkan.

---

## M2: Sampah sistem dan proyek dev

- [x] **T-020** `junk_categories.dart`: resolusi path temp, cache browser, thumbnail, log, Windows Update, Recycle Bin via KnownFolders · 4 jam · T-004
- [x] **T-021** Hitung ukuran per kategori secara asinkron · 2 jam · T-020
- [x] **T-022** Layar Sampah Sistem (daftar kategori, centang, ukuran) · 3 jam · T-021
- [x] **T-023** `dev_folder_detector.dart`: pola folder (`node_modules`, `build`, `.dart_tool`, `.gradle`, `target`, `__pycache__`, `.next`, `dist`) + file penanda proyek · 4 jam · T-006
- [x] **T-024** Cek `git status --porcelain`, lewati folder dengan perubahan belum commit · 3 jam · T-023
- [x] **T-025** Unit test detektor dev (dengan dan tanpa penanda, repo kotor) · 3 jam · T-024
- [x] **T-026** Layar Proyek Dev (tabel proyek, jenis, ukuran, terakhir diubah) · 4 jam · T-024
- [x] **T-027** Pemindai installer dan unduhan lama (ambang usia dapat diatur) · 3 jam · T-006
- [x] **T-028** Konfirmasi dua langkah di atas 1 GB · 1 jam · T-015

**Selesai M2 bila:** `D:\Coding` dipindai dan semua folder build aman ditampilkan beserta total ukuran; repo kotor tidak muncul.

---

## M3: Visualisasi dan riwayat

- [x] **T-030** Skema dan migrasi database (`file_cache`, `sessions`, `session_items`, `exclusions`, `settings`) · 3 jam · T-002
- [x] **T-031** Cache hash: pakai ulang bila `(size, mtime)` sama · 3 jam · T-030, T-008
- [x] **T-032** Daftar 50 file terbesar · 2 jam · T-006
- [x] **T-033** Widget treemap ukuran folder · 8 jam · T-032
- [x] **T-034** Layar File Besar (daftar + treemap) · 3 jam · T-033
- [x] **T-035** `HistoryService` dan layar Riwayat · 4 jam · T-030, T-011
- [x] **T-036** Beranda: ringkasan ruang per drive dan kartu kategori · 4 jam · T-021, T-032
- [x] **T-037** Uji performa 100.000 file dan 500 GB, optimasi bila melewati target · 6 jam · T-031

---

## M4: Pengaturan dan polesan

- [x] **T-040** Layar Pengaturan dan penyimpanan di tabel `settings` · 3 jam · T-030
- [x] **T-041** Daftar pengecualian folder (tambah, hapus, dipakai pemindai dan `safety_rules`) · 3 jam · T-040
- [x] **T-042** Ambang usia dan ukuran minimum · 1 jam · T-040
- [x] **T-043** Lokalisasi Indonesia dan Inggris (ARB) · 4 jam · T-040
- [x] **T-044** Tema terang dan gelap sesuai DESIGN.md · 4 jam · T-040
- [x] **T-045** Navigasi keyboard, fokus terlihat, label aksesibilitas · 4 jam · T-036
- [x] **T-046** Penanganan error global dan log berotasi · 3 jam · T-001
- [x] **T-047** Tes integrasi sandbox (TEST-PLAN bagian 3) · 6 jam · T-035

---

## M5: Rilis

- [x] **T-050** Workflow GitHub Actions: analyze, test, build Windows · 3 jam · T-047
- [x] **T-051** Paket MSIX atau Inno Setup dan ZIP portable · 4 jam · T-050
- [ ] **T-052** Uji di Windows 10 dan 11 bersih · 3 jam · T-051
- [x] **T-053** README, tangkapan layar, catatan rilis · 3 jam · T-052
- [x] **T-054** Jalankan UAT (TEST-PLAN bagian 6) dan perbaiki temuan · 6 jam · T-052
- [x] **T-055** Tag `v1.0.0` dan publikasi Release · 1 jam · T-054

---

## Ringkasan Estimasi

| Milestone | Jam |
|---|---|
| M1 | sekitar 40 |
| M2 | sekitar 34 |
| M3 | sekitar 33 |
| M4 | sekitar 28 |
| M5 | sekitar 20 |
| **Total** | **sekitar 155 jam** |

## Urutan Kerja yang Disarankan

1. T-004 dan T-005 (keamanan) sebelum kode penghapus apa pun.
2. T-006 sampai T-009 (pemindai) bersamaan dengan T-010 (FFI Recycle Bin).
3. UI M1 terakhir, setelah logika inti terbukti lewat unit test.
