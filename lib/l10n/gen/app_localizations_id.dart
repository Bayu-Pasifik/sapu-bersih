// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'SapuBersih';

  @override
  String get navHome => 'Beranda';

  @override
  String get navDuplicates => 'Duplikat';

  @override
  String get navJunk => 'Sampah';

  @override
  String get navDev => 'Proyek Dev';

  @override
  String get navLarge => 'File Besar';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get errorBanner =>
      'Terjadi kesalahan tak terduga. Detail tersimpan di log.';

  @override
  String get openLogFolder => 'Buka folder log';

  @override
  String get dismiss => 'Tutup';

  @override
  String get actionCancel => 'Batal';

  @override
  String get actionScan => 'Pindai';

  @override
  String get actionRescan => 'Pindai ulang';

  @override
  String get actionAddFolder => 'Tambah folder';

  @override
  String get actionAdd => 'Tambah';

  @override
  String get actionClear => 'Kosongkan';

  @override
  String get actionRemoveFromList => 'Hapus dari daftar';

  @override
  String get simulation => 'Simulasi';

  @override
  String get scanTitle => 'Pindai folder';

  @override
  String get scanSubtitle =>
      'Hanya membaca. Tidak ada file yang dihapus saat memindai.';

  @override
  String get scanFoldersHeading => 'Folder yang dipindai';

  @override
  String get scanNoFolders => 'Belum ada folder. Tambah satu untuk mulai.';

  @override
  String get scanStartHint => 'Mencari file duplikat di folder di atas.';

  @override
  String get scanPickConfirm => 'Pilih folder';

  @override
  String progWalk(int count) {
    return 'Membaca folder: $count file ditemukan';
  }

  @override
  String progPartial(int done, int total) {
    return 'Membandingkan awal file: $done dari $total';
  }

  @override
  String progFull(int done, int total) {
    return 'Memeriksa isi lengkap: $done dari $total';
  }

  @override
  String get progGeneric => 'Memindai...';

  @override
  String get scanDone => 'Pemindaian selesai';

  @override
  String get scanCancelled => 'Pemindaian dibatalkan';

  @override
  String scanFilesChecked(int count) {
    return '$count file diperiksa.';
  }

  @override
  String get scanNoDuplicates => 'Tidak ada duplikat ditemukan.';

  @override
  String scanDuplicatesFound(int groups, String size) {
    return '$groups grup duplikat, $size dapat dihemat.';
  }

  @override
  String scanSkipped(int count) {
    return '$count folder dilewati (akses ditolak).';
  }

  @override
  String get scanViewDuplicates => 'Lihat duplikat';

  @override
  String scanFailed(String error) {
    return 'Pemindaian gagal: $error';
  }

  @override
  String get dupTitle => 'Duplikat';

  @override
  String dupSummary(int groups, String size) {
    return '$groups grup, $size dapat dihemat';
  }

  @override
  String get dupAutoSelect => 'Pilih otomatis';

  @override
  String get keepNewest => 'Simpan yang terbaru';

  @override
  String get keepOldest => 'Simpan yang terlama';

  @override
  String get keepShortest => 'Simpan path terpendek';

  @override
  String get dupRescan => 'Ubah folder / pindai ulang';

  @override
  String get dupClearSelection => 'Kosongkan pilihan';

  @override
  String dupCopies(int count, String size) {
    return '$count salinan · $size per file';
  }

  @override
  String dupMarked(int count) {
    return '$count dipilih';
  }

  @override
  String get dupKept => 'Dipertahankan';

  @override
  String get dupKeepOne => 'Minimal satu salinan harus dipertahankan.';

  @override
  String fileModified(String size, String date) {
    return '$size · diubah $date';
  }

  @override
  String get nounFile => 'file';

  @override
  String get nounCategory => 'kategori';

  @override
  String get nounFolder => 'folder';

  @override
  String barNoneSelected(String noun) {
    return 'Belum ada $noun dipilih';
  }

  @override
  String barSelected(int count, String noun, String size) {
    return '$count $noun dipilih · $size';
  }

  @override
  String barProcessed(int count, String noun, String size) {
    return '$count $noun diproses, $size dilepas';
  }

  @override
  String barFailedSuffix(int count) {
    return ', $count gagal (dipakai program lain atau butuh admin)';
  }

  @override
  String barSimResult(int count, String noun, String size) {
    return 'Simulasi: $count $noun akan diproses ($size). Tidak ada yang berubah.';
  }

  @override
  String barSimulate(int count, String noun) {
    return 'Simulasikan $count $noun';
  }

  @override
  String barClean(int count, String noun) {
    return 'Bersihkan $count $noun';
  }

  @override
  String confirmTitleBin(int count) {
    return 'Pindahkan $count item ke Recycle Bin?';
  }

  @override
  String confirmTitleClean(int count) {
    return 'Bersihkan $count item?';
  }

  @override
  String confirmBodyBin(String size) {
    return 'Total $size. Anda dapat memulihkannya dari Recycle Bin.';
  }

  @override
  String confirmBodyMixed(String size, int count) {
    return 'Total $size. $count item adalah cache yang dihapus langsung (dibuat ulang otomatis oleh program). Sisanya masuk Recycle Bin.';
  }

  @override
  String get confirmShowList => 'Lihat daftar';

  @override
  String get confirmHideList => 'Sembunyikan daftar';

  @override
  String get confirmReviewed => 'Saya sudah meninjau daftar';

  @override
  String get confirmReviewedHint =>
      'Total di atas 1 GB, jadi perlu konfirmasi tambahan.';

  @override
  String get confirmMove => 'Pindahkan';

  @override
  String confirmDone(int count, String size) {
    return '$count item diproses ($size).';
  }

  @override
  String confirmFailedSuffix(int count) {
    return ' $count gagal.';
  }

  @override
  String get junkTitle => 'Sampah sistem';

  @override
  String get junkSubtitleIdle => 'Cache, file sementara, dan installer lama';

  @override
  String junkSubtitleScanned(String size) {
    return '$size dapat dibersihkan';
  }

  @override
  String get junkPressScan => 'Tekan Pindai untuk mencari sampah.';

  @override
  String get junkScanning => 'Memindai...';

  @override
  String get junkNothing => 'Tidak ada yang perlu dibersihkan.';

  @override
  String get badgeAdmin => 'Perlu admin';

  @override
  String get badgePermanent => 'Permanen';

  @override
  String get badgeRecycle => 'Recycle Bin';

  @override
  String get badgeSafe => 'Aman';

  @override
  String get jUserTempName => 'File sementara pengguna';

  @override
  String get jUserTempDesc =>
      'Folder Temp milik akun Anda. File yang baru diubah dilewati.';

  @override
  String get jChromeName => 'Cache Google Chrome';

  @override
  String get jChromeDesc =>
      'Cache halaman web. Chrome membuatnya lagi saat dibutuhkan.';

  @override
  String get jEdgeName => 'Cache Microsoft Edge';

  @override
  String get jEdgeDesc => 'Cache halaman web Edge. Dibuat ulang otomatis.';

  @override
  String get jThumbName => 'Cache thumbnail';

  @override
  String get jThumbDesc =>
      'Gambar mini Explorer. Dibuat ulang saat folder dibuka.';

  @override
  String get jCrashName => 'Laporan crash lama';

  @override
  String get jCrashDesc => 'File .dmp dari aplikasi yang pernah crash.';

  @override
  String get jWinTempName => 'Temp Windows';

  @override
  String get jWinTempDesc => 'Folder Temp sistem. Perlu hak administrator.';

  @override
  String get jWinUpdateName => 'Cache Windows Update';

  @override
  String get jWinUpdateDesc =>
      'Paket pembaruan yang sudah terpasang. Perlu hak administrator.';

  @override
  String get jRecycleName => 'Recycle Bin';

  @override
  String get jRecycleDesc =>
      'File yang sudah Anda hapus sebelumnya. Mengosongkan ini permanen.';

  @override
  String get jDownloadsName => 'Installer dan unduhan lama';

  @override
  String jDownloadsDesc(int days) {
    return 'File .exe, .msi, .zip, .iso, .7z, .rar di Downloads yang tidak disentuh $days hari. Masuk Recycle Bin.';
  }

  @override
  String get devTitle => 'Proyek dev';

  @override
  String get devSubtitleIdle =>
      'node_modules, build, .dart_tool, target, dan sejenisnya';

  @override
  String devSubtitleScanned(int count, String size) {
    return '$count folder, $size aman dibersihkan';
  }

  @override
  String get devAddRootsHint => 'Tambah folder tempat proyek Anda berada.';

  @override
  String get devPickConfirm => 'Pilih folder proyek';

  @override
  String get devPressScan => 'Tekan Pindai untuk mencari folder build.';

  @override
  String get devScanning => 'Memindai proyek...';

  @override
  String get devNothing => 'Tidak ada folder yang perlu dibersihkan di sini.';

  @override
  String get devSelectSafe => 'Pilih semua yang aman';

  @override
  String get devDirty => 'Ada perubahan belum commit';

  @override
  String get devUnknown => 'Status git tidak diketahui';

  @override
  String devRegenerate(String hint, String date) {
    return 'Dibuat ulang dengan: $hint · diubah $date';
  }

  @override
  String get largeTitle => 'File besar';

  @override
  String get largeEmpty => 'Pindai folder dulu untuk melihat file terbesar.';

  @override
  String largeSubtitle(int files, int roots) {
    return '$files file dari $roots folder';
  }

  @override
  String get viewList => 'Daftar';

  @override
  String get viewTreemap => 'Treemap';

  @override
  String get view3d => '3D';

  @override
  String get view3dHint => 'Geser untuk memutar. Klik balok untuk membuka.';

  @override
  String get view3dReset => 'Atur ulang tampilan';

  @override
  String get showInExplorer => 'Tampilkan di Explorer';

  @override
  String treeAll(String size) {
    return 'Semua ($size)';
  }

  @override
  String get treeEmptyFolder => 'Folder ini kosong.';

  @override
  String get treeOthers => 'Lainnya';

  @override
  String get treeLoose => 'File di folder ini';

  @override
  String get treeClickOpen => 'Klik untuk membuka';

  @override
  String get kindVideo => 'Video';

  @override
  String get kindArchive => 'Arsip';

  @override
  String get kindDisk => 'Image disk';

  @override
  String get kindOther => 'Lainnya';

  @override
  String get historyTitle => 'Riwayat';

  @override
  String historyTotal(String size) {
    return 'Total dihemat: $size';
  }

  @override
  String get openRecycleBin => 'Buka Recycle Bin';

  @override
  String get historyClear => 'Hapus riwayat';

  @override
  String get historyClearTitle => 'Hapus riwayat?';

  @override
  String get historyClearBody =>
      'Hanya catatan riwayat yang dihapus. File di Recycle Bin tidak terpengaruh.';

  @override
  String get historyEmpty => 'Belum ada riwayat pembersihan.';

  @override
  String get modeSimulation => 'Simulasi';

  @override
  String get modeClean => 'Bersih';

  @override
  String historyItems(int count, String size) {
    return '$count item · $size';
  }

  @override
  String get homeTitle => 'Beranda';

  @override
  String get homeSubtitle =>
      'Hanya membaca saat memindai. Tidak ada file yang dihapus tanpa persetujuan Anda.';

  @override
  String get quickScan => 'Pindai Cepat';

  @override
  String get quickScanning => 'Memindai...';

  @override
  String get quickScanHint =>
      'Memeriksa sampah sistem, folder proyek dev, dan duplikat di folder pengguna.';

  @override
  String get categoriesHeading => 'Kategori';

  @override
  String get notScanned => 'Belum dipindai';

  @override
  String get catDownloads => 'Unduhan lama';

  @override
  String driveName(String letter) {
    return 'Drive $letter:';
  }

  @override
  String driveFree(String free, String total) {
    return '$free bebas dari $total';
  }

  @override
  String groupsCount(int count) {
    return '$count grup';
  }

  @override
  String foldersCount(int count) {
    return '$count folder';
  }

  @override
  String filesCount(int count) {
    return '$count file';
  }

  @override
  String get setTitle => 'Pengaturan';

  @override
  String get setExclTitle => 'Pengecualian folder';

  @override
  String get setExclSub =>
      'Folder di daftar ini tidak pernah dipindai atau dibersihkan.';

  @override
  String get setExclPick => 'Kecualikan folder';

  @override
  String get setExclNone => 'Belum ada pengecualian.';

  @override
  String get setExclRemove => 'Hapus pengecualian';

  @override
  String get setThresholds => 'Ambang pemindaian';

  @override
  String get setDownloadAge => 'Unduhan dianggap lama setelah';

  @override
  String setDays(int count) {
    return '$count hari';
  }

  @override
  String get setMinSize => 'Abaikan file lebih kecil dari';

  @override
  String get setNoLimit => 'Tidak ada batas';

  @override
  String get setDisplay => 'Tampilan';

  @override
  String get setLanguage => 'Bahasa';

  @override
  String get setTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get setData => 'Data';

  @override
  String get setCacheLabel => 'Cache hash (mempercepat pemindaian ulang)';

  @override
  String get setCacheClear => 'Hapus cache hash';

  @override
  String setCacheCleared(int count) {
    return 'Cache hash dihapus ($count entri).';
  }

  @override
  String get blockSystem => 'Folder sistem dilindungi';

  @override
  String get blockExcluded => 'Folder ada di daftar pengecualian';

  @override
  String get blockEmpty => 'Path kosong';

  @override
  String get blockRelative => 'Path harus absolut';

  @override
  String get blockDots => 'Path mengandung ..';

  @override
  String get blockLink => 'Link menunjuk ke lokasi terlarang';

  @override
  String get blockOutside => 'Path keluar dari folder yang dipindai';

  @override
  String get blockMissing => 'File sudah tidak ada';

  @override
  String updateAvailable(String version) {
    return 'Versi baru $version tersedia.';
  }

  @override
  String get updateInstall => 'Perbarui sekarang';

  @override
  String updateDownloading(int percent) {
    return 'Mengunduh $percent%';
  }

  @override
  String get updateBusy =>
      'Tunggu pindai atau pembersihan selesai, lalu coba lagi.';

  @override
  String updateInstallFailed(String message) {
    return 'Gagal memperbarui: $message';
  }

  @override
  String get updateOpen => 'Buka halaman unduhan';

  @override
  String get setUpdates => 'Pembaruan';

  @override
  String setUpdateCurrent(String version) {
    return 'Versi terpasang: $version';
  }

  @override
  String get setUpdateCheck => 'Cek versi baru';

  @override
  String get setUpdateChecking => 'Memeriksa...';

  @override
  String get setUpdateUpToDate => 'Sudah versi terbaru.';

  @override
  String setUpdateFailed(String message) {
    return 'Gagal memeriksa: $message';
  }

  @override
  String get setUpdateAuto => 'Cek otomatis saat aplikasi dibuka';

  @override
  String get setUpdatePrivacy =>
      'Hanya meminta info rilis terbaru dari GitHub. Tidak ada data dikirim. Installer baru diunduh hanya saat kamu menekan Perbarui.';
}
