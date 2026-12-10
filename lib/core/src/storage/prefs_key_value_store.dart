import 'package:shared_preferences/shared_preferences.dart';

import 'key_value_store.dart';

class PrefsKeyValueStore implements KeyValueStore {
  PrefsKeyValueStore._(this._prefs);

  final SharedPreferences _prefs;

  static Future<PrefsKeyValueStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PrefsKeyValueStore._(prefs);
  }

  @override
  bool containsKey(String key) => _prefs.containsKey(key);

  @override
  Object? read(String key) => _prefs.get(key);

  @override
  String? readString(String key) => _prefs.getString(key);

  @override
  int? readInt(String key) => _prefs.getInt(key);

  @override
  bool? readBool(String key) => _prefs.getBool(key);

  @override
  double? readDouble(String key) => _prefs.getDouble(key);

  @override
  List<String>? readStringList(String key) => _prefs.getStringList(key);

  @override
  Future<bool> write(String key, Object value) async {
    if (value is String) {
      return _prefs.setString(key, value);
    }
    if (value is int) {
      return _prefs.setInt(key, value);
    }
    if (value is bool) {
      return _prefs.setBool(key, value);
    }
    if (value is double) {
      return _prefs.setDouble(key, value);
    }
    if (value is List<String>) {
      return _prefs.setStringList(key, value);
    }
    return false;
  }

  @override
  Future<bool> remove(String key) => _prefs.remove(key);

  @override
  Future<bool> clear({Set<String> preserve = const <String>{}}) async {
    if (preserve.isEmpty) {
      return _prefs.clear();
    }
    final saved = <String, Object>{};
    for (final key in preserve) {
      final value = _prefs.get(key);
      if (value != null) {
        saved[key] = value;
      }
    }
    final cleared = await _prefs.clear();
    if (!cleared) {
      return false;
    }
    var restored = true;
    for (final entry in saved.entries) {
      final written = await write(entry.key, entry.value);
      restored = restored && written;
    }
    return restored;
  }
}
