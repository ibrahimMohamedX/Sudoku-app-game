import 'dart:math';

abstract final class IdGenerator {
  static final Random _random = Random();

  static int numeric({int length = 8}) {
    if (length < 1 || length > 18) {
      throw RangeError.range(length, 1, 18, 'length');
    }
    var result = _random.nextInt(9) + 1;
    for (var i = 1; i < length; i++) {
      result = result * 10 + _random.nextInt(10);
    }
    return result;
  }

  static String token({int length = 32}) {
    if (length < 8 || length > 256) {
      throw RangeError.range(length, 8, 256, 'length');
    }
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final secure = Random.secure();
    return List<String>.generate(
      length,
      (_) => chars[secure.nextInt(chars.length)],
    ).join();
  }
}
