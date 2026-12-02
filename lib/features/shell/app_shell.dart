import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/format.dart';
import '../../shared/theme.dart';
import '../dev/dev_page.dart';
import '../history/history_page.dart';
import '../home/home_page.dart';
import '../large/large_page.dart';
import '../duplicates/duplicates_page.dart';
import '../junk/junk_page.dart';
import '../scan/scan_controller.dart';
import '../settings/settings_page.dart';


class Destination {
  const Destination(this.id, this.label, this.icon, this.builder);

  final String id;
  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}

final destinations = <Destination>[
  Destination('home', 'Beranda', Icons.home_outlined, (_) => const HomePage()),
  Destination(
      'duplicates', 'Duplikat', Icons.copy_all_outlined, (_) => const DuplicatesPage()),
  Destination('junk', 'Sampah', Icons.delete_sweep_outlined, (_) => const JunkPage()),
  Destination('dev', 'Proyek Dev', Icons.code, (_) => const DevPage()),
  Destination('large', 'File Besar', Icons.pie_chart_outline, (_) => const LargePage()),
  Destination('history', 'Riwayat', Icons.history, (_) => const HistoryPage()),
  Destination('settings', 'Pengaturan', Icons.settings_outlined, (_) => const SettingsPage()),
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
    final current = ref.watch(navProvider);
    final scan = ref.watch(scanControllerProvider);
    final c = context.colors;
    final dest = destinations.firstWhere((d) => d.id == current);

    return Scaffold(
      body: Row(
        children: [
          Container(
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
                      child: Text('SapuBersih',
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                  ]),
                ),
                for (final d in destinations)
                  _NavTile(
                    dest: d,
                    selected: d.id == current,
                    badge: d.id == 'duplicates' && scan.groups.isNotEmpty
                        ? formatBytes(scan.totalWasted)
                        : null,
                    onTap: () => ref.read(navProvider.notifier).go(d.id),
                  ),
              ],
            ),
          ),
          Expanded(child: dest.builder(context)),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.dest,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final Destination dest;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? c.primary.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(children: [
              Icon(dest.icon, size: 20, color: selected ? c.primary : c.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(dest.label,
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
    );
  }
}
