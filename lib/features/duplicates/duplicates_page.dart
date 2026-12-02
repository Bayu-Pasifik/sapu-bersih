import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/scanner/models.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import '../cleanup/cleanup_action_bar.dart';
import '../cleanup/cleanup_common.dart';
import '../cleanup/confirm_dialog.dart';
import '../scan/scan_controller.dart';
import '../scan/scan_page.dart';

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

    // No results to browse yet: show the folder picker and scan controls.
    if (s.phase != ScanPhase.done || s.groups.isEmpty) return const ScanPage();

    // Ctrl+A keeps the newest copy of every group and marks the rest.
    ref.listen(selectAllTickProvider, (_, _) {
      ref.read(scanControllerProvider.notifier).autoSelect(KeepStrategy.newest);
    });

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
    final l = context.l10n;
    final ctl = ref.read(scanControllerProvider.notifier);
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.border)),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.dupTitle, style: Theme.of(context).textTheme.titleLarge),
            Text(l.dupSummary(state.groups.length, formatBytes(state.totalWasted)),
                style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
        PopupMenuButton<KeepStrategy>(
          tooltip: l.dupAutoSelect,
          onSelected: ctl.autoSelect,
          itemBuilder: (_) => [
            PopupMenuItem(value: KeepStrategy.newest, child: Text(l.keepNewest)),
            PopupMenuItem(value: KeepStrategy.oldest, child: Text(l.keepOldest)),
            PopupMenuItem(value: KeepStrategy.shortestPath, child: Text(l.keepShortest)),
          ],
          child: IgnorePointer(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.auto_fix_high, size: 18),
              label: Text(l.dupAutoSelect),
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(onPressed: ctl.reset, child: Text(l.dupRescan)),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: state.selected.isEmpty ? null : ctl.clearSelection,
          child: Text(l.dupClearSelection),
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
    final l = context.l10n;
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
                Text(l.dupCopies(group.files.length, formatBytes(group.size)),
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
                Text(l.dupMarked(marked), style: TextStyle(fontSize: 12, color: c.primary)),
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
    final l = context.l10n;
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
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(l.dupKeepOne)));
                        }
                      },
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(f.path, style: monoStyle(context)),
                subtitle: Text(l.fileModified(formatBytes(f.size), formatDate(f.mtime)),
                    style: Theme.of(context).textTheme.bodySmall),
                secondary: kept
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: c.safe.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(l.dupKept, style: TextStyle(fontSize: 12, color: c.safe)),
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
    final ctl = ref.read(scanControllerProvider.notifier);
    return CleanupActionBar(
      count: state.selected.length,
      bytes: state.selectedBytes,
      busy: state.cleaning,
      report: state.lastReport,
      noun: context.l10n.nounFile,
      onRun: () => confirmAndClean(
        context,
        ref,
        items: ctl.selectedItems(),
        run: ctl.runClean,
      ),
    );
  }
}
