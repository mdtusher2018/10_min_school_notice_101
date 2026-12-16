import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/debug/debug_controller.dart';
import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/core/debug/mock_notices_adapter.dart';
import 'package:notice_101/core/storage/key_value_store.dart';
import 'package:notice_101/core/storage/storage_keys.dart';

final mockNoticesAdapterProvider = Provider<MockNoticesAdapter>(
  (ref) =>
      MockNoticesAdapter(debug: ref.read(debugControllerProvider.notifier)),
);

/// Everything a demo needs to get back to a clean slate.
class DebugTools {
  DebugTools({required this.flags, required this.adapter, required this.store});

  final DebugFlags flags;
  final MockNoticesAdapter adapter;
  final LocalStorageService store;

  Future<void> resetDemoData() async {
    flags.reset();
    await store.remove(StorageKeys.noticesReadIds);
  }
}

final debugToolsProvider = Provider<DebugTools>(
  (ref) => DebugTools(
    flags: ref.watch(debugFlagsProvider),
    adapter: ref.watch(mockNoticesAdapterProvider),
    store: ref.watch(keyValueStoreProvider),
  ),
);
