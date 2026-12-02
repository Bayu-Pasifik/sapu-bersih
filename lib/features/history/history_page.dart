import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import '../../core/db/providers.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final sessions = ref.watch(historyProvider);
    final theme = Theme.of(context);
    final c = context.colors;
    final freed = sessions
        .where((s) => !s.isSimulation)
        .fold<int>(0, (a, s) => a + s.bytesFreed);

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
                Text(l.historyTitle, style: theme.textTheme.titleLarge),
                Text(l.historyTotal(formatBytes(freed)), style: theme.textTheme.bodySmall),
              ]),
            ),
            OutlinedButton.icon(
              onPressed: () => Process.run('explorer.exe', ['shell:RecycleBinFolder']),
              icon: const Icon(Icons.restore_from_trash_outlined, size: 18),
              label: Text(l.openRecycleBin),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: sessions.isEmpty
                  ? null
                  : () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(l.historyClearTitle),
                          content: Text(l.historyClearBody),
                          actions: [
                            OutlinedButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(l.actionCancel)),
                            FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(l.historyClear)),
                          ],
                        ),
                      );
                      if (ok == true) {
                        ref.read(databaseProvider).clearHistory();
                        ref.invalidate(historyProvider);
                      }
                    },
              child: Text(l.historyClear),
            ),
          ]),
        ),
        Expanded(
          child: sessions.isEmpty
              ? Center(child: Text(l.historyEmpty, style: theme.textTheme.bodySmall))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sessions.length,
                  itemBuilder: (_, i) => _SessionTile(session: sessions[i]),
                ),
        ),
      ],
    );
  }
}

class _SessionTile extends ConsumerWidget {
  const _SessionTile({required this.session});

  final SessionRecord session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final sim = session.isSimulation;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: const Border(),
          title: Row(children: [
            Text(formatDateTime(session.startedAt),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: (sim ? c.textMuted : c.primary).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(sim ? l.modeSimulation : l.modeClean,
                  style: TextStyle(fontSize: 11, color: sim ? c.textMuted : c.primary)),
            ),
          ]),
          subtitle: Text(l.historyItems(session.filesCount, formatBytes(session.bytesFreed)),
              style: Theme.of(context).textTheme.bodySmall),
          children: [
            for (final item in ref.read(databaseProvider).sessionItems(session.id).take(200))
              ListTile(
                dense: true,
                title: Text(item.path,
                    style: monoStyle(context).copyWith(fontSize: 12),
                    overflow: TextOverflow.ellipsis),
                trailing: Text(formatBytes(item.size)),
                leading: Icon(
                  item.deleted ? Icons.check_circle_outline : Icons.remove_circle_outline,
                  size: 16,
                  color: item.deleted ? c.safe : c.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
