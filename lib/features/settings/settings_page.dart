import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../shared/format.dart';
import '../../shared/theme.dart';
import 'settings_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final ctl = ref.read(settingsProvider.notifier);
    final exclusions = ref.watch(exclusionsProvider);
    final theme = Theme.of(context);
    final c = context.colors;

    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        Text('Pengaturan', style: theme.textTheme.headlineLarge),
        const SizedBox(height: 24),
        _Section(
          title: 'Pengecualian folder',
          subtitle: 'Folder di daftar ini tidak pernah dipindai atau dibersihkan.',
          trailing: OutlinedButton.icon(
            onPressed: () async {
              final dir = await getDirectoryPath(confirmButtonText: 'Kecualikan folder');
              if (dir != null) ref.read(exclusionsProvider.notifier).add(dir);
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Tambah'),
          ),
          child: exclusions.isEmpty
              ? Text('Belum ada pengecualian.', style: theme.textTheme.bodySmall)
              : Column(children: [
                  for (final e in exclusions)
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.block, size: 18, color: c.textMuted),
                      title: Text(e, style: monoStyle(context)),
                      trailing: IconButton(
                        tooltip: 'Hapus pengecualian',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => ref.read(exclusionsProvider.notifier).remove(e),
                      ),
                    ),
                ]),
        ),
        _Section(
          title: 'Ambang pemindaian',
          child: Column(children: [
            _Row(
              label: 'Unduhan dianggap lama setelah',
              child: DropdownButton<int>(
                value: downloadDayOptions.contains(settings.downloadDays)
                    ? settings.downloadDays
                    : null,
                items: [
                  for (final d in downloadDayOptions)
                    DropdownMenuItem(value: d, child: Text('$d hari')),
                ],
                onChanged: (v) {
                  if (v != null) ctl.setDownloadDays(v);
                },
              ),
            ),
            _Row(
              label: 'Abaikan file lebih kecil dari',
              child: DropdownButton<int>(
                value: minSizeOptions.contains(settings.minSizeBytes)
                    ? settings.minSizeBytes
                    : null,
                items: [
                  for (final b in minSizeOptions)
                    DropdownMenuItem(
                        value: b, child: Text(b == 1 ? 'Tidak ada batas' : formatBytes(b))),
                ],
                onChanged: (v) {
                  if (v != null) ctl.setMinSize(v);
                },
              ),
            ),
          ]),
        ),
        _Section(
          title: 'Tampilan',
          child: Column(children: [
            _Row(
              label: 'Bahasa',
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'id', label: Text('Indonesia')),
                  ButtonSegment(value: 'en', label: Text('English')),
                ],
                selected: {settings.languageCode},
                onSelectionChanged: (v) => ctl.setLanguage(v.first),
              ),
            ),
            _Row(
              label: 'Tema',
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('Sistem')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Terang')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Gelap')),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (v) => ctl.setThemeMode(v.first),
              ),
            ),
          ]),
        ),
        _Section(
          title: 'Data',
          child: _Row(
            label: 'Cache hash (mempercepat pemindaian ulang)',
            child: OutlinedButton(
              onPressed: () {
                final db = ref.read(databaseProvider);
                final n = db.cacheCount;
                db.clearHashCache();
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Cache hash dihapus ($n entri).')));
              },
              child: const Text('Hapus cache hash'),
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  if (subtitle != null) Text(subtitle!, style: theme.textTheme.bodySmall),
                ]),
              ),
              ?trailing,
            ]),
            const SizedBox(height: 12),
            child,
          ]),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(child: Text(label)),
          child,
        ]),
      );
}
