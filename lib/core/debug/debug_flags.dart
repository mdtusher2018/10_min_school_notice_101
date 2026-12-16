import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Debug switches that make the *next* mock request misbehave exactly once.
class DebugFlags {
  bool failNextLoad = false;
  bool failNextSave = false;
  bool emptyNextLoad = false;

  bool takeLoadFailure() => _take(failNextLoad, () => failNextLoad = false);
  bool takeSaveFailure() => _take(failNextSave, () => failNextSave = false);
  bool takeEmptyLoad() => _take(emptyNextLoad, () => emptyNextLoad = false);

  void reset() {
    failNextLoad = false;
    failNextSave = false;
    emptyNextLoad = false;
  }

  bool _take(bool value, void Function() clear) {
    if (value) clear();
    return value;
  }
}

final debugFlagsProvider = Provider<DebugFlags>((ref) => DebugFlags());
