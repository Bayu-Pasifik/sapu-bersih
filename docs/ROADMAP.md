# Roadmap dan Backlog: SapuBersih

## Milestone

### M1: Prototipe pemindai (target: 1 akhir pekan)
- [ ] Inisialisasi proyek Flutter Windows
- [ ] Pilih folder dan telusuri rekursif
- [ ] Deteksi duplikat (ukuran, hash sebagian, hash penuh)
- [ ] Daftar hasil dasar
- [ ] Mode simulasi
- [ ] Hapus ke Recycle Bin
- [ ] Aturan blokir keras (`safety_rules.dart`) beserta unit test

**Kriteria selesai:** memindai satu folder uji, menampilkan grup duplikat, menghapus salinan ke Recycle Bin, dan file dapat dipulihkan.

### M2: Sampah sistem dan proyek dev
- [ ] Kategori sampah sistem dengan ukuran
- [ ] Detektor folder proyek dev dengan file penanda
- [ ] Cek `git status` sebelum menawarkan penghapusan
- [ ] Installer dan unduhan lama
- [ ] Konfirmasi dua langkah di atas 1 GB

**Kriteria selesai:** memindai `D:\Coding` dan menampilkan semua folder build yang aman dihapus dengan total ukuran.

### M3: Visualisasi dan riwayat
- [ ] File besar (top 50)
- [ ] Treemap ukuran folder
- [ ] Riwayat sesi di SQLite
- [ ] Cache hash agar pindai ulang cepat
- [ ] Beranda dengan ringkasan per drive

### M4: Pengaturan dan polesan
- [ ] Daftar pengecualian folder
- [ ] Ambang usia dan ukuran minimum
- [ ] Bahasa Indonesia dan Inggris
- [ ] Tema terang dan gelap
- [ ] Navigasi keyboard dan kontras

### M5: Rilis
- [ ] Workflow GitHub Actions untuk build Windows
- [ ] Paket MSIX atau installer plus ZIP portable
- [ ] README dan tangkapan layar
- [ ] Rilis v1.0.0

## Backlog Pasca-v1

- Jadwal pindai bulanan dengan notifikasi
- Pindai drive eksternal
- Deteksi foto serupa (bukan identik) dengan perceptual hash
- Aksi "ganti duplikat dengan hard link"
- Ekspor laporan ke CSV
- Mesin pindai Rust bila performa kurang
- Laporan crash opt-in

## Keputusan yang Perlu Diambil

| Keputusan | Opsi | Tenggat |
|---|---|---|
| Stack | Flutter + isolate, atau Flutter + Rust bridge | Sebelum M1 |
| Hak admin | Opsional untuk cache Windows Update, atau dilewati | Sebelum M2 |
| Format paket | MSIX, Inno Setup, atau ZIP saja | Sebelum M5 |
| Nama produk final | SapuBersih atau alternatif | Sebelum M5 |
