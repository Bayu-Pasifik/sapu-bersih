import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/update/update_checker.dart';
import '../../core/update/update_installer.dart';
import '../dev/dev_controller.dart';
import '../junk/junk_controller.dart';
import '../large/large_controller.dart';
import '../scan/scan_controller.dart';
import '../settings/settings_controller.dart';

final updateCheckerProvider = Provider<UpdateChecker>((ref) => const UpdateChecker());

final updateInstallerProvider = Provider<UpdateInstaller>((ref) => const UpdateInstaller());

/// Closes the app so the installer can replace it.
final quitAppProvider = Provider<void Function()>((ref) => () => exit(0));

/// [UpdateState.problem] when a scan or cleaning is still running.
const updateBusy = 'busy';

class UpdateState {
  const UpdateState({
    this.checking = false,
    this.result,
    this.dismissed,
    this.progress,
    this.problem,
  });

  final bool checking;
  final UpdateResult? result;

  /// Version whose banner the user closed; it is not shown again.
  final String? dismissed;

  /// Download progress 0..1, or null when not updating.
  final double? progress;

  /// Why the last update attempt did not start.
  final String? problem;

  UpdateAvailable? get available {
    final r = result;
    if (r is UpdateAvailable && r.version != dismissed) return r;
    return null;
  }

  UpdateState copyWith({
    bool? checking,
    UpdateResult? result,
    String? dismissed,
    double? Function()? progress,
    String? Function()? problem,
  }) =>
      UpdateState(
        progress: progress == null ? this.progress : progress(),
        problem: problem == null ? this.problem : problem(),
        checking: checking ?? this.checking,
        result: result ?? this.result,
        dismissed: dismissed ?? this.dismissed,
      );
}

final updateControllerProvider =
    NotifierProvider<UpdateController, UpdateState>(UpdateController.new);

class UpdateController extends Notifier<UpdateState> {
  bool _autoChecked = false;

  @override
  UpdateState build() => const UpdateState();

  /// Manual check from Settings. Always runs and always reports a result.
  Future<void> checkNow() async {
    if (state.checking) return;
    state = state.copyWith(checking: true);
    final result = await ref.read(updateCheckerProvider).check();
    state = state.copyWith(checking: false, result: result);
  }

  /// Quiet check at start-up: once per run, only when the setting allows it.
  /// Failures stay silent (offline is normal).
  Future<void> autoCheckOnce() async {
    if (_autoChecked || !ref.read(settingsProvider).autoUpdateCheck) return;
    _autoChecked = true;
    final result = await ref.read(updateCheckerProvider).check();
    if (result is UpdateAvailable) state = state.copyWith(result: result);
  }

  /// Downloads the new installer, runs it and quits.
  Future<void> install(UpdateAvailable update) async {
    if (state.progress != null) return;
    if (_working) {
      state = state.copyWith(problem: () => updateBusy);
      return;
    }
    state = state.copyWith(progress: () => 0, problem: () => null);
    final installer = ref.read(updateInstallerProvider);
    try {
      final file = await installer.fetch(
        installerUrl: update.installerUrl!,
        checksumsUrl: update.checksumsUrl!,
        onProgress: (p) {
          // Whole percents only, to avoid a rebuild per network chunk.
          if (p - (state.progress ?? 0) >= 0.01) {
            state = state.copyWith(progress: () => p);
          }
        },
      );
      // Something may have been started while downloading.
      if (_working) {
        state = state.copyWith(progress: () => null, problem: () => updateBusy);
        return;
      }
      await installer.run(file);
      ref.read(quitAppProvider)();
    } catch (e) {
      state = state.copyWith(progress: () => null, problem: () => '$e');
    }
  }

  /// True while quitting would cut a scan or a cleaning short.
  bool get _working {
    final scan = ref.read(scanControllerProvider);
    final junk = ref.read(junkControllerProvider);
    final dev = ref.read(devControllerProvider);
    return scan.phase == ScanPhase.scanning ||
        scan.cleaning ||
        junk.scanning ||
        junk.cleaning ||
        dev.scanning ||
        dev.cleaning ||
        ref.read(largeControllerProvider).cleaning;
  }

  void dismiss() {
    final a = state.available;
    if (a != null) state = state.copyWith(dismissed: a.version);
  }
}

/// Opens an https GitHub URL in the default browser. Anything else is refused.
Future<bool> openReleaseUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https' || uri.host != 'github.com') return false;
  await Process.run('rundll32', ['url.dll,FileProtocolHandler', uri.toString()]);
  return true;
}
