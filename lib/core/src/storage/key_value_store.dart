abstract interface class KeyValueStore {
  bool containsKey(String key);

  Object? read(String key);

  String? readString(String key);

  int? readInt(String key);

  bool? readBool(String key);

  double? readDouble(String key);

  List<String>? readStringList(String key);

  Future<bool> write(String key, Object value);

  Future<bool> remove(String key);

  Future<bool> clear({Set<String> preserve = const <String>{}});
}
