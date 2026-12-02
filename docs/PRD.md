# PRD: SapuBersih

Versi 0.1 · Draf · Platform: Windows 10/11 (desktop)

## 1. Ringkasan

SapuBersih adalah aplikasi desktop Windows yang memindai disk, menemukan file duplikat, sampah sistem, dan folder build proyek developer yang aman dihapus, lalu membersihkannya dengan aman (simulasi dahulu, hapus ke Recycle Bin). Fokus utama: hemat ruang disk tanpa risiko kehilangan file penting.

## 2. Latar Belakang dan Masalah

- Disk penuh akibat unduhan lama, installer, cache, dan duplikat yang menumpuk.
- Developer menyimpan banyak folder `node_modules`, `build`, `.dart_tool`, `.gradle` yang memakan puluhan GB dan bisa dibuat ulang.
- Aplikasi pembersih yang ada sering agresif, penuh iklan, atau tidak transparan tentang apa yang dihapus.

## 3. Tujuan

1. Pengguna dapat menemukan dan membersihkan ruang terbuang dalam kurang dari 5 menit.
2. Nol insiden kehilangan file penting: setiap penghapusan dapat dipulihkan.
3. Transparan: pengguna selalu melihat daftar file sebelum dihapus.

## 4. Bukan Tujuan (v1)

- Tidak membersihkan registry atau "mempercepat PC".
- Tidak ada fitur antivirus atau pemindai malware.
- Tidak ada sinkronisasi cloud atau akun pengguna.
- Tidak mendukung macOS/Linux.

## 5. Target Pengguna

| Persona | Kebutuhan |
|---|---|
| Developer (utama) | Bersihkan `node_modules`, build, cache SDK di banyak proyek |
| Pengguna umum / gamer | Bersihkan Downloads, temp, installer lama, duplikat foto dan video |

## 6. Cerita Pengguna

1. Sebagai pengguna, saya memilih folder lalu melihat grup file duplikat, supaya saya menyimpan satu dan membuang sisanya.
2. Sebagai pengguna, saya melihat kategori sampah sistem beserta ukurannya, supaya saya memilih mana yang dibersihkan.
3. Sebagai developer, saya memindai `D:\Coding` dan melihat semua folder yang dapat dibuat ulang, supaya saya menghemat ruang.
4. Sebagai pengguna, saya melihat 50 file terbesar dan peta ukuran folder, supaya saya tahu apa yang memakan disk.
5. Sebagai pengguna, saya menjalankan mode simulasi, supaya saya melihat hasilnya sebelum ada yang dihapus.
6. Sebagai pengguna, saya melihat riwayat pembersihan dan dapat memulihkan dari Recycle Bin.
7. Sebagai pengguna, saya mengecualikan folder tertentu secara permanen.

## 7. Kebutuhan Fungsional

### 7.1 Pemindai Duplikat
- F1: Pilih satu atau lebih folder untuk dipindai.
- F2: Deteksi bertahap: ukuran file, hash sebagian, lalu hash penuh.
- F3: Tampilkan grup duplikat dengan pratinjau, tanggal ubah, dan lokasi.
- F4: Aturan simpan otomatis: terbaru, terlama, atau path terpendek. Pengguna dapat mengubahnya manual.

### 7.2 Sampah Sistem
- F5: Kategori: temp Windows, temp pengguna, cache browser, thumbnail cache, log lama, cache Windows Update, Recycle Bin.
- F6: Tiap kategori menampilkan ukuran dan dapat dicentang.

### 7.3 Installer dan Unduhan Lama
- F7: Daftar file `.exe`, `.msi`, `.zip`, `.iso` di Downloads yang tidak diakses lebih dari 90 hari (ambang dapat diatur).

### 7.4 Folder Proyek Developer
- F8: Deteksi `node_modules`, `build`, `.dart_tool`, `.gradle`, `target`, `__pycache__`, `.next`, `dist`.
- F9: Hanya tawarkan penghapusan bila ada file penanda proyek (`package.json`, `pubspec.yaml`, `Cargo.toml`, dst).
- F10: Lewati repo git dengan perubahan belum commit pada folder terkait.

### 7.5 File Besar dan Treemap
- F11: Daftar 50 file terbesar.
- F12: Treemap ukuran per folder.

### 7.6 Penghapusan Aman
- F13: Mode simulasi aktif secara default.
- F14: Hapus ke Recycle Bin, kecuali kategori cache yang ditandai aman.
- F15: Konfirmasi dua langkah bila total lebih dari 1 GB.
- F16: Folder sistem dikecualikan (`C:\Windows`, `Program Files`, `ProgramData`).

### 7.7 Riwayat dan Pengaturan
- F17: Riwayat sesi: waktu, jumlah file, ruang dihemat.
- F18: Daftar pengecualian folder.
- F19: Ambang usia file dan ukuran minimum dapat diatur.

## 8. Kebutuhan Non-Fungsional

- Performa: memindai 500 GB (SSD) dengan hasil duplikat dalam kurang dari 10 menit; UI tetap responsif.
- Keamanan: tidak ada pengiriman data keluar; semua pemrosesan lokal.
- Keandalan: akses ditolak atau file terkunci dilewati tanpa crash dan dicatat.
- Penggunaan sumber daya: pemindaian berjalan di thread terpisah dengan prioritas rendah.
- Aksesibilitas: dapat dinavigasi dengan keyboard; kontras memenuhi WCAG AA.
- Bahasa: Indonesia (default) dan Inggris.

## 9. Metrik Keberhasilan

- Median ruang dihemat per sesi: lebih dari 5 GB.
- Waktu dari buka aplikasi sampai pembersihan pertama: kurang dari 5 menit.
- Laporan kehilangan file: 0.
- Crash-free sessions: 99% atau lebih.

## 10. Risiko dan Mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Salah hapus file penting | Tinggi | Simulasi default, Recycle Bin, pengecualian sistem, konfirmasi ganda |
| Pemindaian lambat pada disk besar | Sedang | Hash bertahap, paralelisme, cache hasil |
| Akses ditolak / file terkunci | Rendah | Lewati dan catat |
| Kesalahan deteksi folder proyek | Sedang | Wajib file penanda proyek, cek git status |
| Hash collision | Sangat rendah | Hash penuh BLAKE3/SHA-256 sebelum dinyatakan duplikat |

## 11. Asumsi dan Pertanyaan Terbuka

- Stack: Flutter Windows atau Tauri + Rust (keputusan di ARCHITECTURE.md).
- Apakah perlu hak admin untuk membersihkan cache Windows Update? (Perlu diuji; fitur ini bisa opsional.)
- Distribusi: rilis lewat GitHub Releases (installer MSIX atau portable ZIP).
- Apakah akan ada versi berbayar? Belum diputuskan.
