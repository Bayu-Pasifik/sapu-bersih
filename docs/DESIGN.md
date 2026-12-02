# Desain UI/UX: SapuBersih

## 1. Arah Desain

Alat utilitas yang tenang, jelas, dan dapat dipercaya. Karena aplikasi menghapus file, desain harus menekankan transparansi dan rasa aman: pengguna selalu tahu apa yang akan terjadi sebelum itu terjadi. Hindari kesan "pembersih PC" yang agresif (peringatan merah, angka menakutkan, iklan).

Prinsip:
1. **Lihat dulu, baru hapus.** Setiap aksi destruktif didahului pratinjau.
2. **Angka yang jujur.** Tampilkan ukuran nyata, bukan klaim "PC lambat".
3. **Satu aksi utama per layar.**
4. **Dapat dipulihkan.** Selalu tunjukkan bahwa file masuk Recycle Bin.

## 2. Token Desain

### Warna

| Token | Terang | Gelap | Pemakaian |
|---|---|---|---|
| `bg` | `#F6F7F9` | `#14171C` | Latar aplikasi |
| `surface` | `#FFFFFF` | `#1C2027` | Kartu, panel |
| `surface-alt` | `#EEF0F4` | `#252A33` | Baris selang-seling, hover |
| `border` | `#DCE0E7` | `#323844` | Garis pemisah |
| `text` | `#1A1D23` | `#E8EAEE` | Teks utama |
| `text-muted` | `#5B6272` | `#9AA1AF` | Teks sekunder |
| `primary` | `#1F7A6D` | `#3DB5A3` | Aksi utama, aksen |
| `primary-contrast` | `#FFFFFF` | `#0B1F1C` | Teks di atas primary |
| `warning` | `#B7791F` | `#E0A94A` | Perhatian |
| `danger` | `#B3382C` | `#E5695C` | Hapus permanen, error |
| `safe` | `#2F7D4F` | `#5CBF85` | Terlindungi, aman |

Aturan: merah (`danger`) hanya untuk tindakan yang benar-benar tidak dapat dipulihkan atau error. Penghapusan ke Recycle Bin memakai `primary`, bukan merah, supaya tidak menakutkan.

Kontras teks terhadap latar minimal 4,5:1 (WCAG AA).

### Tipografi

- Keluarga: Segoe UI Variable (font sistem Windows 11), cadangan Segoe UI.
- Angka ukuran/disk: fitur tabular (`tnum`) agar kolom rata.

| Gaya | Ukuran / tinggi baris | Berat |
|---|---|---|
| Display | 32 / 40 | 600 |
| Title | 20 / 28 | 600 |
| Subtitle | 16 / 24 | 600 |
| Body | 14 / 20 | 400 |
| Caption | 12 / 16 | 400 |
| Mono (path) | 13 / 18 | 400, Cascadia Mono |

### Jarak dan Bentuk

- Skala jarak: 4, 8, 12, 16, 24, 32.
- Radius: 6 (kontrol), 10 (kartu), 14 (dialog).
- Elevasi: tanpa bayangan berat; gunakan garis `border` dan perbedaan `surface`.
- Ikon: set Fluent System Icons, 20 px, stroke 1,5.

### Gerak

- Durasi 120 ms (hover), 200 ms (transisi panel), kurva ease-out.
- Progres pemindaian: bar determinate bila total diketahui, bila tidak, indikator indeterminate halus.
- Hormati pengaturan "kurangi animasi" Windows: matikan transisi non-esensial.

## 3. Tata Letak Aplikasi

Jendela minimum 960 x 640. Dua kolom:

```
┌─────────────┬───────────────────────────────────────┐
│ Sidebar     │ Konten                                │
│ (220 px)    │                                       │
│             │                                       │
│ Beranda     │                                       │
│ Duplikat    │                                       │
│ Sampah      │                                       │
│ Proyek Dev  │                                       │
│ File Besar  │                                       │
│ Riwayat     │                                       │
│ ─────────   │                                       │
│ Pengaturan  │                                       │
└─────────────┴───────────────────────────────────────┘
```

- Sidebar menampilkan lencana ukuran yang dapat dihemat per kategori setelah pindai.
- Area aksi di dasar konten: ringkasan ("12 file dipilih · 3,4 GB") dan tombol aksi utama.

## 4. Layar

### 4.1 Beranda
- Atas: kartu per drive (nama, bar penggunaan, bebas/total).
- Tengah: tombol utama **Pindai Cepat**. Subteks: "Hanya membaca. Tidak ada file yang dihapus."
- Bawah: kartu kategori (Duplikat, Sampah, Proyek Dev, Unduhan Lama) dengan ukuran setelah pindai, `Belum dipindai` sebelumnya.

### 4.2 Duplikat
- Kiri: daftar grup (jumlah salinan, ukuran terbuang per grup).
- Kanan: detail grup dengan pratinjau (gambar atau ikon), path mono, tanggal ubah, tag "Dipertahankan" pada file yang disimpan.
- Aksi: menu "Pilih otomatis" (terbaru / terlama / path terpendek), tombol **Hapus N file**.
- Satu file di tiap grup selalu terkunci sebagai "Dipertahankan"; tidak dapat dicentang semuanya.

### 4.3 Sampah Sistem
- Daftar kategori: centang, nama, deskripsi satu baris, ukuran di kanan.
- Kategori berisiko rendah ditandai lencana `Aman`; yang membutuhkan hak admin ditandai ikon perisai.

### 4.4 Proyek Dev
- Tabel: nama proyek, jenis (Node, Flutter, Rust, dst), folder yang dapat dihapus, ukuran, terakhir diubah.
- Baris repo dengan perubahan belum commit: redup, lencana "Ada perubahan belum commit", tidak dapat dicentang.
- Info: "Folder ini dapat dibuat ulang dengan `npm install` / `flutter pub get`."

### 4.5 File Besar
- Toggle Daftar / Treemap.
- Treemap: warna per jenis (video, arsip, gambar disk, lainnya), klik untuk masuk folder, breadcrumb di atas.

### 4.6 Riwayat
- Daftar sesi: tanggal, mode (Simulasi/Bersih), jumlah file, ukuran dihemat.
- Tombol **Buka Recycle Bin**.

### 4.7 Pengaturan
- Pengecualian folder, ambang usia unduhan, ukuran minimum, bahasa, tema, tombol "Hapus cache hash".

## 5. Alur Utama

1. Buka aplikasi, klik **Pindai Cepat** (atau pilih folder sendiri).
2. Progres pemindaian dengan jumlah file dan tombol Batal.
3. Beranda menampilkan hasil per kategori.
4. Masuk kategori, tinjau dan pilih.
5. Klik **Simulasi** (default) untuk melihat ringkasan, lalu **Bersihkan**.
6. Dialog konfirmasi: daftar ringkas, total ukuran, catatan "File dipindahkan ke Recycle Bin."
7. Layar hasil: ruang dihemat, tombol Buka Recycle Bin, kembali ke Beranda.

### Dialog konfirmasi

```
Pindahkan 12 file ke Recycle Bin?
Total 3,4 GB. Anda dapat memulihkannya dari Recycle Bin.

[ Lihat daftar ]             [ Batal ]  [ Pindahkan ]
```

Untuk total di atas 1 GB, tambahkan kotak centang "Saya sudah meninjau daftar" yang harus dicentang sebelum tombol aktif.

## 6. Komponen

| Komponen | Keterangan |
|---|---|
| Kartu drive | Nama, bar penggunaan, bebas/total |
| Kartu kategori | Ikon, judul, ukuran, status pindai |
| Baris file | Centang, ikon, nama, path mono terpotong tengah, ukuran, tanggal |
| Tombol utama | `primary`, tinggi 36, satu per layar |
| Tombol sekunder | Garis `border`, teks `text` |
| Lencana | `Aman`, `Perlu admin`, `Belum commit` |
| Bar aksi bawah | Ringkasan pilihan + tombol aksi |
| Treemap | Persegi proporsional, tooltip nama dan ukuran |
| Toast | Hasil aksi, hilang setelah 4 detik, dapat dibatalkan lewat Riwayat |

## 7. State

| Kondisi | Tampilan |
|---|---|
| Belum dipindai | Ilustrasi sederhana + ajakan "Pindai untuk mulai" |
| Memindai | Progres, jumlah file, folder saat ini, tombol Batal |
| Kosong (tidak ada temuan) | "Tidak ada yang perlu dibersihkan di sini." |
| Error sebagian | Banner kuning: "N folder dilewati (akses ditolak)" + tautan lihat daftar |
| Error fatal | Pesan jelas + tombol Coba lagi + lokasi log |
| Membersihkan | Progres dengan jumlah file, tidak dapat ditutup paksa tanpa peringatan |

## 8. Teks (nada)

- Bahasa lugas dan tenang. Contoh: "3,4 GB dapat dihemat", bukan "PC Anda dalam bahaya".
- Tombol berisi kata kerja: Pindai, Simulasikan, Pindahkan ke Recycle Bin.
- Hindari kata "hapus permanen" kecuali memang permanen.

## 9. Aksesibilitas

- Semua kontrol dapat dijangkau dengan Tab; urutan fokus mengikuti urutan visual.
- Cincin fokus 2 px `primary` yang terlihat di kedua tema.
- Label semantik untuk pembaca layar, termasuk ringkasan ukuran dan status centang.
- Informasi tidak bergantung pada warna saja (lencana punya teks dan ikon).
- Mendukung skala teks sistem hingga 150% tanpa teks terpotong.
- Pintasan: `Ctrl+F` mulai pindai, `Ctrl+A` pilih semua pada daftar, `Delete` memicu aksi bersihkan (tetap lewat dialog), `Esc` batal.

## 10. Aset yang Dibutuhkan

- Ikon aplikasi (sapu stilasi atau tetesan, warna `primary`) dalam 16, 32, 48, 256 px dan `.ico`.
- Ikon kategori (Fluent): salinan, tong sampah, kode, folder besar, jam.
- Ilustrasi state kosong (garis sederhana satu warna).

## 11. Pertanyaan Desain Terbuka

- Gaya jendela: bilah judul bawaan Windows atau kustom (Mica di Windows 11)?
- Perlukah mode "Pintar" satu klik di Beranda, atau cukup per kategori agar lebih aman?
- Pratinjau file: hanya gambar, atau juga teks dan PDF?
