import 'package:notice_101/core/storage/key_value_store.dart';
import 'package:notice_101/core/storage/storage_keys.dart';

/// Persists the set of read notice ids. `null` means "never saved": the
/// server's own flags are used until the first local change.
class ReadStore {
  ReadStore(this._store);
  final LocalStorageService _store;

  Set<String>? load() =>
      _store.getStringList(StorageKeys.noticesReadIds)?.toSet();

  Future<void> save(Set<String> ids) =>
      _store.setStringList(StorageKeys.noticesReadIds, ids.toList());
}
