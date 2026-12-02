import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cleaner/cleaner_service.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import 'cleanup_common.dart';

/// Totals above this need an explicit "I reviewed the list" confirmation.
const int bigDeleteThreshold = 1024 * 1024 * 1024;

/// Runs [run] after the right confirmation.
///
/// Simulation needs none because it never touches the disk. A real clean asks
/// first, with an extra checkbox when the total is above 1 GB. Returns null
/// when the user cancelled.
Future<CleanReport?> confirmAndClean(
  BuildContext context,
  WidgetRef ref, {
  required List<CleanItem> items,
  required Future<CleanReport> Function() run,
}) async {
  if (items.isEmpty) return null;
  if (ref.read(simulateProvider)) return run();

  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => ConfirmCleanDialog(items: items),
  );
  if (ok != true) return null;
  final report = await run();
  if (!context.mounted) return report;
  final l = context.l10n;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(
        '${l.confirmDone(report.processed.length, formatBytes(report.bytes))}'
        '${report.failed.isEmpty ? '' : l.confirmFailedSuffix(report.failed.length)}'),
  ));
  return report;
}

class ConfirmCleanDialog extends StatefulWidget {
  const ConfirmCleanDialog({super.key, required this.items});

  final List<CleanItem> items;

  @override
  State<ConfirmCleanDialog> createState() => _ConfirmCleanDialogState();
}

class _ConfirmCleanDialogState extends State<ConfirmCleanDialog> {
  bool _showList = false;
  bool _reviewed = false;

  int get _total => widget.items.fold(0, (a, i) => a + i.size);
  bool get _big => _total > bigDeleteThreshold;
  int get _permanent => widget.items.where((i) => i.permanent).length;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final canConfirm = !_big || _reviewed;
    final size = formatBytes(_total);
    return AlertDialog(
      title: Text(_permanent == 0
          ? l.confirmTitleBin(widget.items.length)
          : l.confirmTitleClean(widget.items.length)),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_permanent == 0
                ? l.confirmBodyBin(size)
                : l.confirmBodyMixed(size, _permanent)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => setState(() => _showList = !_showList),
              child: Text(_showList ? l.confirmHideList : l.confirmShowList),
            ),
            if (_showList)
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: widget.items.length,
                  itemBuilder: (_, i) => Text(widget.items[i].path,
                      style: monoStyle(context).copyWith(fontSize: 12),
                      overflow: TextOverflow.ellipsis),
                ),
              ),
            if (_big)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _reviewed,
                onChanged: (v) => setState(() => _reviewed = v ?? false),
                title: Text(l.confirmReviewed),
                subtitle: Text(l.confirmReviewedHint,
                    style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
        ),
      ),
      actions: [
        OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.actionCancel)),
        FilledButton(
          onPressed: canConfirm ? () => Navigator.pop(context, true) : null,
          child: Text(l.confirmMove),
        ),
      ],
    );
  }
}
