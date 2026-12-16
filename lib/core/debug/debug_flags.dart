import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Debug switches that make the *next* mock request misbehave exactly once,
/// so reviewers can see the error state, the empty state and the rollback.
class DebugFlags {
  bool failNextLoad = false;
  bool failNextSave = false;
  bool emptyNextLoad = false;

  bool takeLoadFailure() => _take(failNextLoad, () => failNextLoad = false);
  bool takeSaveFailure() => _take(failNextSave, () => failNextSave = false);
  bool takeEmptyLoad() => _take(emptyNextLoad, () => emptyNextLoad = false);

  bool _take(bool value, void Function() reset) {
    if (value) reset();
    return value;
  }
}

/// Overridden in `main.dart` (composition root).
final debugFlagsProvider = Provider<DebugFlags>(
  (ref) => throw UnimplementedError('debugFlagsProvider must be overridden'),
);
