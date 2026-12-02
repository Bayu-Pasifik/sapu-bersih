import 'package:material_ui/material_ui.dart';

import '../core/cleaner/safety_rules.dart';
import '../l10n/gen/app_localizations.dart';

export '../l10n/gen/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension BlockCodeText on AppLocalizations {
  String blockReason(BlockCode? code) => switch (code) {
        BlockCode.system => blockSystem,
        BlockCode.excluded => blockExcluded,
        BlockCode.empty => blockEmpty,
        BlockCode.relative => blockRelative,
        BlockCode.dots => blockDots,
        BlockCode.link => blockLink,
        BlockCode.outside => blockOutside,
        BlockCode.missing => blockMissing,
        null => blockSystem,
      };
}

extension JunkText on AppLocalizations {
  /// Translated (name, description) for a junk category id.
  (String, String) junkCategory(String id, {int downloadDays = 90}) => switch (id) {
        'user_temp' => (jUserTempName, jUserTempDesc),
        'chrome_cache' => (jChromeName, jChromeDesc),
        'edge_cache' => (jEdgeName, jEdgeDesc),
        'thumbnails' => (jThumbName, jThumbDesc),
        'crash_dumps' => (jCrashName, jCrashDesc),
        'windows_temp' => (jWinTempName, jWinTempDesc),
        'windows_update' => (jWinUpdateName, jWinUpdateDesc),
        'recycle_bin' => (jRecycleName, jRecycleDesc),
        'old_downloads' => (jDownloadsName, jDownloadsDesc(downloadDays)),
        _ => (id, ''),
      };
}
