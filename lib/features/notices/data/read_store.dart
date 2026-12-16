import 'package:shared_preferences/shared_preferences.dart';

/// Persists which notice ids are read so the state survives an app restart.
class ReadStore {
  ReadStore(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'read_notice_ids';

  Set<String> load() => (_prefs.getStringList(_key) ?? const []).toSet();

  Future<void> addAll(Iterable<String> ids) =>
      _prefs.setStringList(_key, {...load(), ...ids}.toList());
}
