import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dev/dev_folder_detector.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import '../cleanup/cleanup_action_bar.dart';
import '../cleanup/cleanup_common.dart';
import '../cleanup/confirm_dialog.dart';
import 'dev_controller.dart';

class DevPage extends ConsumerWidget {
  const DevPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(devControllerProvider);
    final ctl = ref.read(devControllerProvider.notifier);
    final theme = Theme.of(context);
    final c = context.colors;

    ref.listen(selectAllTickProvider, (_, _) => ctl.selectAllSafe());

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.devTitle, style: theme.textTheme.titleLarge),
                  Text(
                    s.scanned
                        ? l.devSubtitleScanned(s.folders.length, formatBytes(s.totalBytes))
                        : l.devSubtitleIdle,
                    style: theme.textTheme.bodySmall,
                  ),
                ]),
              ),
              OutlinedButton.icon(
                onPressed: s.scanning
                    ? null
                    : () async {
                        final dir = await getDirectoryPath(confirmButtonText: l.devPickConfirm);
                        if (dir != null) ctl.addRoot(dir);
                      },
                icon: const Icon(Icons.create_new_folder_outlined, size: 18),
                label: Text(l.actionAddFolder),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: s.scanning || s.roots.isEmpty ? null : ctl.scan,
                icon: const Icon(Icons.search, size: 18),
                label: Text(s.scanned ? l.actionRescan : l.actionScan),
              ),
            ]),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final r in s.roots)
                InputChip(
                  label: Text(r, style: monoStyle(context).copyWith(fontSize: 12)),
                  deleteButtonTooltipMessage: l.actionRemoveFromList,
                  onDeleted: s.scanning ? null : () => ctl.removeRoot(r),
                ),
              if (s.roots.isEmpty)
                Text(l.devAddRootsHint, style: theme.textTheme.bodySmall),
            ]),
            if (s.blockedPath != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('${s.blockedPath}: ${l.blockReason(s.blockedCode)}',
                    style: TextStyle(color: c.danger)),
              ),
            if (s.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(s.error!, style: TextStyle(color: c.danger)),
              ),
          ]),
        ),
        if (s.scanning) const LinearProgressIndicator(),
        Expanded(
          child: !s.scanned
              ? Center(
                  child: Text(s.scanning ? l.devScanning : l.devPressScan,
                      style: theme.textTheme.bodySmall),
                )
              : s.folders.isEmpty
                  ? Center(child: Text(l.devNothing, style: theme.textTheme.bodySmall))
                  : _Table(state: s, ctl: ctl),
        ),
        CleanupActionBar(
          count: s.selected.length,
          bytes: s.selectedBytes,
          busy: s.cleaning || s.scanning,
          report: s.report,
          noun: l.nounFolder,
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

class _Table extends StatelessWidget {
  const _Table({required this.state, required this.ctl});

  final DevState state;
  final DevController ctl;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
        child: Row(children: [
          TextButton(onPressed: ctl.selectAllSafe, child: Text(l.devSelectSafe)),
          TextButton(
              onPressed: state.selected.isEmpty ? null : ctl.clearSelection,
              child: Text(l.actionClear)),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          itemCount: state.folders.length,
          itemBuilder: (_, i) {
            final f = state.folders[i];
            final selected = state.selected.contains(f.path);
            return Opacity(
              opacity: f.removable ? 1 : 0.55,
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border.all(color: selected ? c.primary : c.border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: CheckboxListTile(
                  value: selected,
                  onChanged: f.removable ? (_) => ctl.toggle(f) : null,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Text('${f.projectName}  ›  ${f.path.split(r'\').last}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      _Chip(text: f.kind, color: c.textMuted),
                      if (f.status == DevStatus.dirty)
                        _Chip(text: l.devDirty, color: c.warning),
                      if (f.status == DevStatus.unknown)
                        _Chip(text: l.devUnknown, color: c.warning),
                    ],
                  ),
                  subtitle: Text(
                    '${shortenPath(f.path, max: 80)}\n'
                    '${l.devRegenerate(f.hint, formatDate(f.modified))}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  isThreeLine: true,
                  secondary: Text(formatBytes(f.size),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontFeatures: [FontFeature.tabularFigures()])),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text, style: TextStyle(fontSize: 11, color: color)),
      );
}
