import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/format.dart';
import '../../shared/iso_treemap_widget.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import '../../shared/treemap_widget.dart';
import '../cleanup/cleanup_action_bar.dart';
import '../cleanup/cleanup_common.dart';
import '../cleanup/confirm_dialog.dart';
import '../scan/scan_controller.dart';
import 'large_controller.dart';

class LargePage extends ConsumerWidget {
  const LargePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scan = ref.watch(scanControllerProvider);
    final s = ref.watch(largeControllerProvider);
    final ctl = ref.read(largeControllerProvider.notifier);
    final theme = Theme.of(context);
    final c = context.colors;

    ref.listen(selectAllTickProvider, (_, _) => ctl.selectAll());

    if (scan.phase != ScanPhase.done || scan.files.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.pie_chart_outline, size: 48, color: c.textMuted),
          const SizedBox(height: 12),
          Text(l.largeEmpty, style: theme.textTheme.titleMedium),
        ]),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.largeTitle, style: theme.textTheme.titleLarge),
                Text(l.largeSubtitle(scan.files.length, scan.roots.length),
                    style: theme.textTheme.bodySmall),
              ]),
            ),
            SegmentedButton<LargeView>(
              segments: [
                ButtonSegment(value: LargeView.list, icon: const Icon(Icons.list), label: Text(l.viewList)),
                ButtonSegment(
                    value: LargeView.treemap,
                    icon: const Icon(Icons.grid_view),
                    label: Text(l.viewTreemap)),
                ButtonSegment(
                    value: LargeView.iso,
                    icon: const Icon(Icons.view_in_ar),
                    label: Text(l.view3d)),
              ],
              selected: {s.view},
              onSelectionChanged: (v) => ctl.setView(v.first),
            ),
          ]),
        ),
        Expanded(
            child: s.view == LargeView.list ? const _ListView() : const _TreemapView()),
        if (s.view == LargeView.list)
          CleanupActionBar(
            count: s.selected.length,
            bytes: ctl.selectedBytes,
            busy: s.cleaning,
            report: s.report,
            noun: l.nounFile,
            onRun: () => confirmAndClean(
              context,
              ref,
              items: ctl.selectedItems(),
              run: ctl.runClean,
            ),
          ),
      ],
    );
  }
}

class _ListView extends ConsumerWidget {
  const _ListView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final files = ref.watch(topFilesProvider);
    final s = ref.watch(largeControllerProvider);
    final ctl = ref.read(largeControllerProvider.notifier);
    final c = context.colors;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: files.length,
      itemBuilder: (_, i) {
        final f = files[i];
        final selected = s.selected.contains(f.path);
        // Material, not a coloured box, so the tile can paint its ink.
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: selected ? c.primary : c.border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: CheckboxListTile(
            value: selected,
            onChanged: (_) => ctl.toggle(f.path),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
                '${shortenPath(f.folder, max: 80)} · ${formatDate(f.mtime)}',
                style: monoStyle(context).copyWith(fontSize: 12, color: c.textMuted)),
            secondary: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: l.showInExplorer,
                icon: const Icon(Icons.folder_open, size: 20),
                onPressed: () => Process.run('explorer.exe', ['/select,', f.path]),
              ),
              const SizedBox(width: 4),
              Text(formatBytes(f.size),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()])),
            ]),
          ),
          ),
        );
      },
    );
  }
}

class _TreemapView extends ConsumerWidget {
  const _TreemapView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tree = ref.watch(folderTreeProvider);
    final s = ref.watch(largeControllerProvider);
    final ctl = ref.read(largeControllerProvider.notifier);
    if (tree == null) return const SizedBox.shrink();
    final current = s.trail.isEmpty ? tree : s.trail.last;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
          TextButton(
              onPressed: s.trail.isEmpty ? null : () => ctl.goTo(-1),
              child: Text(l.treeAll(formatBytes(tree.size)))),
          for (var i = 0; i < s.trail.length; i++) ...[
            const Icon(Icons.chevron_right, size: 16),
            TextButton(
              onPressed: i == s.trail.length - 1 ? null : () => ctl.goTo(i),
              child: Text('${s.trail[i].name} (${formatBytes(s.trail[i].size)})'),
            ),
          ],
        ]),
        const SizedBox(height: 8),
        Expanded(
            child: s.view == LargeView.iso
                ? IsoTreemap(node: current, onOpen: ctl.open)
                : FolderTreemap(node: current, onOpen: ctl.open)),
        const SizedBox(height: 8),
        const TreemapLegend(),
      ]),
    );
  }
}
