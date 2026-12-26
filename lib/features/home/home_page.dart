import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/drives.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import '../dev/dev_controller.dart';
import '../junk/junk_controller.dart';
import '../scan/scan_controller.dart';
import '../shell/app_shell.dart';

/// Folders a quick scan checks for duplicates when the user has not chosen any.
List<String> defaultQuickRoots({Map<String, String>? env}) {
  final e = env ?? Platform.environment;
  final home = e['USERPROFILE'];
  if (home == null) return const [];
  return [
    for (final name in ['Downloads', 'Documents', 'Pictures', 'Videos', 'Desktop'])
      if (Directory('$home\\$name').existsSync()) '$home\\$name',
  ];
}

final quickScanRunningProvider = NotifierProvider<_Flag, bool>(_Flag.new);

class _Flag extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool v) => state = v;
}

/// Runs junk, dev folder and duplicate scans together. All of them only read.
Future<void> runQuickScan(WidgetRef ref) async {
  if (ref.read(quickScanRunningProvider)) return;
  // Read everything up front: the page may be gone before the scans finish.
  final running = ref.read(quickScanRunningProvider.notifier);
  final junk = ref.read(junkControllerProvider.notifier);
  final dev = ref.read(devControllerProvider.notifier);
  running.set(true);
  try {
    final scan = ref.read(scanControllerProvider.notifier);
    if (ref.read(scanControllerProvider).roots.isEmpty) {
      for (final r in defaultQuickRoots()) {
        scan.addRoot(r);
      }
    }
    scan.start();
    await Future.wait([junk.scan(), dev.scan()]);
  } finally {
    running.set(false);
  }
}

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late final List<DriveInfo> _drives = listFixedDrives();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final c = context.colors;
    final running = ref.watch(quickScanRunningProvider);
    final scan = ref.watch(scanControllerProvider);
    final junk = ref.watch(junkControllerProvider);
    final dev = ref.watch(devControllerProvider);
    final scanning = running || scan.phase == ScanPhase.scanning;

    final dups = scan.phase == ScanPhase.done ? formatBytes(scan.totalWasted) : null;
    final downloads = junk.byId(oldDownloadsId);

    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        Text(l.homeTitle, style: theme.textTheme.headlineLarge),
        const SizedBox(height: 4),
        Text(l.homeSubtitle, style: theme.textTheme.bodySmall),
        const SizedBox(height: 24),
        if (_drives.isNotEmpty)
          Wrap(spacing: 12, runSpacing: 12, children: [
            for (final d in _drives) _DriveCard(drive: d),
          ]),
        const SizedBox(height: 24),
        Row(children: [
          FilledButton.icon(
            onPressed: scanning ? null : () => runQuickScan(ref),
            icon: scanning
                ? const SizedBox(
                    width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.bolt),
            label: Text(scanning ? l.quickScanning : l.quickScan),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(l.quickScanHint, style: theme.textTheme.bodySmall)),
        ]),
        if (scan.phase == ScanPhase.scanning) ...[
          const SizedBox(height: 12),
          LinearProgressIndicator(
              value: scan.stage != 'walk' && scan.total > 0 ? scan.done / scan.total : null),
        ],
        const SizedBox(height: 24),
        Text(l.categoriesHeading, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, children: [
          _CategoryCard(
            icon: Icons.copy_all_outlined,
            title: l.navDuplicates,
            value: dups,
            detail: scan.phase == ScanPhase.done ? l.groupsCount(scan.groups.length) : null,
            onTap: () => ref.read(navProvider.notifier).go('duplicates'),
          ),
          _CategoryCard(
            icon: Icons.delete_sweep_outlined,
            title: l.junkTitle,
            value: junk.scanned
                ? formatBytes(junk.totalBytes - (downloads?.totalBytes ?? 0))
                : null,
            onTap: () => ref.read(navProvider.notifier).go('junk'),
          ),
          _CategoryCard(
            icon: Icons.code,
            title: l.devTitle,
            value: dev.scanned ? formatBytes(dev.totalBytes) : null,
            detail: dev.scanned ? l.foldersCount(dev.folders.length) : null,
            onTap: () => ref.read(navProvider.notifier).go('dev'),
          ),
          _CategoryCard(
            icon: Icons.download_outlined,
            title: l.catDownloads,
            value: downloads == null ? null : formatBytes(downloads.totalBytes),
            detail: downloads == null ? null : l.filesCount(downloads.items.length),
            onTap: () => ref.read(navProvider.notifier).go('junk'),
          ),
          _CategoryCard(
            icon: Icons.pie_chart_outline,
            title: l.largeTitle,
            value: scan.phase == ScanPhase.done && scan.files.isNotEmpty
                ? formatBytes(scan.files.fold<int>(0, (a, f) => a + f.size))
                : null,
            detail: scan.phase == ScanPhase.done ? l.filesCount(scan.files.length) : null,
            onTap: () => ref.read(navProvider.notifier).go('large'),
          ),
        ]),
        if (scan.skipped.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(children: [
            Icon(Icons.info_outline, size: 16, color: c.warning),
            const SizedBox(width: 6),
            Text(l.scanSkipped(scan.skipped.length), style: theme.textTheme.bodySmall),
          ]),
        ],
      ],
    );
  }
}

class _DriveCard extends StatelessWidget {
  const _DriveCard({required this.drive});

  final DriveInfo drive;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final nearlyFull = drive.usedFraction > 0.9;
    return SizedBox(
      width: 260,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.storage_outlined, size: 20, color: c.textMuted),
              const SizedBox(width: 8),
              Text(l.driveName(drive.letter), style: Theme.of(context).textTheme.titleMedium),
            ]),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: drive.usedFraction,
                minHeight: 8,
                color: nearlyFull ? c.warning : c.primary,
                backgroundColor: c.surfaceAlt,
              ),
            ),
            const SizedBox(height: 8),
            Text(l.driveFree(formatBytes(drive.free), formatBytes(drive.total)),
                style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String? value;
  final String? detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final theme = Theme.of(context);
    return SizedBox(
      width: 200,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: c.primary),
              const SizedBox(height: 12),
              Text(title, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(value ?? l.notScanned,
                  style: value == null
                      ? theme.textTheme.bodySmall
                      : theme.textTheme.titleLarge),
              if (detail != null) Text(detail!, style: theme.textTheme.bodySmall),
            ]),
          ),
        ),
      ),
    );
  }
}
