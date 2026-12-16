/// Every persisted key in the app, in one place. Namespaced and versioned so
/// keys never collide and a format change can ship as `.v2` with a migration.
abstract final class StorageKeys {
  static const noticesReadIds = 'notices.read_ids.v1';
}
