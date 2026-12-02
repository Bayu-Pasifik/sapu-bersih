import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/format.dart';
import '../../shared/theme.dart';
import '../shell/app_shell.dart';
import 'scan_controller.dart';

class ScanPage extends ConsumerWidget {
  const ScanPage({super.key});

  Future<void> _pickFolder(WidgetRef ref) async {
    final dir = await getDirectoryPath(confirmButtonText: 'Pilih folder');
    if (dir != null) ref.read(scanControllerProvider.notifier).addRoot(dir);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(scanControllerProvider);
    final ctl = ref.read(scanControllerProvider.notifier);
    final c = context.colors;
    final theme = Theme.of(context);
    final scanning = s.phase == ScanPhase.scanning;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pindai folder', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 4),
          Text('Hanya membaca. Tidak ada file yang dihapus saat memindai.',
              style: theme.textTheme.bodySmall),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text('Folder yang dipindai',
                        style: theme.textTheme.titleMedium),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: scanning ? null : () => _pickFolder(ref),
                      icon: const Icon(Icons.create_new_folder_outlined, size: 18),
                      label: const Text('Tambah folder'),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  if (s.roots.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text('Belum ada folder. Tambah satu untuk mulai.',
                          style: theme.textTheme.bodySmall),
                    )
                  else
                    for (final r in s.roots)
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: c.surfaceAlt,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(children: [
                          Icon(Icons.folder_outlined, size: 18, color: c.textMuted),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(r,
                                  style: monoStyle(context),
                                  overflow: TextOverflow.ellipsis)),
                          IconButton(
                            tooltip: 'Hapus dari daftar',
                            visualDensity: VisualDensity.compact,
                            onPressed: scanning ? null : () => ctl.removeRoot(r),
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ]),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (s.error != null && s.phase != ScanPhase.failed)
            _Banner(text: s.error!, color: c.warning),
          if (scanning) _Progress(state: s, onCancel: ctl.cancel) else
            Row(children: [
              FilledButton.icon(
                onPressed: s.roots.isEmpty ? null : ctl.start,
                icon: const Icon(Icons.search),
                label: const Text('Pindai'),
              ),
              const SizedBox(width: 16),
              Text('Mencari file duplikat di folder di atas.',
                  style: theme.textTheme.bodySmall),
            ]),
          const SizedBox(height: 24),
          if (s.phase == ScanPhase.failed)
            _Banner(text: 'Pemindaian gagal: ${s.error}', color: c.danger),
          if (s.phase == ScanPhase.done) _Result(state: s),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.state, required this.onCancel});

  final ScanState state;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = switch (state.stage) {
      'walk' => 'Membaca folder: ${state.done} file ditemukan',
      'partial' => 'Membandingkan awal file: ${state.done} dari ${state.total}',
      'full' => 'Memeriksa isi lengkap: ${state.done} dari ${state.total}',
      _ => 'Memindai...',
    };
    final value = (state.stage != 'walk' && state.total > 0)
        ? state.done / state.total
        : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            if (state.current.isNotEmpty)
              Text(shortenPath(state.current, max: 90),
                  style: monoStyle(context).copyWith(
                      fontSize: 12, color: context.colors.textMuted)),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: value),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onCancel, child: const Text('Batal')),
          ],
        ),
      ),
    );
  }
}

class _Result extends ConsumerWidget {
  const _Result({required this.state});

  final ScanState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final c = context.colors;
    final groups = state.groups.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.wasCancelled ? 'Pemindaian dibatalkan' : 'Pemindaian selesai',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('${state.files.length} file diperiksa.'),
            const SizedBox(height: 4),
            Text(groups == 0
                ? 'Tidak ada duplikat ditemukan.'
                : '$groups grup duplikat, ${formatBytes(state.totalWasted)} dapat dihemat.'),
            if (state.skipped.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(children: [
                Icon(Icons.info_outline, size: 16, color: c.warning),
                const SizedBox(width: 6),
                Text('${state.skipped.length} folder dilewati (akses ditolak).',
                    style: theme.textTheme.bodySmall),
              ]),
            ],
            if (groups > 0) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.read(navProvider.notifier).go('duplicates'),
                child: const Text('Lihat duplikat'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(children: [
          Icon(Icons.warning_amber_rounded, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ]),
      );
}
