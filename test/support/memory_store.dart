import 'package:sudoku/core/core.dart';

class MemoryStore implements KeyValueStore {
  final Map<String, Object> _data = <String, Object>{};

  /// How many writes have landed, so a test can assert that something did not
  /// write when it should not have.
  int writes = 0;

  @override
  bool containsKey(String key) => _data.containsKey(key);

  @override
  Object? read(String key) => _data[key];

  @override
  String? readString(String key) {
    final value = _data[key];
    return value is String ? value : null;
  }

  @override
  int? readInt(String key) {
    final value = _data[key];
    return value is int ? value : null;
  }

  @override
  bool? readBool(String key) {
    final value = _data[key];
    return value is bool ? value : null;
  }

  @override
  double? readDouble(String key) {
    final value = _data[key];
    return value is double ? value : null;
  }

  @override
  List<String>? readStringList(String key) {
    final value = _data[key];
    return value is List<String> ? value : null;
  }

  @override
  Future<bool> write(String key, Object value) async {
    writes++;
    _data[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    _data.remove(key);
    return true;
  }

  @override
  Future<bool> clear({Set<String> preserve = const <String>{}}) async {
    _data.removeWhere((key, _) => !preserve.contains(key));
    return true;
  }
}
