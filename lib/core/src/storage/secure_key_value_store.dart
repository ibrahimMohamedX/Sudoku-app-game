import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../utils/logging/app_logger.dart';
import 'key_value_store.dart';

class SecureKeyValueStore implements KeyValueStore {
  SecureKeyValueStore._(this._storage, this._cache);

  final FlutterSecureStorage _storage;
  final Map<String, String> _cache;

  static Future<SecureKeyValueStore> create({
    FlutterSecureStorage? storage,
  }) async {
    final backend = storage ?? const FlutterSecureStorage();
    Map<String, String> values;
    try {
      values = await backend.readAll();
    } catch (error) {
      AppLogger.warning(
        'SecureKeyValueStore: secure storage could not be read, '
        'starting empty without deleting anything',
        error: error,
        tag: 'storage',
      );
      values = <String, String>{};
    }
    return SecureKeyValueStore._(backend, Map<String, String>.of(values));
  }

  Future<bool> adoptKeys(KeyValueStore from, Iterable<String> keys) async {
    var allMoved = true;
    for (final key in keys) {
      if (!from.containsKey(key)) {
        continue;
      }
      final value = from.readString(key);
      if (value == null) {
        allMoved = false;
        AppLogger.warning(
          'SecureKeyValueStore: "$key" is not a string, kept in place',
          tag: 'storage',
        );
        continue;
      }
      if (!containsKey(key)) {
        final written = await write(key, value);
        if (!written || readString(key) != value) {
          allMoved = false;
          AppLogger.warning(
            'SecureKeyValueStore: could not move "$key", kept in place',
            tag: 'storage',
          );
          continue;
        }
      }
      await from.remove(key);
    }
    return allMoved;
  }

  @override
  bool containsKey(String key) => _cache.containsKey(key);

  @override
  Object? read(String key) => _cache[key];

  @override
  String? readString(String key) => _cache[key];

  @override
  int? readInt(String key) => int.tryParse(_cache[key] ?? '');

  @override
  bool? readBool(String key) {
    final raw = _cache[key];
    if (raw == null) {
      return null;
    }
    return raw == 'true';
  }

  @override
  double? readDouble(String key) => double.tryParse(_cache[key] ?? '');

  @override
  List<String>? readStringList(String key) {
    final raw = _cache[key];
    if (raw == null) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((item) => '$item').toList();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  Future<bool> write(String key, Object value) async {
    final text = value is List ? jsonEncode(value) : '$value';
    try {
      await _storage.write(key: key, value: text);
      _cache[key] = text;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> remove(String key) async {
    try {
      await _storage.delete(key: key);
      _cache.remove(key);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> clear({Set<String> preserve = const <String>{}}) async {
    final keys = _cache.keys.where((key) => !preserve.contains(key)).toList();
    try {
      for (final key in keys) {
        await _storage.delete(key: key);
        _cache.remove(key);
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
