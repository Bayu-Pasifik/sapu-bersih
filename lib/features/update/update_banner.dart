import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/l10n.dart';
import '../../shared/theme.dart';
import 'update_controller.dart';

/// Quietly checks for a newer release once at start-up and shows a banner
/// when one exists. Shows nothing otherwise, including when offline.
class UpdateBanner extends ConsumerStatefulWidget {
  const UpdateBanner({super.key});

  @override
  ConsumerState<UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends ConsumerState<UpdateBanner> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(updateControllerProvider.notifier).autoCheckOnce();
    });
  }

  @override
  Widget build(BuildContext context) {
    final available = ref.watch(updateControllerProvider).available;
    if (available == null) return const SizedBox.shrink();
    final l = context.l10n;
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: c.primary.withValues(alpha: 0.12),
        child: Row(children: [
          Icon(Icons.system_update_alt, size: 18, color: c.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(l.updateAvailable(available.version),
                maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          TextButton(
            onPressed: () => openReleaseUrl(available.pageUrl),
            child: Text(l.updateOpen),
          ),
          TextButton(
            onPressed: ref.read(updateControllerProvider.notifier).dismiss,
            child: Text(l.dismiss),
          ),
        ]),
      ),
    );
  }
}
