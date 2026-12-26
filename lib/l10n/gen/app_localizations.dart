import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appName.
  ///
  /// In id, this message translates to:
  /// **'SapuBersih'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// No description provided for @navDuplicates.
  ///
  /// In id, this message translates to:
  /// **'Duplikat'**
  String get navDuplicates;

  /// No description provided for @navJunk.
  ///
  /// In id, this message translates to:
  /// **'Sampah'**
  String get navJunk;

  /// No description provided for @navDev.
  ///
  /// In id, this message translates to:
  /// **'Proyek Dev'**
  String get navDev;

  /// No description provided for @navLarge.
  ///
  /// In id, this message translates to:
  /// **'File Besar'**
  String get navLarge;

  /// No description provided for @navHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get navSettings;

  /// No description provided for @errorBanner.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan tak terduga. Detail tersimpan di log.'**
  String get errorBanner;

  /// No description provided for @openLogFolder.
  ///
  /// In id, this message translates to:
  /// **'Buka folder log'**
  String get openLogFolder;

  /// No description provided for @dismiss.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get dismiss;

  /// No description provided for @actionCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get actionCancel;

  /// No description provided for @actionScan.
  ///
  /// In id, this message translates to:
  /// **'Pindai'**
  String get actionScan;

  /// No description provided for @actionRescan.
  ///
  /// In id, this message translates to:
  /// **'Pindai ulang'**
  String get actionRescan;

  /// No description provided for @actionAddFolder.
  ///
  /// In id, this message translates to:
  /// **'Tambah folder'**
  String get actionAddFolder;

  /// No description provided for @actionAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get actionAdd;

  /// No description provided for @actionClear.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan'**
  String get actionClear;

  /// No description provided for @actionRemoveFromList.
  ///
  /// In id, this message translates to:
  /// **'Hapus dari daftar'**
  String get actionRemoveFromList;

  /// No description provided for @simulation.
  ///
  /// In id, this message translates to:
  /// **'Simulasi'**
  String get simulation;

  /// No description provided for @scanTitle.
  ///
  /// In id, this message translates to:
  /// **'Pindai folder'**
  String get scanTitle;

  /// No description provided for @scanSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Hanya membaca. Tidak ada file yang dihapus saat memindai.'**
  String get scanSubtitle;

  /// No description provided for @scanFoldersHeading.
  ///
  /// In id, this message translates to:
  /// **'Folder yang dipindai'**
  String get scanFoldersHeading;

  /// No description provided for @scanNoFolders.
  ///
  /// In id, this message translates to:
  /// **'Belum ada folder. Tambah satu untuk mulai.'**
  String get scanNoFolders;

  /// No description provided for @scanStartHint.
  ///
  /// In id, this message translates to:
  /// **'Mencari file duplikat di folder di atas.'**
  String get scanStartHint;

  /// No description provided for @scanPickConfirm.
  ///
  /// In id, this message translates to:
  /// **'Pilih folder'**
  String get scanPickConfirm;

  /// No description provided for @progWalk.
  ///
  /// In id, this message translates to:
  /// **'Membaca folder: {count} file ditemukan'**
  String progWalk(int count);

  /// No description provided for @progPartial.
  ///
  /// In id, this message translates to:
  /// **'Membandingkan awal file: {done} dari {total}'**
  String progPartial(int done, int total);

  /// No description provided for @progFull.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa isi lengkap: {done} dari {total}'**
  String progFull(int done, int total);

  /// No description provided for @progGeneric.
  ///
  /// In id, this message translates to:
  /// **'Memindai...'**
  String get progGeneric;

  /// No description provided for @scanDone.
  ///
  /// In id, this message translates to:
  /// **'Pemindaian selesai'**
  String get scanDone;

  /// No description provided for @scanCancelled.
  ///
  /// In id, this message translates to:
  /// **'Pemindaian dibatalkan'**
  String get scanCancelled;

  /// No description provided for @scanFilesChecked.
  ///
  /// In id, this message translates to:
  /// **'{count} file diperiksa.'**
  String scanFilesChecked(int count);

  /// No description provided for @scanNoDuplicates.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada duplikat ditemukan.'**
  String get scanNoDuplicates;

  /// No description provided for @scanDuplicatesFound.
  ///
  /// In id, this message translates to:
  /// **'{groups} grup duplikat, {size} dapat dihemat.'**
  String scanDuplicatesFound(int groups, String size);

  /// No description provided for @scanSkipped.
  ///
  /// In id, this message translates to:
  /// **'{count} folder dilewati (akses ditolak).'**
  String scanSkipped(int count);

  /// No description provided for @scanViewDuplicates.
  ///
  /// In id, this message translates to:
  /// **'Lihat duplikat'**
  String get scanViewDuplicates;

  /// No description provided for @scanFailed.
  ///
  /// In id, this message translates to:
  /// **'Pemindaian gagal: {error}'**
  String scanFailed(String error);

  /// No description provided for @dupTitle.
  ///
  /// In id, this message translates to:
  /// **'Duplikat'**
  String get dupTitle;

  /// No description provided for @dupSummary.
  ///
  /// In id, this message translates to:
  /// **'{groups} grup, {size} dapat dihemat'**
  String dupSummary(int groups, String size);

  /// No description provided for @dupAutoSelect.
  ///
  /// In id, this message translates to:
  /// **'Pilih otomatis'**
  String get dupAutoSelect;

  /// No description provided for @keepNewest.
  ///
  /// In id, this message translates to:
  /// **'Simpan yang terbaru'**
  String get keepNewest;

  /// No description provided for @keepOldest.
  ///
  /// In id, this message translates to:
  /// **'Simpan yang terlama'**
  String get keepOldest;

  /// No description provided for @keepShortest.
  ///
  /// In id, this message translates to:
  /// **'Simpan path terpendek'**
  String get keepShortest;

  /// No description provided for @dupRescan.
  ///
  /// In id, this message translates to:
  /// **'Ubah folder / pindai ulang'**
  String get dupRescan;

  /// No description provided for @dupClearSelection.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan pilihan'**
  String get dupClearSelection;

  /// No description provided for @dupCopies.
  ///
  /// In id, this message translates to:
  /// **'{count} salinan · {size} per file'**
  String dupCopies(int count, String size);

  /// No description provided for @dupMarked.
  ///
  /// In id, this message translates to:
  /// **'{count} dipilih'**
  String dupMarked(int count);

  /// No description provided for @dupKept.
  ///
  /// In id, this message translates to:
  /// **'Dipertahankan'**
  String get dupKept;

  /// No description provided for @dupKeepOne.
  ///
  /// In id, this message translates to:
  /// **'Minimal satu salinan harus dipertahankan.'**
  String get dupKeepOne;

  /// No description provided for @fileModified.
  ///
  /// In id, this message translates to:
  /// **'{size} · diubah {date}'**
  String fileModified(String size, String date);

  /// No description provided for @nounFile.
  ///
  /// In id, this message translates to:
  /// **'file'**
  String get nounFile;

  /// No description provided for @nounCategory.
  ///
  /// In id, this message translates to:
  /// **'kategori'**
  String get nounCategory;

  /// No description provided for @nounFolder.
  ///
  /// In id, this message translates to:
  /// **'folder'**
  String get nounFolder;

  /// No description provided for @barNoneSelected.
  ///
  /// In id, this message translates to:
  /// **'Belum ada {noun} dipilih'**
  String barNoneSelected(String noun);

  /// No description provided for @barSelected.
  ///
  /// In id, this message translates to:
  /// **'{count} {noun} dipilih · {size}'**
  String barSelected(int count, String noun, String size);

  /// No description provided for @barProcessed.
  ///
  /// In id, this message translates to:
  /// **'{count} {noun} diproses, {size} dilepas'**
  String barProcessed(int count, String noun, String size);

  /// No description provided for @barFailedSuffix.
  ///
  /// In id, this message translates to:
  /// **', {count} gagal (dipakai program lain atau butuh admin)'**
  String barFailedSuffix(int count);

  /// No description provided for @barSimResult.
  ///
  /// In id, this message translates to:
  /// **'Simulasi: {count} {noun} akan diproses ({size}). Tidak ada yang berubah.'**
  String barSimResult(int count, String noun, String size);

  /// No description provided for @barSimulate.
  ///
  /// In id, this message translates to:
  /// **'Simulasikan {count} {noun}'**
  String barSimulate(int count, String noun);

  /// No description provided for @barClean.
  ///
  /// In id, this message translates to:
  /// **'Bersihkan {count} {noun}'**
  String barClean(int count, String noun);

  /// No description provided for @confirmTitleBin.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan {count} item ke Recycle Bin?'**
  String confirmTitleBin(int count);

  /// No description provided for @confirmTitleClean.
  ///
  /// In id, this message translates to:
  /// **'Bersihkan {count} item?'**
  String confirmTitleClean(int count);

  /// No description provided for @confirmBodyBin.
  ///
  /// In id, this message translates to:
  /// **'Total {size}. Anda dapat memulihkannya dari Recycle Bin.'**
  String confirmBodyBin(String size);

  /// No description provided for @confirmBodyMixed.
  ///
  /// In id, this message translates to:
  /// **'Total {size}. {count} item adalah cache yang dihapus langsung (dibuat ulang otomatis oleh program). Sisanya masuk Recycle Bin.'**
  String confirmBodyMixed(String size, int count);

  /// No description provided for @confirmShowList.
  ///
  /// In id, this message translates to:
  /// **'Lihat daftar'**
  String get confirmShowList;

  /// No description provided for @confirmHideList.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan daftar'**
  String get confirmHideList;

  /// No description provided for @confirmReviewed.
  ///
  /// In id, this message translates to:
  /// **'Saya sudah meninjau daftar'**
  String get confirmReviewed;

  /// No description provided for @confirmReviewedHint.
  ///
  /// In id, this message translates to:
  /// **'Total di atas 1 GB, jadi perlu konfirmasi tambahan.'**
  String get confirmReviewedHint;

  /// No description provided for @confirmMove.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan'**
  String get confirmMove;

  /// No description provided for @confirmDone.
  ///
  /// In id, this message translates to:
  /// **'{count} item diproses ({size}).'**
  String confirmDone(int count, String size);

  /// No description provided for @confirmFailedSuffix.
  ///
  /// In id, this message translates to:
  /// **' {count} gagal.'**
  String confirmFailedSuffix(int count);

  /// No description provided for @junkTitle.
  ///
  /// In id, this message translates to:
  /// **'Sampah sistem'**
  String get junkTitle;

  /// No description provided for @junkSubtitleIdle.
  ///
  /// In id, this message translates to:
  /// **'Cache, file sementara, dan installer lama'**
  String get junkSubtitleIdle;

  /// No description provided for @junkSubtitleScanned.
  ///
  /// In id, this message translates to:
  /// **'{size} dapat dibersihkan'**
  String junkSubtitleScanned(String size);

  /// No description provided for @junkPressScan.
  ///
  /// In id, this message translates to:
  /// **'Tekan Pindai untuk mencari sampah.'**
  String get junkPressScan;

  /// No description provided for @junkScanning.
  ///
  /// In id, this message translates to:
  /// **'Memindai...'**
  String get junkScanning;

  /// No description provided for @junkNothing.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada yang perlu dibersihkan.'**
  String get junkNothing;

  /// No description provided for @badgeAdmin.
  ///
  /// In id, this message translates to:
  /// **'Perlu admin'**
  String get badgeAdmin;

  /// No description provided for @badgePermanent.
  ///
  /// In id, this message translates to:
  /// **'Permanen'**
  String get badgePermanent;

  /// No description provided for @badgeRecycle.
  ///
  /// In id, this message translates to:
  /// **'Recycle Bin'**
  String get badgeRecycle;

  /// No description provided for @badgeSafe.
  ///
  /// In id, this message translates to:
  /// **'Aman'**
  String get badgeSafe;

  /// No description provided for @jUserTempName.
  ///
  /// In id, this message translates to:
  /// **'File sementara pengguna'**
  String get jUserTempName;

  /// No description provided for @jUserTempDesc.
  ///
  /// In id, this message translates to:
  /// **'Folder Temp milik akun Anda. File yang baru diubah dilewati.'**
  String get jUserTempDesc;

  /// No description provided for @jChromeName.
  ///
  /// In id, this message translates to:
  /// **'Cache Google Chrome'**
  String get jChromeName;

  /// No description provided for @jChromeDesc.
  ///
  /// In id, this message translates to:
  /// **'Cache halaman web. Chrome membuatnya lagi saat dibutuhkan.'**
  String get jChromeDesc;

  /// No description provided for @jEdgeName.
  ///
  /// In id, this message translates to:
  /// **'Cache Microsoft Edge'**
  String get jEdgeName;

  /// No description provided for @jEdgeDesc.
  ///
  /// In id, this message translates to:
  /// **'Cache halaman web Edge. Dibuat ulang otomatis.'**
  String get jEdgeDesc;

  /// No description provided for @jThumbName.
  ///
  /// In id, this message translates to:
  /// **'Cache thumbnail'**
  String get jThumbName;

  /// No description provided for @jThumbDesc.
  ///
  /// In id, this message translates to:
  /// **'Gambar mini Explorer. Dibuat ulang saat folder dibuka.'**
  String get jThumbDesc;

  /// No description provided for @jCrashName.
  ///
  /// In id, this message translates to:
  /// **'Laporan crash lama'**
  String get jCrashName;

  /// No description provided for @jCrashDesc.
  ///
  /// In id, this message translates to:
  /// **'File .dmp dari aplikasi yang pernah crash.'**
  String get jCrashDesc;

  /// No description provided for @jWinTempName.
  ///
  /// In id, this message translates to:
  /// **'Temp Windows'**
  String get jWinTempName;

  /// No description provided for @jWinTempDesc.
  ///
  /// In id, this message translates to:
  /// **'Folder Temp sistem. Perlu hak administrator.'**
  String get jWinTempDesc;

  /// No description provided for @jWinUpdateName.
  ///
  /// In id, this message translates to:
  /// **'Cache Windows Update'**
  String get jWinUpdateName;

  /// No description provided for @jWinUpdateDesc.
  ///
  /// In id, this message translates to:
  /// **'Paket pembaruan yang sudah terpasang. Perlu hak administrator.'**
  String get jWinUpdateDesc;

  /// No description provided for @jRecycleName.
  ///
  /// In id, this message translates to:
  /// **'Recycle Bin'**
  String get jRecycleName;

  /// No description provided for @jRecycleDesc.
  ///
  /// In id, this message translates to:
  /// **'File yang sudah Anda hapus sebelumnya. Mengosongkan ini permanen.'**
  String get jRecycleDesc;

  /// No description provided for @jDownloadsName.
  ///
  /// In id, this message translates to:
  /// **'Installer dan unduhan lama'**
  String get jDownloadsName;

  /// No description provided for @jDownloadsDesc.
  ///
  /// In id, this message translates to:
  /// **'File .exe, .msi, .zip, .iso, .7z, .rar di Downloads yang tidak disentuh {days} hari. Masuk Recycle Bin.'**
  String jDownloadsDesc(int days);

  /// No description provided for @devTitle.
  ///
  /// In id, this message translates to:
  /// **'Proyek dev'**
  String get devTitle;

  /// No description provided for @devSubtitleIdle.
  ///
  /// In id, this message translates to:
  /// **'node_modules, build, .dart_tool, target, dan sejenisnya'**
  String get devSubtitleIdle;

  /// No description provided for @devSubtitleScanned.
  ///
  /// In id, this message translates to:
  /// **'{count} folder, {size} aman dibersihkan'**
  String devSubtitleScanned(int count, String size);

  /// No description provided for @devAddRootsHint.
  ///
  /// In id, this message translates to:
  /// **'Tambah folder tempat proyek Anda berada.'**
  String get devAddRootsHint;

  /// No description provided for @devPickConfirm.
  ///
  /// In id, this message translates to:
  /// **'Pilih folder proyek'**
  String get devPickConfirm;

  /// No description provided for @devPressScan.
  ///
  /// In id, this message translates to:
  /// **'Tekan Pindai untuk mencari folder build.'**
  String get devPressScan;

  /// No description provided for @devScanning.
  ///
  /// In id, this message translates to:
  /// **'Memindai proyek...'**
  String get devScanning;

  /// No description provided for @devNothing.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada folder yang perlu dibersihkan di sini.'**
  String get devNothing;

  /// No description provided for @devSelectSafe.
  ///
  /// In id, this message translates to:
  /// **'Pilih semua yang aman'**
  String get devSelectSafe;

  /// No description provided for @devDirty.
  ///
  /// In id, this message translates to:
  /// **'Ada perubahan belum commit'**
  String get devDirty;

  /// No description provided for @devUnknown.
  ///
  /// In id, this message translates to:
  /// **'Status git tidak diketahui'**
  String get devUnknown;

  /// No description provided for @devRegenerate.
  ///
  /// In id, this message translates to:
  /// **'Dibuat ulang dengan: {hint} · diubah {date}'**
  String devRegenerate(String hint, String date);

  /// No description provided for @largeTitle.
  ///
  /// In id, this message translates to:
  /// **'File besar'**
  String get largeTitle;

  /// No description provided for @largeEmpty.
  ///
  /// In id, this message translates to:
  /// **'Pindai folder dulu untuk melihat file terbesar.'**
  String get largeEmpty;

  /// No description provided for @largeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'{files} file dari {roots} folder'**
  String largeSubtitle(int files, int roots);

  /// No description provided for @viewList.
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get viewList;

  /// No description provided for @viewTreemap.
  ///
  /// In id, this message translates to:
  /// **'Treemap'**
  String get viewTreemap;

  /// No description provided for @view3d.
  ///
  /// In id, this message translates to:
  /// **'3D'**
  String get view3d;

  /// No description provided for @view3dHint.
  ///
  /// In id, this message translates to:
  /// **'Geser untuk memutar. Klik balok untuk membuka.'**
  String get view3dHint;

  /// No description provided for @view3dReset.
  ///
  /// In id, this message translates to:
  /// **'Atur ulang tampilan'**
  String get view3dReset;

  /// No description provided for @showInExplorer.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan di Explorer'**
  String get showInExplorer;

  /// No description provided for @treeAll.
  ///
  /// In id, this message translates to:
  /// **'Semua ({size})'**
  String treeAll(String size);

  /// No description provided for @treeEmptyFolder.
  ///
  /// In id, this message translates to:
  /// **'Folder ini kosong.'**
  String get treeEmptyFolder;

  /// No description provided for @treeOthers.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get treeOthers;

  /// No description provided for @treeLoose.
  ///
  /// In id, this message translates to:
  /// **'File di folder ini'**
  String get treeLoose;

  /// No description provided for @treeClickOpen.
  ///
  /// In id, this message translates to:
  /// **'Klik untuk membuka'**
  String get treeClickOpen;

  /// No description provided for @kindVideo.
  ///
  /// In id, this message translates to:
  /// **'Video'**
  String get kindVideo;

  /// No description provided for @kindArchive.
  ///
  /// In id, this message translates to:
  /// **'Arsip'**
  String get kindArchive;

  /// No description provided for @kindDisk.
  ///
  /// In id, this message translates to:
  /// **'Image disk'**
  String get kindDisk;

  /// No description provided for @kindOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get kindOther;

  /// No description provided for @historyTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get historyTitle;

  /// No description provided for @historyTotal.
  ///
  /// In id, this message translates to:
  /// **'Total dihemat: {size}'**
  String historyTotal(String size);

  /// No description provided for @openRecycleBin.
  ///
  /// In id, this message translates to:
  /// **'Buka Recycle Bin'**
  String get openRecycleBin;

  /// No description provided for @historyClear.
  ///
  /// In id, this message translates to:
  /// **'Hapus riwayat'**
  String get historyClear;

  /// No description provided for @historyClearTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus riwayat?'**
  String get historyClearTitle;

  /// No description provided for @historyClearBody.
  ///
  /// In id, this message translates to:
  /// **'Hanya catatan riwayat yang dihapus. File di Recycle Bin tidak terpengaruh.'**
  String get historyClearBody;

  /// No description provided for @historyEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat pembersihan.'**
  String get historyEmpty;

  /// No description provided for @modeSimulation.
  ///
  /// In id, this message translates to:
  /// **'Simulasi'**
  String get modeSimulation;

  /// No description provided for @modeClean.
  ///
  /// In id, this message translates to:
  /// **'Bersih'**
  String get modeClean;

  /// No description provided for @historyItems.
  ///
  /// In id, this message translates to:
  /// **'{count} item · {size}'**
  String historyItems(int count, String size);

  /// No description provided for @homeTitle.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Hanya membaca saat memindai. Tidak ada file yang dihapus tanpa persetujuan Anda.'**
  String get homeSubtitle;

  /// No description provided for @quickScan.
  ///
  /// In id, this message translates to:
  /// **'Pindai Cepat'**
  String get quickScan;

  /// No description provided for @quickScanning.
  ///
  /// In id, this message translates to:
  /// **'Memindai...'**
  String get quickScanning;

  /// No description provided for @quickScanHint.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa sampah sistem, folder proyek dev, dan duplikat di folder pengguna.'**
  String get quickScanHint;

  /// No description provided for @categoriesHeading.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get categoriesHeading;

  /// No description provided for @notScanned.
  ///
  /// In id, this message translates to:
  /// **'Belum dipindai'**
  String get notScanned;

  /// No description provided for @catDownloads.
  ///
  /// In id, this message translates to:
  /// **'Unduhan lama'**
  String get catDownloads;

  /// No description provided for @driveName.
  ///
  /// In id, this message translates to:
  /// **'Drive {letter}:'**
  String driveName(String letter);

  /// No description provided for @driveFree.
  ///
  /// In id, this message translates to:
  /// **'{free} bebas dari {total}'**
  String driveFree(String free, String total);

  /// No description provided for @groupsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} grup'**
  String groupsCount(int count);

  /// No description provided for @foldersCount.
  ///
  /// In id, this message translates to:
  /// **'{count} folder'**
  String foldersCount(int count);

  /// No description provided for @filesCount.
  ///
  /// In id, this message translates to:
  /// **'{count} file'**
  String filesCount(int count);

  /// No description provided for @setTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get setTitle;

  /// No description provided for @setExclTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengecualian folder'**
  String get setExclTitle;

  /// No description provided for @setExclSub.
  ///
  /// In id, this message translates to:
  /// **'Folder di daftar ini tidak pernah dipindai atau dibersihkan.'**
  String get setExclSub;

  /// No description provided for @setExclPick.
  ///
  /// In id, this message translates to:
  /// **'Kecualikan folder'**
  String get setExclPick;

  /// No description provided for @setExclNone.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pengecualian.'**
  String get setExclNone;

  /// No description provided for @setExclRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus pengecualian'**
  String get setExclRemove;

  /// No description provided for @setThresholds.
  ///
  /// In id, this message translates to:
  /// **'Ambang pemindaian'**
  String get setThresholds;

  /// No description provided for @setDownloadAge.
  ///
  /// In id, this message translates to:
  /// **'Unduhan dianggap lama setelah'**
  String get setDownloadAge;

  /// No description provided for @setDays.
  ///
  /// In id, this message translates to:
  /// **'{count} hari'**
  String setDays(int count);

  /// No description provided for @setMinSize.
  ///
  /// In id, this message translates to:
  /// **'Abaikan file lebih kecil dari'**
  String get setMinSize;

  /// No description provided for @setNoLimit.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada batas'**
  String get setNoLimit;

  /// No description provided for @setDisplay.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get setDisplay;

  /// No description provided for @setLanguage.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get setLanguage;

  /// No description provided for @setTheme.
  ///
  /// In id, this message translates to:
  /// **'Tema'**
  String get setTheme;

  /// No description provided for @themeSystem.
  ///
  /// In id, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get themeDark;

  /// No description provided for @setData.
  ///
  /// In id, this message translates to:
  /// **'Data'**
  String get setData;

  /// No description provided for @setCacheLabel.
  ///
  /// In id, this message translates to:
  /// **'Cache hash (mempercepat pemindaian ulang)'**
  String get setCacheLabel;

  /// No description provided for @setCacheClear.
  ///
  /// In id, this message translates to:
  /// **'Hapus cache hash'**
  String get setCacheClear;

  /// No description provided for @setCacheCleared.
  ///
  /// In id, this message translates to:
  /// **'Cache hash dihapus ({count} entri).'**
  String setCacheCleared(int count);

  /// No description provided for @blockSystem.
  ///
  /// In id, this message translates to:
  /// **'Folder sistem dilindungi'**
  String get blockSystem;

  /// No description provided for @blockExcluded.
  ///
  /// In id, this message translates to:
  /// **'Folder ada di daftar pengecualian'**
  String get blockExcluded;

  /// No description provided for @blockEmpty.
  ///
  /// In id, this message translates to:
  /// **'Path kosong'**
  String get blockEmpty;

  /// No description provided for @blockRelative.
  ///
  /// In id, this message translates to:
  /// **'Path harus absolut'**
  String get blockRelative;

  /// No description provided for @blockDots.
  ///
  /// In id, this message translates to:
  /// **'Path mengandung ..'**
  String get blockDots;

  /// No description provided for @blockLink.
  ///
  /// In id, this message translates to:
  /// **'Link menunjuk ke lokasi terlarang'**
  String get blockLink;

  /// No description provided for @blockOutside.
  ///
  /// In id, this message translates to:
  /// **'Path keluar dari folder yang dipindai'**
  String get blockOutside;

  /// No description provided for @blockMissing.
  ///
  /// In id, this message translates to:
  /// **'File sudah tidak ada'**
  String get blockMissing;

  /// No description provided for @updateAvailable.
  ///
  /// In id, this message translates to:
  /// **'Versi baru {version} tersedia.'**
  String updateAvailable(String version);

  /// No description provided for @updateInstall.
  ///
  /// In id, this message translates to:
  /// **'Perbarui sekarang'**
  String get updateInstall;

  /// No description provided for @updateDownloading.
  ///
  /// In id, this message translates to:
  /// **'Mengunduh {percent}%'**
  String updateDownloading(int percent);

  /// No description provided for @updateBusy.
  ///
  /// In id, this message translates to:
  /// **'Tunggu pindai atau pembersihan selesai, lalu coba lagi.'**
  String get updateBusy;

  /// No description provided for @updateInstallFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui: {message}'**
  String updateInstallFailed(String message);

  /// No description provided for @updateOpen.
  ///
  /// In id, this message translates to:
  /// **'Buka halaman unduhan'**
  String get updateOpen;

  /// No description provided for @setUpdates.
  ///
  /// In id, this message translates to:
  /// **'Pembaruan'**
  String get setUpdates;

  /// No description provided for @setUpdateCurrent.
  ///
  /// In id, this message translates to:
  /// **'Versi terpasang: {version}'**
  String setUpdateCurrent(String version);

  /// No description provided for @setUpdateCheck.
  ///
  /// In id, this message translates to:
  /// **'Cek versi baru'**
  String get setUpdateCheck;

  /// No description provided for @setUpdateChecking.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa...'**
  String get setUpdateChecking;

  /// No description provided for @setUpdateUpToDate.
  ///
  /// In id, this message translates to:
  /// **'Sudah versi terbaru.'**
  String get setUpdateUpToDate;

  /// No description provided for @setUpdateFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memeriksa: {message}'**
  String setUpdateFailed(String message);

  /// No description provided for @setUpdateAuto.
  ///
  /// In id, this message translates to:
  /// **'Cek otomatis saat aplikasi dibuka'**
  String get setUpdateAuto;

  /// No description provided for @setUpdatePrivacy.
  ///
  /// In id, this message translates to:
  /// **'Hanya meminta info rilis terbaru dari GitHub. Tidak ada data dikirim. Installer baru diunduh hanya saat kamu menekan Perbarui.'**
  String get setUpdatePrivacy;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
