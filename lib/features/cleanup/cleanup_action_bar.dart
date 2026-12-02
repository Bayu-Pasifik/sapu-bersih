import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cleaner/cleaner_service.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import 'cleanup_common.dart';

/// Bottom bar shared by every cleanup page: selection summary, the
/// simulation switch and the main action button.
///
/// [noun] is the translated plural noun ("files", "folders", ...).
/// The Delete key triggers the same action as the button.
class CleanupActionBar extends ConsumerWidget {
  const CleanupActionBar({
    super.key,
    required this.count,
    required this.bytes,
    required this.busy,
    required this.onRun,
    required this.noun,
    this.report,
  });

  final int count;
  final int bytes;
  final bool busy;
  final VoidCallback onRun;
  final String noun;
  final CleanReport? report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final simulate = ref.watch(simulateProvider);
    final r = report;

    ref.listen(runTickProvider, (_, _) {
      if (count > 0 && !busy) onRun();
    });

    String summary() {
      if (r == null) return '';
      if (!r.touchedDisk) {
        return l.barSimResult(r.processed.length, noun, formatBytes(r.bytes));
      }
      final failed = r.failed.isEmpty ? '' : l.barFailedSuffix(r.failed.length);
      return '${l.barProcessed(r.processed.length, noun, formatBytes(r.bytes))}$failed';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Row(children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(count == 0
                  ? l.barNoneSelected(noun)
                  : l.barSelected(count, noun, formatBytes(bytes))),
              if (r != null)
                Text(summary(), style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ),
        Text(l.simulation),
        Switch(
            value: simulate,
            onChanged: (v) => ref.read(simulateProvider.notifier).set(v)),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: count == 0 || busy ? null : onRun,
          icon: Icon(simulate ? Icons.visibility_outlined : Icons.delete_outline),
          label: Text(simulate ? l.barSimulate(count, noun) : l.barClean(count, noun)),
        ),
      ]),
    );
  }
}
