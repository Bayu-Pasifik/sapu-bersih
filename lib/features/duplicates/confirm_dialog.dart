import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cleaner/cleaner_service.dart';
import '../../shared/format.dart';
import '../../shared/theme.dart';
import '../scan/scan_controller.dart';

/// Totals above this need an explicit "I reviewed the list" confirmation.
const int bigDeleteThreshold = 1024 * 1024 * 1024;

/// Shows the confirmation dialog and, when accepted, runs the cleaner.
Future<void> confirmAndClean(BuildContext context, WidgetRef ref) async {
  final ctl = ref.read(scanControllerProvider.notifier);
  final state = ref.read(scanControllerProvider);
  final items = ctl.selectedItems();
  if (items.isEmpty) return;

  // Simulation never touches disk, so it needs no confirmation.
  if (state.simulate) {
    await ctl.runClean();
    return;
  }

  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => ConfirmCleanDialog(items: items),
  );
  if (ok != true) return;
  final report = await ctl.runClean();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(
        '${report.processed.length} file dipindahkan ke Recycle Bin (${formatBytes(report.bytes)}).'),
  ));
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

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canConfirm = !_big || _reviewed;
    return AlertDialog(
      title: Text('Pindahkan ${widget.items.length} file ke Recycle Bin?'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total ${formatBytes(_total)}. Anda dapat memulihkannya dari Recycle Bin.'),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => setState(() => _showList = !_showList),
              child: Text(_showList ? 'Sembunyikan daftar' : 'Lihat daftar'),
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
                title: const Text('Saya sudah meninjau daftar'),
                subtitle: Text('Total di atas 1 GB, jadi perlu konfirmasi tambahan.',
                    style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
        ),
      ),
      actions: [
        OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal')),
        FilledButton(
          onPressed: canConfirm ? () => Navigator.pop(context, true) : null,
          child: const Text('Pindahkan'),
        ),
      ],
    );
  }
}
