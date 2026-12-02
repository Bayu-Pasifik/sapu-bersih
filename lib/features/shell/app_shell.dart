import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_paths.dart';
import '../../core/error_state.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import '../cleanup/cleanup_common.dart';
import '../dev/dev_page.dart';
import '../duplicates/duplicates_page.dart';
import '../history/history_page.dart';
import '../home/home_page.dart';
import '../junk/junk_page.dart';
import '../large/large_page.dart';
import '../scan/scan_controller.dart';
import '../settings/settings_page.dart';
import '../update/update_banner.dart';

class Destination {
  const Destination(this.id, this.label, this.icon, this.builder);

  final String id;
  final String Function(AppLocalizations l) label;
  final IconData icon;
  final WidgetBuilder builder;
}

final destinations = <Destination>[
  Destination('home', (l) => l.navHome, Icons.home_outlined, (_) => const HomePage()),
  Destination('duplicates', (l) => l.navDuplicates, Icons.copy_all_outlined,
      (_) => const DuplicatesPage()),
  Destination('junk', (l) => l.navJunk, Icons.delete_sweep_outlined, (_) => const JunkPage()),
  Destination('dev', (l) => l.navDev, Icons.code, (_) => const DevPage()),
  Destination('large', (l) => l.navLarge, Icons.pie_chart_outline, (_) => const LargePage()),
  Destination('history', (l) => l.navHistory, Icons.history, (_) => const HistoryPage()),
  Destination('settings', (l) => l.navSettings, Icons.settings_outlined,
      (_) => const SettingsPage()),
];

final navProvider = NotifierProvider<NavController, String>(NavController.new);

class NavController extends Notifier<String> {
  @override
  String build() => 'home';

  void go(String id) => state = id;
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final current = ref.watch(navProvider);
    final scan = ref.watch(scanControllerProvider);
    final error = ref.watch(lastErrorProvider);
    final c = context.colors;
    final dest = destinations.firstWhere((d) => d.id == current);

    // Ctrl+F quick scan, Ctrl+A select all, Delete run the visible action,
    // Esc cancel a running scan. Dialogs sit above this subtree and are unaffected.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () {
          ref.read(navProvider.notifier).go('home');
          runQuickScan(ref);
        },
        const SingleActivator(LogicalKeyboardKey.keyA, control: true): () =>
            ref.read(selectAllTickProvider.notifier).bump(),
        const SingleActivator(LogicalKeyboardKey.delete): () =>
            ref.read(runTickProvider.notifier).bump(),
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (scan.phase == ScanPhase.scanning) {
            ref.read(scanControllerProvider.notifier).cancel();
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Row(
            children: [
              Semantics(
                container: true,
                label: l.appName,
                child: Container(
                  width: 220,
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: Border(right: BorderSide(color: c.border)),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
                        child: Row(children: [
                          Icon(Icons.cleaning_services_outlined, color: c.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(l.appName,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                        ]),
                      ),
                      for (final d in destinations)
                        _NavTile(
                          dest: d,
                          label: d.label(l),
                          selected: d.id == current,
                          badge: d.id == 'duplicates' && scan.groups.isNotEmpty
                              ? formatBytes(scan.totalWasted)
                              : null,
                          onTap: () => ref.read(navProvider.notifier).go(d.id),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Column(children: [
                  const UpdateBanner(),
                  if (error != null) _ErrorBanner(message: error),
                  Expanded(child: dest.builder(context)),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends ConsumerWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: c.danger.withValues(alpha: 0.14),
        child: Row(children: [
          Icon(Icons.error_outline, size: 18, color: c.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text('${l.errorBanner}  ($message)',
                maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          TextButton(
            onPressed: () => Process.run('explorer.exe', [logDir()]),
            child: Text(l.openLogFolder),
          ),
          TextButton(
            onPressed: ref.read(lastErrorProvider.notifier).dismiss,
            child: Text(l.dismiss),
          ),
        ]),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.dest,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final Destination dest;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        button: true,
        selected: selected,
        label: badge == null ? label : '$label, $badge',
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: selected ? c.primary.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onTap,
            focusColor: c.primary.withValues(alpha: 0.25),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(children: [
                Icon(dest.icon, size: 20, color: selected ? c.primary : c.textMuted),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                          color: selected ? c.primary : c.text)),
                ),
                if (badge != null)
                  Text(badge!, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
