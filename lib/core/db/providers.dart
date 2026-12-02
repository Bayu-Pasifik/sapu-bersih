import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

/// The open database. Overridden in `main()` (and with an in-memory database
/// in tests); reading it without an override is a programming error.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw StateError('databaseProvider must be overridden'),
);

/// User-chosen folders that are never scanned or cleaned.
final exclusionsProvider =
    NotifierProvider<ExclusionsController, List<String>>(ExclusionsController.new);

class ExclusionsController extends Notifier<List<String>> {
  @override
  List<String> build() => ref.watch(databaseProvider).exclusions();

  void add(String path) {
    ref.read(databaseProvider).addExclusion(path);
    state = ref.read(databaseProvider).exclusions();
  }

  void remove(String path) {
    ref.read(databaseProvider).removeExclusion(path);
    state = ref.read(databaseProvider).exclusions();
  }
}

/// Cleaning history, newest first. Invalidate after recording a session.
final historyProvider = Provider<List<SessionRecord>>(
  (ref) => ref.watch(databaseProvider).listSessions(),
);
