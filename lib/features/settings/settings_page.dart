import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/update/update_checker.dart';
import '../../core/update/version.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import 'settings_controller.dart';
import '../update/update_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final settings = ref.watch(settingsProvider);
    final ctl = ref.read(settingsProvider.notifier);
    final exclusions = ref.watch(exclusionsProvider);
    final update = ref.watch(updateControllerProvider);
    final theme = Theme.of(context);
    final c = context.colors;

    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        Text(l.setTitle, style: theme.textTheme.headlineLarge),
        const SizedBox(height: 24),
        _Section(
          title: l.setExclTitle,
          subtitle: l.setExclSub,
          trailing: OutlinedButton.icon(
            onPressed: () async {
              final dir = await getDirectoryPath(confirmButtonText: l.setExclPick);
              if (dir != null) ref.read(exclusionsProvider.notifier).add(dir);
            },
            icon: const Icon(Icons.add, size: 18),
            label: Text(l.actionAdd),
          ),
          child: exclusions.isEmpty
              ? Text(l.setExclNone, style: theme.textTheme.bodySmall)
              : Column(children: [
                  for (final e in exclusions)
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.block, size: 18, color: c.textMuted),
                      title: Text(e, style: monoStyle(context)),
                      trailing: IconButton(
                        tooltip: l.setExclRemove,
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => ref.read(exclusionsProvider.notifier).remove(e),
                      ),
                    ),
                ]),
        ),
        _Section(
          title: l.setThresholds,
          child: Column(children: [
            _Row(
              label: l.setDownloadAge,
              child: DropdownButton<int>(
                value: downloadDayOptions.contains(settings.downloadDays)
                    ? settings.downloadDays
                    : null,
                items: [
                  for (final d in downloadDayOptions)
                    DropdownMenuItem(value: d, child: Text(l.setDays(d))),
                ],
                onChanged: (v) {
                  if (v != null) ctl.setDownloadDays(v);
                },
              ),
            ),
            _Row(
              label: l.setMinSize,
              child: DropdownButton<int>(
                value: minSizeOptions.contains(settings.minSizeBytes)
                    ? settings.minSizeBytes
                    : null,
                items: [
                  for (final b in minSizeOptions)
                    DropdownMenuItem(
                        value: b, child: Text(b == 1 ? l.setNoLimit : formatBytes(b))),
                ],
                onChanged: (v) {
                  if (v != null) ctl.setMinSize(v);
                },
              ),
            ),
          ]),
        ),
        _Section(
          title: l.setDisplay,
          child: Column(children: [
            _Row(
              label: l.setLanguage,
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
              label: l.setTheme,
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(value: ThemeMode.system, label: Text(l.themeSystem)),
                  ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
                  ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (v) => ctl.setThemeMode(v.first),
              ),
            ),
          ]),
        ),
        _Section(
          title: l.setUpdates,
          subtitle: l.setUpdateCurrent(appVersion),
          trailing: OutlinedButton.icon(
            onPressed: update.checking
                ? null
                : ref.read(updateControllerProvider.notifier).checkNow,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(update.checking ? l.setUpdateChecking : l.setUpdateCheck),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (update.result case final r?)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: switch (r) {
                  UpToDate() => Text(l.setUpdateUpToDate),
                  UpdateFailed(:final message) => Text(l.setUpdateFailed(message),
                      style: TextStyle(color: c.danger)),
                  UpdateAvailable() => Row(children: [
                      Expanded(child: Text(l.updateAvailable(r.version))),
                      FilledButton(
                        onPressed: () => openReleaseUrl(r.pageUrl),
                        child: Text(l.updateOpen),
                      ),
                    ]),
                },
              ),
            _Row(
              label: l.setUpdateAuto,
              child: Switch(
                value: settings.autoUpdateCheck,
                onChanged: ctl.setAutoUpdateCheck,
              ),
            ),
            Text(l.setUpdatePrivacy, style: theme.textTheme.bodySmall),
          ]),
        ),
        _Section(
          title: l.setData,
          child: _Row(
            label: l.setCacheLabel,
            child: OutlinedButton(
              onPressed: () {
                final db = ref.read(databaseProvider);
                final n = db.cacheCount;
                db.clearHashCache();
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l.setCacheCleared(n))));
              },
              child: Text(l.setCacheClear),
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
