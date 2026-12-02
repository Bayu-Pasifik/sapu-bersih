import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/junk/junk_scanner.dart';
import '../../shared/format.dart';
import '../../shared/theme.dart';
import '../cleanup/cleanup_action_bar.dart';
import '../cleanup/confirm_dialog.dart';
import 'junk_controller.dart';

class JunkPage extends ConsumerWidget {
  const JunkPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(junkControllerProvider);
    final ctl = ref.read(junkControllerProvider.notifier);
    final theme = Theme.of(context);
    final c = context.colors;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Sampah sistem', style: theme.textTheme.titleLarge),
              Text(
                s.scanned
                    ? '${formatBytes(s.totalBytes)} dapat dibersihkan'
                    : 'Cache, file sementara, dan installer lama',
                style: theme.textTheme.bodySmall,
              ),
            ]),
            const Spacer(),
            FilledButton.icon(
              onPressed: s.scanning ? null : ctl.scan,
              icon: const Icon(Icons.search, size: 18),
              label: Text(s.scanned ? 'Pindai ulang' : 'Pindai'),
            ),
          ]),
        ),
        if (s.scanning) const LinearProgressIndicator(),
        Expanded(
          child: !s.scanned
              ? Center(
                  child: Text(
                      s.scanning ? 'Memindai...' : 'Tekan Pindai untuk mencari sampah.',
                      style: theme.textTheme.bodySmall),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final f in s.findings)
                      _CategoryRow(
                        finding: f,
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
          noun: 'kategori',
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
    required this.selected,
    required this.onToggle,
  });

  final JunkFinding finding;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final spec = finding.spec;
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
          title: Row(children: [
            Flexible(
              child: Text(spec.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 8),
            if (spec.needsAdmin)
              _Badge(icon: Icons.shield_outlined, text: 'Perlu admin', color: c.warning),
            if (irreversible)
              _Badge(icon: Icons.warning_amber_rounded, text: 'Permanen', color: c.danger),
            if (!spec.permanent && !irreversible)
              _Badge(icon: Icons.restore_from_trash_outlined, text: 'Recycle Bin', color: c.safe),
            if (spec.permanent && !spec.needsAdmin && !irreversible)
              _Badge(icon: Icons.check_circle_outline, text: 'Aman', color: c.safe),
          ]),
          subtitle: Text(
            empty ? '${spec.description}\nTidak ada yang perlu dibersihkan.' : spec.description,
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
        margin: const EdgeInsets.only(right: 6),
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
