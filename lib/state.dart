import 'package:flutter/foundation.dart';

/// Tiny app-wide notifier: bump [logsChanged] after saving/deleting a log so
/// other tabs reload their data.
class AppState {
  static final ValueNotifier<int> logsChanged = ValueNotifier<int>(0);
}
