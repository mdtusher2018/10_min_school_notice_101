import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/storage/key_value_store.dart';
import 'package:notice_101/core/storage/storage_keys.dart';

/// What the mock server does with the next list request.
enum LoadScenario { normal, fail, empty }

class DebugState {
  const DebugState({
    this.nextLoad = LoadScenario.normal,
    this.failNextSave = false,
    this.epoch = 0,
    this.dataVersion = 0,
  });

  /// One-shot: consumed by the next list request, then back to `normal`.
  final LoadScenario nextLoad;

  /// One-shot: consumed by the next save request.
  final bool failNextSave;

  /// Bumped by every reload action. Providers that watch [debugEpochProvider]
  /// are rebuilt from scratch (clean state) and fetch again immediately.
  final int epoch;

  /// Bumped by reset. The mock server re-seeds itself when it sees a new value.
  final int dataVersion;

  DebugState copyWith({
    LoadScenario? nextLoad,
    bool? failNextSave,
    int? epoch,
    int? dataVersion,
  }) => DebugState(
    nextLoad: nextLoad ?? this.nextLoad,
    failNextSave: failNextSave ?? this.failNextSave,
    epoch: epoch ?? this.epoch,
    dataVersion: dataVersion ?? this.dataVersion,
  );
}

/// The reviewer's remote control. Every action changes Riverpod state; the
/// providers that depend on it clean themselves and refetch. Nothing waits for
/// "the next API call", and nothing outside `core/debug` knows the mock exists.
class DebugController extends Notifier<DebugState> {
  @override
  DebugState build() => const DebugState();

  /// Clean reload: skeleton, then data.
  void showLoading() => _reload();

  /// Clean reload that fails: skeleton, then the error screen.
  void showError() => _reload(nextLoad: LoadScenario.fail);

  /// Clean reload that returns no notices: skeleton, then the empty screen.
  void showEmpty() => _reload(nextLoad: LoadScenario.empty);

  /// The next save (tap, swipe or mark all) fails once, so you can see the rollback.
  void failNextSave() => state = state.copyWith(failNextSave: true);

  /// Back to a clean slate: forgets saved read state, re-seeds the mock server,
  /// clears switches, then reloads everything.
  Future<void> resetDemoData() async {
    await ref.read(keyValueStoreProvider).remove(StorageKeys.noticesReadIds);
    state = DebugState(
      epoch: state.epoch + 1,
      dataVersion: state.dataVersion + 1,
    );
  }

  void _reload({LoadScenario nextLoad = LoadScenario.normal}) {
    state = state.copyWith(nextLoad: nextLoad, epoch: state.epoch + 1);
  }

  // --- Used by the mock server (core/debug/mock_notices_adapter.dart) ---

  int get dataVersion => state.dataVersion;

  LoadScenario takeLoadScenario() {
    final scenario = state.nextLoad;
    if (scenario != LoadScenario.normal) {
      state = state.copyWith(nextLoad: LoadScenario.normal);
    }
    return scenario;
  }

  bool takeSaveFailure() {
    final armed = state.failNextSave;
    if (armed) state = state.copyWith(failNextSave: false);
    return armed;
  }
}

final debugControllerProvider = NotifierProvider<DebugController, DebugState>(
  DebugController.new,
);

/// Watch this from any provider that should rebuild clean on a debug reload.
/// Only the epoch is selected, so consuming a one-shot switch never triggers it.
final debugEpochProvider = Provider<int>(
  (ref) => ref.watch(debugControllerProvider.select((s) => s.epoch)),
);
