import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Latest unexpected error, shown as a banner. Null when nothing is wrong.
final lastErrorProvider = NotifierProvider<LastError, String?>(LastError.new);

class LastError extends Notifier<String?> {
  @override
  String? build() => null;

  void report(Object error) => state = '$error';

  void dismiss() => state = null;
}
