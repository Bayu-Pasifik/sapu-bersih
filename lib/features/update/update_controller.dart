import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/update/update_checker.dart';
import '../settings/settings_controller.dart';

final updateCheckerProvider = Provider<UpdateChecker>((ref) => const UpdateChecker());

class UpdateState {
  const UpdateState({this.checking = false, this.result, this.dismissed});

  final bool checking;
  final UpdateResult? result;

  /// Version whose banner the user closed; it is not shown again.
  final String? dismissed;

  UpdateAvailable? get available {
    final r = result;
    if (r is UpdateAvailable && r.version != dismissed) return r;
    return null;
  }

  UpdateState copyWith({
    bool? checking,
    UpdateResult? result,
    String? dismissed,
  }) =>
      UpdateState(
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
