import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cleaner/cleaner_service.dart';
import '../../shared/format.dart';
import '../../shared/theme.dart';
import 'cleanup_common.dart';

/// Bottom bar shared by every cleanup page: selection summary, the
/// simulation switch and the main action button.
class CleanupActionBar extends ConsumerWidget {
  const CleanupActionBar({
    super.key,
    required this.count,
    required this.bytes,
    required this.busy,
    required this.onRun,
    this.report,
    this.noun = 'file',
  });

  final int count;
  final int bytes;
  final bool busy;
  final VoidCallback onRun;
  final CleanReport? report;
  final String noun;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final simulate = ref.watch(simulateProvider);
    final r = report;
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
                ? 'Belum ada $noun dipilih'
                : '$count $noun dipilih · ${formatBytes(bytes)}'),
            if (r != null)
              Text(
                r.touchedDisk
                    ? '${r.processed.length} $noun diproses, ${formatBytes(r.bytes)} dilepas'
                        '${r.failed.isEmpty ? '' : ', ${r.failed.length} gagal (dipakai program lain atau butuh admin)'}'
                    : 'Simulasi: ${r.processed.length} $noun akan diproses (${formatBytes(r.bytes)}). Tidak ada yang berubah.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ]),
        ),
        const Text('Simulasi'),
        Switch(
            value: simulate,
            onChanged: (v) => ref.read(simulateProvider.notifier).set(v)),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: count == 0 || busy ? null : onRun,
          icon: Icon(simulate ? Icons.visibility_outlined : Icons.delete_outline),
          label: Text(simulate
              ? 'Simulasikan $count $noun'
              : 'Bersihkan $count $noun'),
        ),
      ]),
    );
  }
}
