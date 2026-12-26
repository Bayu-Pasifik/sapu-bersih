import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/update/update_checker.dart';
import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import 'update_controller.dart';

/// "Update now" for an installed copy, a link to the release page otherwise.
/// Shows the download progress and why an update did not start.
class UpdateButton extends ConsumerWidget {
  const UpdateButton({super.key, required this.available});

  final UpdateAvailable available;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(updateControllerProvider);
    final ctl = ref.read(updateControllerProvider.notifier);
    final canInstall = ref.watch(updateInstallerProvider).canInstall &&
        available.installerUrl != null &&
        available.checksumsUrl != null;

    final progress = s.progress;
    if (progress != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(l.updateDownloading((progress * 100).floor())),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      if (s.problem case final problem?)
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            problem == updateBusy ? l.updateBusy : l.updateInstallFailed(problem),
            style: TextStyle(color: context.colors.danger),
          ),
        ),
      const SizedBox(width: 8),
      if (canInstall)
        FilledButton(
          onPressed: () => ctl.install(available),
          child: Text(l.updateInstall),
        ),
      if (!canInstall || s.problem != null)
        TextButton(
          onPressed: () => openReleaseUrl(available.pageUrl),
          child: Text(l.updateOpen),
        ),
    ]);
  }
}
