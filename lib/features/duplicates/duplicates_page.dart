import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/scanner/models.dart';
import '../../shared/format.dart';
import '../../shared/theme.dart';
import '../scan/scan_controller.dart';
import 'confirm_dialog.dart';

final _selectedGroupProvider =
    NotifierProvider<_SelectedGroup, String?>(_SelectedGroup.new);

class _SelectedGroup extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? hash) => state = hash;
}

class DuplicatesPage extends ConsumerWidget {
  const DuplicatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(scanControllerProvider);
    final theme = Theme.of(context);

    if (s.phase != ScanPhase.done || s.groups.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.copy_all_outlined, size: 48, color: context.colors.textMuted),
            const SizedBox(height: 12),
            Text(
              s.phase == ScanPhase.done
                  ? 'Tidak ada duplikat ditemukan.'
                  : 'Pindai folder untuk mencari duplikat.',
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    final selectedHash = ref.watch(_selectedGroupProvider);
    final group = s.groups.firstWhere(
      (g) => g.hash == selectedHash,
      orElse: () => s.groups.first,
    );

    return Column(
      children: [
        _Header(state: s),
        Expanded(
          child: Row(
            children: [
              SizedBox(
                width: 340,
                child: ListView.builder(
                  itemCount: s.groups.length,
                  itemBuilder: (_, i) {
                    final g = s.groups[i];
                    return _GroupTile(
                      group: g,
                      selected: g.hash == group.hash,
                      marked: g.files.where((f) => s.selected.contains(f.path)).length,
                      onTap: () =>
                          ref.read(_selectedGroupProvider.notifier).select(g.hash),
                    );
                  },
                ),
              ),
              VerticalDivider(width: 1, color: context.colors.border),
              Expanded(child: _GroupDetail(group: group)),
            ],
          ),
        ),
        _ActionBar(state: s),
      ],
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.state});

  final ScanState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctl = ref.read(scanControllerProvider.notifier);
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.border)),
      ),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Duplikat', style: Theme.of(context).textTheme.titleLarge),
          Text(
              '${state.groups.length} grup, ${formatBytes(state.totalWasted)} dapat dihemat',
              style: Theme.of(context).textTheme.bodySmall),
        ]),
        const Spacer(),
        PopupMenuButton<KeepStrategy>(
          tooltip: 'Pilih otomatis',
          onSelected: ctl.autoSelect,
          itemBuilder: (_) => const [
            PopupMenuItem(
                value: KeepStrategy.newest, child: Text('Simpan yang terbaru')),
            PopupMenuItem(
                value: KeepStrategy.oldest, child: Text('Simpan yang terlama')),
            PopupMenuItem(
                value: KeepStrategy.shortestPath,
                child: Text('Simpan path terpendek')),
          ],
          child: IgnorePointer(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.auto_fix_high, size: 18),
              label: const Text('Pilih otomatis'),
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: state.selected.isEmpty ? null : ctl.clearSelection,
          child: const Text('Kosongkan pilihan'),
        ),
      ]),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({
    required this.group,
    required this.selected,
    required this.marked,
    required this.onTap,
  });

  final DuplicateGroup group;
  final bool selected;
  final int marked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: selected ? c.primary.withValues(alpha: 0.10) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(group.files.first.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                    '${group.files.length} salinan · ${formatBytes(group.size)} per file',
                    style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(formatBytes(group.wastedBytes),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()])),
              if (marked > 0)
                Text('$marked dipilih',
                    style: TextStyle(fontSize: 12, color: c.primary)),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _GroupDetail extends ConsumerWidget {
  const _GroupDetail({required this.group});

  final DuplicateGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(scanControllerProvider);
    final ctl = ref.read(scanControllerProvider.notifier);
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final f in group.files)
          Builder(builder: (context) {
            final marked = s.selected.contains(f.path);
            // The only unmarked file of a group is the one kept.
            final kept = !marked &&
                group.files.where((x) => !s.selected.contains(x.path)).length == 1;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: c.surface,
                border: Border.all(color: marked ? c.primary : c.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: CheckboxListTile(
                value: marked,
                onChanged: kept
                    ? null
                    : (_) {
                        if (!ctl.toggle(group, f)) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text('Minimal satu salinan harus dipertahankan.')));
                        }
                      },
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(f.path, style: monoStyle(context)),
                subtitle: Text(
                    '${formatBytes(f.size)} · diubah ${formatDate(f.mtime)}',
                    style: Theme.of(context).textTheme.bodySmall),
                secondary: kept
                    ? Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: c.safe.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Dipertahankan',
                            style: TextStyle(fontSize: 12, color: c.safe)),
                      )
                    : null,
              ),
            );
          }),
      ],
    );
  }
}

class _ActionBar extends ConsumerWidget {
  const _ActionBar({required this.state});

  final ScanState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final ctl = ref.read(scanControllerProvider.notifier);
    final count = state.selected.length;
    final report = state.lastReport;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(count == 0
                ? 'Belum ada file dipilih'
                : '$count file dipilih · ${formatBytes(state.selectedBytes)}'),
            if (report != null)
              Text(
                report.touchedDisk
                    ? '${report.processed.length} file dipindahkan ke Recycle Bin (${formatBytes(report.bytes)})'
                        '${report.failed.isEmpty ? '' : ', ${report.failed.length} gagal'}'
                    : 'Simulasi: ${report.processed.length} file akan dipindahkan (${formatBytes(report.bytes)}). Tidak ada yang berubah.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ]),
        ),
        const Text('Simulasi'),
        Switch(value: state.simulate, onChanged: ctl.setSimulate),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: count == 0 || state.cleaning
              ? null
              : () => confirmAndClean(context, ref),
          icon: Icon(state.simulate ? Icons.visibility_outlined : Icons.delete_outline),
          label: Text(state.simulate
              ? 'Simulasikan $count file'
              : 'Pindahkan $count file ke Recycle Bin'),
        ),
      ]),
    );
  }
}
