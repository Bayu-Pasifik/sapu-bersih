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

/// Keyboard shortcut plumbing. The shell bumps a counter; the visible page
/// listens and reacts. Only one cleanup page is on screen at a time.
final selectAllTickProvider = NotifierProvider<TickController, int>(TickController.new);

/// Bumped by the Delete key; the visible action bar runs its action.
final runTickProvider = NotifierProvider<TickController, int>(TickController.new);

class TickController extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}
