import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Storage service. Features depend on this interface, never on a plugin, so
/// the backend (SharedPreferences, Hive, secure storage) can change in one place.
abstract interface class LocalStorageService {
  List<String>? getStringList(String key);
  Future<void> setStringList(String key, List<String> value);
  Future<void> remove(String key);
}

class SharedPrefsKeyValueStore implements LocalStorageService {
  SharedPrefsKeyValueStore(this._prefs);
  final SharedPreferences _prefs;

  @override
  List<String>? getStringList(String key) => _prefs.getStringList(key);

  @override
  Future<void> setStringList(String key, List<String> value) async {
    await _prefs.setStringList(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
}

/// Fallback when real storage can't start: the app still works, it just
/// forgets read state on restart.
class InMemoryKeyValueStore implements LocalStorageService {
  final _data = <String, List<String>>{};

  @override
  List<String>? getStringList(String key) => _data[key];

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      _data[key] = value;

  @override
  Future<void> remove(String key) async => _data.remove(key);
}

/// Overridden once in the bootstrap, with the already-initialized store.
final keyValueStoreProvider = Provider<LocalStorageService>(
  (ref) => throw UnimplementedError('keyValueStoreProvider must be overridden'),
);
