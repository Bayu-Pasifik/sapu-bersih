# Rencana Pengujian: SapuBersih

## 1. Prinsip

Karena aplikasi ini menghapus file, pengujian keamanan lebih penting daripada fitur. Semua pengujian penghapusan dijalankan di folder sandbox sementara, bukan di data nyata.

## 2. Unit Test

| Area | Kasus |
|---|---|
| `safety_rules` | Menolak `C:\Windows`, `C:\Program Files`, root drive, path dalam daftar pengecualian, path dengan `..` yang keluar dari folder yang dipindai, symlink yang menunjuk ke folder terblokir |
| `duplicate_finder` | Dua file identik terdeteksi; dua file ukuran sama tetapi isi beda tidak; file kosong diabaikan; file 64 KB pertama sama tetapi isi akhir beda tidak dianggap duplikat |
| `dev_folder_detector` | `node_modules` tanpa `package.json` induk tidak ditawarkan; dengan penanda ditawarkan; repo dengan perubahan belum commit dilewati |
| `junk_categories` | Path kategori terselesaikan benar di Windows 10 dan 11 |
| `hasher` | Hash konsisten untuk file yang sama; file besar diproses streaming tanpa memuat penuh ke memori |

## 3. Integrasi

- Buat folder sandbox dengan struktur campuran (duplikat, proyek dev, file besar) lalu jalankan pemindaian penuh dan bandingkan dengan hasil yang diharapkan.
- Mode simulasi: pastikan tidak ada file yang berubah setelah sesi simulasi.
- Mode bersih: pastikan file masuk Recycle Bin dan dapat dipulihkan.
- Cache hash: pindai dua kali, pindai kedua harus lebih cepat dan hasil identik; ubah satu file lalu pastikan cache dibatalkan untuk file itu.

## 4. Kasus Tepi

- File terkunci proses lain: dilewati dan dicatat, tidak ada crash.
- Akses ditolak pada subfolder: pemindaian lanjut.
- Path lebih dari 260 karakter dan nama file Unicode.
- Drive jaringan terputus di tengah pindai.
- Disk hampir penuh saat menulis database.
- Pengguna menutup aplikasi saat pembersihan berjalan: tidak ada file setengah terhapus; sesi tercatat sebagian.
- Satu file dengan banyak hard link.

## 5. Performa

| Skenario | Target |
|---|---|
| 100.000 file kecil | Telusur selesai di bawah 30 detik |
| 500 GB pada SSD | Hasil duplikat di bawah 10 menit |
| UI saat pindai | Tidak membeku lebih dari 100 ms |
| Memori puncak | Di bawah 500 MB |

## 6. UAT (uji penerimaan manual)

1. Pindai Downloads, pilih otomatis duplikat, jalankan simulasi, pastikan tidak ada yang hilang.
2. Jalankan pembersihan nyata di sandbox, buka Recycle Bin, pulihkan satu file.
3. Pindai `D:\Coding` dan pastikan proyek dengan perubahan belum commit tidak ditawarkan.
4. Tambah pengecualian folder, pindai ulang, pastikan folder itu tidak muncul.
5. Ganti bahasa dan tema, pastikan semua teks dan kontras benar.

## 7. Kriteria Rilis

- Semua unit test dan integrasi lulus.
- Tidak ada temuan kehilangan data pada UAT.
- Uji di Windows 10 dan 11 bersih.
- Crash-free pada 20 sesi pindai berturut-turut.
