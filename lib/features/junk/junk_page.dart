import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/junk/junk_scanner.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import '../cleanup/cleanup_action_bar.dart';
import '../cleanup/cleanup_common.dart';
import '../cleanup/confirm_dialog.dart';
import '../settings/settings_controller.dart';
import 'junk_controller.dart';

class JunkPage extends ConsumerWidget {
  const JunkPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(junkControllerProvider);
    final days = ref.watch(settingsProvider.select((x) => x.downloadDays));
    final ctl = ref.read(junkControllerProvider.notifier);
    final theme = Theme.of(context);
    final c = context.colors;

    ref.listen(selectAllTickProvider, (_, _) => ctl.selectAll());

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
                Text(l.junkTitle, style: theme.textTheme.titleLarge),
                Text(
                  s.scanned
                      ? l.junkSubtitleScanned(formatBytes(s.totalBytes))
                      : l.junkSubtitleIdle,
                  style: theme.textTheme.bodySmall,
                ),
              ]),
            ),
            FilledButton.icon(
              onPressed: s.scanning ? null : ctl.scan,
              icon: const Icon(Icons.search, size: 18),
              label: Text(s.scanned ? l.actionRescan : l.actionScan),
            ),
          ]),
        ),
        if (s.scanning) const LinearProgressIndicator(),
        Expanded(
          child: !s.scanned
              ? Center(
                  child: Text(s.scanning ? l.junkScanning : l.junkPressScan,
                      style: theme.textTheme.bodySmall),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final f in s.findings)
                      _CategoryRow(
                        finding: f,
                        downloadDays: days,
                        selected: s.selected.contains(f.spec.id),
                        onToggle: () => ctl.toggle(f.spec.id),
                      ),
                  ],
                ),
        ),
        CleanupActionBar(
          count: s.selected.length,
          bytes: s.selectedBytes,
          busy: s.cleaning || s.scanning,
          report: s.report,
          noun: l.nounCategory,
          onRun: () => confirmAndClean(
            context,
            ref,
            items: ctl.confirmItems(),
            run: ctl.runClean,
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.finding,
    required this.downloadDays,
    required this.selected,
    required this.onToggle,
  });

  final JunkFinding finding;
  final int downloadDays;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final spec = finding.spec;
    final (name, description) = l.junkCategory(spec.id, downloadDays: downloadDays);
    final empty = finding.totalBytes == 0 && spec.special == null;
    final irreversible = spec.special != null;
    return Opacity(
      opacity: empty ? 0.55 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border.all(color: selected ? c.primary : c.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: CheckboxListTile(
          value: selected,
          onChanged: empty ? null : (_) => onToggle(),
          controlAffinity: ListTileControlAffinity.leading,
          title: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (spec.needsAdmin)
                _Badge(icon: Icons.shield_outlined, text: l.badgeAdmin, color: c.warning),
              if (irreversible)
                _Badge(
                    icon: Icons.warning_amber_rounded,
                    text: l.badgePermanent,
                    color: c.danger),
              if (!spec.permanent && !irreversible)
                _Badge(
                    icon: Icons.restore_from_trash_outlined,
                    text: l.badgeRecycle,
                    color: c.safe),
              if (spec.permanent && !spec.needsAdmin && !irreversible)
                _Badge(icon: Icons.check_circle_outline, text: l.badgeSafe, color: c.safe),
            ],
          ),
          subtitle: Text(
            empty ? '$description\n${l.junkNothing}' : description,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          secondary: Text(
            formatBytes(finding.totalBytes),
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()]),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 11, color: color)),
        ]),
      );
}
