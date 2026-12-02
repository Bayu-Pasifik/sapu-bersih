# Arsitektur dan Spesifikasi Teknis: SapuBersih

## 1. Pilihan Stack

| Opsi | Kelebihan | Kekurangan |
|---|---|---|
| Flutter Windows + isolate Dart | Satu bahasa, sudah dikuasai (rename-peek-flutter) | Hash dan I/O massal lebih lambat dari Rust |
| Tauri + Rust core + UI web | Pemindaian sangat cepat, binary kecil | Dua bahasa, kurva belajar Rust |
| Flutter UI + Rust via FFI (`flutter_rust_bridge`) | UI Flutter, mesin pindai Rust | Setup build lebih rumit |

**Rekomendasi:** Mulai dengan Flutter + isolate untuk prototipe cepat. Bila pemindaian terbukti lambat, pindahkan mesin pindai ke Rust lewat `flutter_rust_bridge` tanpa mengubah UI.

## 2. Lapisan

```
UI (Flutter)
  └─ State (Riverpod)
       └─ Services
            ├─ ScannerService     (duplikat, file besar, treemap)
            ├─ JunkService        (kategori sampah sistem)
            ├─ DevFolderService   (node_modules, build, dst)
            ├─ CleanerService     (hapus ke Recycle Bin, simulasi)
            └─ HistoryService     (SQLite)
       └─ Platform
            ├─ Recycle Bin (SHFileOperation / IFileOperation via FFI)
            ├─ Path resolver (KnownFolders)
            └─ File system I/O (isolate)
```

## 3. Algoritma Duplikat

1. Telusuri folder rekursif, kumpulkan `(path, size, mtime)`. Abaikan file berukuran 0 dan di bawah ambang minimum.
2. Kelompokkan berdasarkan `size`. Grup berisi satu file dibuang.
3. Untuk tiap grup: hash 64 KB pertama + 64 KB terakhir. Kelompokkan ulang.
4. Untuk sisa grup: hash penuh BLAKE3. File dengan hash sama dinyatakan duplikat.
5. Cache `(path, size, mtime, hash)` di SQLite agar pindai ulang lebih cepat.

Konkurensi: pool isolate (jumlah core dikurangi 1), prioritas rendah. Kemajuan dikirim lewat stream.

## 4. Model Data (SQLite)

```sql
CREATE TABLE file_cache (
  path TEXT PRIMARY KEY,
  size INTEGER NOT NULL,
  mtime INTEGER NOT NULL,
  hash TEXT
);

CREATE TABLE sessions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  started_at INTEGER NOT NULL,
  mode TEXT NOT NULL,            -- 'simulate' | 'clean'
  files_count INTEGER NOT NULL,
  bytes_freed INTEGER NOT NULL
);

CREATE TABLE session_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id INTEGER NOT NULL REFERENCES sessions(id),
  path TEXT NOT NULL,
  size INTEGER NOT NULL,
  category TEXT NOT NULL,        -- 'duplicate' | 'junk' | 'dev' | 'download' | 'large'
  deleted INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE exclusions (
  path TEXT PRIMARY KEY
);

CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
```

## 5. Aturan Keamanan Penghapusan

- Daftar blokir keras (tidak dapat dipindai atau dihapus): `C:\Windows`, `C:\Program Files*`, `C:\ProgramData`, `C:\Users\*\AppData\Local\Microsoft\Windows`, root drive.
- `CleanerService.delete()` menolak path yang cocok daftar blokir atau pengecualian pengguna, tanpa kecuali.
- Folder dev: wajib file penanda proyek di folder induk; jalankan `git status --porcelain` pada folder induk, lewati bila ada perubahan belum commit yang menyentuh folder target.
- Hapus memakai `IFileOperation` dengan flag `FOFX_RECYCLEONDELETE`.
- Mode simulasi menghasilkan daftar `session_items` dengan `deleted = 0`.

## 6. Struktur Proyek

```
sapubersih/
  docs/
  lib/
    main.dart
    core/
      scanner/ (hasher.dart, duplicate_finder.dart, treemap.dart)
      junk/ (junk_categories.dart)
      dev/ (dev_folder_detector.dart)
      cleaner/ (cleaner_service.dart, safety_rules.dart)
      db/ (database.dart)
    features/
      home/ duplicates/ junk/ dev_folders/ large_files/ history/ settings/
    shared/ (widgets, theme, l10n)
  test/
  windows/
```

## 7. Dependensi (kandidat)

- `flutter_riverpod`, `sqlite3` atau `drift`, `path_provider`, `win32` (FFI untuk Recycle Bin dan KnownFolders), `blake3` atau implementasi Rust via bridge, `fl_chart` atau widget treemap kustom, `intl` untuk l10n.

## 8. Distribusi

- Build: `flutter build windows --release`.
- Paket: MSIX atau installer Inno Setup, plus ZIP portable.
- Rilis: GitHub Releases lewat workflow Actions (pola yang sama dengan rilis Nudge).

## 9. Observabilitas

- Log lokal berotasi di `%LOCALAPPDATA%\SapuBersih\logs`.
- Tanpa telemetri. Laporan crash opsional (opt-in) bila ditambahkan nanti.

## 10. Layar (wireframe tekstual)

1. **Beranda:** ringkasan ruang disk per drive, tombol "Pindai Cepat", kartu per kategori dengan ukuran.
2. **Duplikat:** daftar grup, pratinjau kanan, tombol "Pilih otomatis", "Hapus yang dipilih".
3. **Sampah Sistem:** daftar kategori dengan centang dan ukuran.
4. **Proyek Dev:** tabel folder (nama proyek, jenis, ukuran, terakhir diubah).
5. **File Besar:** daftar 50 teratas dan treemap.
6. **Riwayat:** sesi, tombol buka Recycle Bin.
7. **Pengaturan:** pengecualian, ambang usia, bahasa, tema.
