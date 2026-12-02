import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global simulation switch. On by default so nothing is removed until the
/// user turns it off on purpose.
final simulateProvider =
    NotifierProvider<SimulateController, bool>(SimulateController.new);

class SimulateController extends Notifier<bool> {
  @override
  bool build() => true;

  void set(bool value) => state = value;
}
