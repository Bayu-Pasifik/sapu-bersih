// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'SapuBersih';

  @override
  String get navHome => 'Home';

  @override
  String get navDuplicates => 'Duplicates';

  @override
  String get navJunk => 'Junk';

  @override
  String get navDev => 'Dev projects';

  @override
  String get navLarge => 'Large files';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get errorBanner =>
      'An unexpected error occurred. Details are saved in the log.';

  @override
  String get openLogFolder => 'Open log folder';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionScan => 'Scan';

  @override
  String get actionRescan => 'Scan again';

  @override
  String get actionAddFolder => 'Add folder';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionRemoveFromList => 'Remove from list';

  @override
  String get simulation => 'Simulation';

  @override
  String get scanTitle => 'Scan folders';

  @override
  String get scanSubtitle => 'Read-only. Nothing is deleted while scanning.';

  @override
  String get scanFoldersHeading => 'Folders to scan';

  @override
  String get scanNoFolders => 'No folders yet. Add one to start.';

  @override
  String get scanStartHint => 'Looks for duplicate files in the folders above.';

  @override
  String get scanPickConfirm => 'Choose folder';

  @override
  String progWalk(int count) {
    return 'Reading folders: $count files found';
  }

  @override
  String progPartial(int done, int total) {
    return 'Comparing file starts: $done of $total';
  }

  @override
  String progFull(int done, int total) {
    return 'Checking full contents: $done of $total';
  }

  @override
  String get progGeneric => 'Scanning...';

  @override
  String get scanDone => 'Scan complete';

  @override
  String get scanCancelled => 'Scan cancelled';

  @override
  String scanFilesChecked(int count) {
    return '$count files checked.';
  }

  @override
  String get scanNoDuplicates => 'No duplicates found.';

  @override
  String scanDuplicatesFound(int groups, String size) {
    return '$groups duplicate groups, $size can be saved.';
  }

  @override
  String scanSkipped(int count) {
    return '$count folders skipped (access denied).';
  }

  @override
  String get scanViewDuplicates => 'View duplicates';

  @override
  String scanFailed(String error) {
    return 'Scan failed: $error';
  }

  @override
  String get dupTitle => 'Duplicates';

  @override
  String dupSummary(int groups, String size) {
    return '$groups groups, $size can be saved';
  }

  @override
  String get dupAutoSelect => 'Auto-select';

  @override
  String get keepNewest => 'Keep the newest';

  @override
  String get keepOldest => 'Keep the oldest';

  @override
  String get keepShortest => 'Keep the shortest path';

  @override
  String get dupRescan => 'Change folders / scan again';

  @override
  String get dupClearSelection => 'Clear selection';

  @override
  String dupCopies(int count, String size) {
    return '$count copies · $size each';
  }

  @override
  String dupMarked(int count) {
    return '$count selected';
  }

  @override
  String get dupKept => 'Kept';

  @override
  String get dupKeepOne => 'At least one copy must be kept.';

  @override
  String fileModified(String size, String date) {
    return '$size · modified $date';
  }

  @override
  String get nounFile => 'files';

  @override
  String get nounCategory => 'categories';

  @override
  String get nounFolder => 'folders';

  @override
  String barNoneSelected(String noun) {
    return 'No $noun selected';
  }

  @override
  String barSelected(int count, String noun, String size) {
    return '$count $noun selected · $size';
  }

  @override
  String barProcessed(int count, String noun, String size) {
    return '$count $noun processed, $size freed';
  }

  @override
  String barFailedSuffix(int count) {
    return ', $count failed (in use by another program or needs admin)';
  }

  @override
  String barSimResult(int count, String noun, String size) {
    return 'Simulation: $count $noun would be processed ($size). Nothing changed.';
  }

  @override
  String barSimulate(int count, String noun) {
    return 'Simulate $count $noun';
  }

  @override
  String barClean(int count, String noun) {
    return 'Clean $count $noun';
  }

  @override
  String confirmTitleBin(int count) {
    return 'Move $count items to the Recycle Bin?';
  }

  @override
  String confirmTitleClean(int count) {
    return 'Clean $count items?';
  }

  @override
  String confirmBodyBin(String size) {
    return 'Total $size. You can restore them from the Recycle Bin.';
  }

  @override
  String confirmBodyMixed(String size, int count) {
    return 'Total $size. $count items are caches deleted directly (programs recreate them). The rest go to the Recycle Bin.';
  }

  @override
  String get confirmShowList => 'Show list';

  @override
  String get confirmHideList => 'Hide list';

  @override
  String get confirmReviewed => 'I have reviewed the list';

  @override
  String get confirmReviewedHint =>
      'The total is above 1 GB, so an extra confirmation is needed.';

  @override
  String get confirmMove => 'Move';

  @override
  String confirmDone(int count, String size) {
    return '$count items processed ($size).';
  }

  @override
  String confirmFailedSuffix(int count) {
    return ' $count failed.';
  }

  @override
  String get junkTitle => 'System junk';

  @override
  String get junkSubtitleIdle => 'Caches, temporary files and old installers';

  @override
  String junkSubtitleScanned(String size) {
    return '$size can be cleaned';
  }

  @override
  String get junkPressScan => 'Press Scan to look for junk.';

  @override
  String get junkScanning => 'Scanning...';

  @override
  String get junkNothing => 'Nothing to clean here.';

  @override
  String get badgeAdmin => 'Needs admin';

  @override
  String get badgePermanent => 'Permanent';

  @override
  String get badgeRecycle => 'Recycle Bin';

  @override
  String get badgeSafe => 'Safe';

  @override
  String get jUserTempName => 'User temporary files';

  @override
  String get jUserTempDesc =>
      'Your account\'s Temp folder. Recently changed files are skipped.';

  @override
  String get jChromeName => 'Google Chrome cache';

  @override
  String get jChromeDesc => 'Web page cache. Chrome rebuilds it when needed.';

  @override
  String get jEdgeName => 'Microsoft Edge cache';

  @override
  String get jEdgeDesc => 'Edge web page cache. Rebuilt automatically.';

  @override
  String get jThumbName => 'Thumbnail cache';

  @override
  String get jThumbDesc =>
      'Explorer thumbnails. Rebuilt when a folder is opened.';

  @override
  String get jCrashName => 'Old crash reports';

  @override
  String get jCrashDesc => '.dmp files from apps that crashed.';

  @override
  String get jWinTempName => 'Windows Temp';

  @override
  String get jWinTempDesc => 'System Temp folder. Needs administrator rights.';

  @override
  String get jWinUpdateName => 'Windows Update cache';

  @override
  String get jWinUpdateDesc =>
      'Update packages already installed. Needs administrator rights.';

  @override
  String get jRecycleName => 'Recycle Bin';

  @override
  String get jRecycleDesc =>
      'Files you deleted earlier. Emptying it is permanent.';

  @override
  String get jDownloadsName => 'Old installers and downloads';

  @override
  String jDownloadsDesc(int days) {
    return '.exe, .msi, .zip, .iso, .7z, .rar files in Downloads untouched for $days days. Goes to the Recycle Bin.';
  }

  @override
  String get devTitle => 'Dev projects';

  @override
  String get devSubtitleIdle =>
      'node_modules, build, .dart_tool, target and similar';

  @override
  String devSubtitleScanned(int count, String size) {
    return '$count folders, $size safe to clean';
  }

  @override
  String get devAddRootsHint => 'Add the folders where your projects live.';

  @override
  String get devPickConfirm => 'Choose project folder';

  @override
  String get devPressScan => 'Press Scan to look for build folders.';

  @override
  String get devScanning => 'Scanning projects...';

  @override
  String get devNothing => 'No folders to clean here.';

  @override
  String get devSelectSafe => 'Select all safe';

  @override
  String get devDirty => 'Has uncommitted changes';

  @override
  String get devUnknown => 'Git status unknown';

  @override
  String devRegenerate(String hint, String date) {
    return 'Recreate with: $hint · modified $date';
  }

  @override
  String get largeTitle => 'Large files';

  @override
  String get largeEmpty => 'Scan a folder first to see the largest files.';

  @override
  String largeSubtitle(int files, int roots) {
    return '$files files from $roots folders';
  }

  @override
  String get viewList => 'List';

  @override
  String get viewTreemap => 'Treemap';

  @override
  String get view3d => '3D';

  @override
  String get view3dHint => 'Drag to rotate. Click a block to open.';

  @override
  String get view3dReset => 'Reset view';

  @override
  String get showInExplorer => 'Show in Explorer';

  @override
  String treeAll(String size) {
    return 'All ($size)';
  }

  @override
  String get treeEmptyFolder => 'This folder is empty.';

  @override
  String get treeOthers => 'Others';

  @override
  String get treeLoose => 'Files in this folder';

  @override
  String get treeClickOpen => 'Click to open';

  @override
  String get kindVideo => 'Video';

  @override
  String get kindArchive => 'Archive';

  @override
  String get kindDisk => 'Disk image';

  @override
  String get kindOther => 'Other';

  @override
  String get historyTitle => 'History';

  @override
  String historyTotal(String size) {
    return 'Total saved: $size';
  }

  @override
  String get openRecycleBin => 'Open Recycle Bin';

  @override
  String get historyClear => 'Clear history';

  @override
  String get historyClearTitle => 'Clear history?';

  @override
  String get historyClearBody =>
      'Only the history records are removed. Files in the Recycle Bin are not affected.';

  @override
  String get historyEmpty => 'No cleaning history yet.';

  @override
  String get modeSimulation => 'Simulation';

  @override
  String get modeClean => 'Clean';

  @override
  String historyItems(int count, String size) {
    return '$count items · $size';
  }

  @override
  String get homeTitle => 'Home';

  @override
  String get homeSubtitle =>
      'Read-only while scanning. Nothing is deleted without your approval.';

  @override
  String get quickScan => 'Quick Scan';

  @override
  String get quickScanning => 'Scanning...';

  @override
  String get quickScanHint =>
      'Checks system junk, dev project folders and duplicates in your user folders.';

  @override
  String get categoriesHeading => 'Categories';

  @override
  String get notScanned => 'Not scanned yet';

  @override
  String get catDownloads => 'Old downloads';

  @override
  String driveName(String letter) {
    return 'Drive $letter:';
  }

  @override
  String driveFree(String free, String total) {
    return '$free free of $total';
  }

  @override
  String groupsCount(int count) {
    return '$count groups';
  }

  @override
  String foldersCount(int count) {
    return '$count folders';
  }

  @override
  String filesCount(int count) {
    return '$count files';
  }

  @override
  String get setTitle => 'Settings';

  @override
  String get setExclTitle => 'Excluded folders';

  @override
  String get setExclSub => 'Folders in this list are never scanned or cleaned.';

  @override
  String get setExclPick => 'Exclude folder';

  @override
  String get setExclNone => 'No exclusions yet.';

  @override
  String get setExclRemove => 'Remove exclusion';

  @override
  String get setThresholds => 'Scan thresholds';

  @override
  String get setDownloadAge => 'Downloads count as old after';

  @override
  String setDays(int count) {
    return '$count days';
  }

  @override
  String get setMinSize => 'Ignore files smaller than';

  @override
  String get setNoLimit => 'No limit';

  @override
  String get setDisplay => 'Appearance';

  @override
  String get setLanguage => 'Language';

  @override
  String get setTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get setData => 'Data';

  @override
  String get setCacheLabel => 'Hash cache (speeds up repeat scans)';

  @override
  String get setCacheClear => 'Clear hash cache';

  @override
  String setCacheCleared(int count) {
    return 'Hash cache cleared ($count entries).';
  }

  @override
  String get blockSystem => 'Protected system folder';

  @override
  String get blockExcluded => 'Folder is in the exclusion list';

  @override
  String get blockEmpty => 'Empty path';

  @override
  String get blockRelative => 'Path must be absolute';

  @override
  String get blockDots => 'Path contains ..';

  @override
  String get blockLink => 'Link points to a forbidden location';

  @override
  String get blockOutside => 'Path leaves the scanned folder';

  @override
  String get blockMissing => 'File no longer exists';

  @override
  String updateAvailable(String version) {
    return 'New version $version is available.';
  }

  @override
  String get updateInstall => 'Update now';

  @override
  String updateDownloading(int percent) {
    return 'Downloading $percent%';
  }

  @override
  String get updateBusy =>
      'Wait for the scan or cleaning to finish, then try again.';

  @override
  String updateInstallFailed(String message) {
    return 'Update failed: $message';
  }

  @override
  String get updateOpen => 'Open download page';

  @override
  String get setUpdates => 'Updates';

  @override
  String setUpdateCurrent(String version) {
    return 'Installed version: $version';
  }

  @override
  String get setUpdateCheck => 'Check for updates';

  @override
  String get setUpdateChecking => 'Checking...';

  @override
  String get setUpdateUpToDate => 'You have the latest version.';

  @override
  String setUpdateFailed(String message) {
    return 'Check failed: $message';
  }

  @override
  String get setUpdateAuto => 'Check automatically at start-up';

  @override
  String get setUpdatePrivacy =>
      'Only asks GitHub for the latest release info. No data is sent. A new installer is downloaded only when you press Update.';
}
