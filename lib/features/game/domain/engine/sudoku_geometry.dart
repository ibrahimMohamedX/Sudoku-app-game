abstract final class SudokuGeometry {
  static const int size = 9;
  static const int cellCount = 81;
  static const int allDigits = 0x1FF;

  static int row(int cell) => cell ~/ 9;

  static int col(int cell) => cell % 9;

  static int box(int cell) => (cell ~/ 27) * 3 + (cell % 9) ~/ 3;

  static int bit(int digit) => 1 << (digit - 1);

  static int popCount(int mask) {
    var count = 0;
    var value = mask;
    while (value != 0) {
      value &= value - 1;
      count++;
    }
    return count;
  }

  static int lowestDigit(int mask) {
    if (mask == 0) {
      return 0;
    }
    var digit = 1;
    var value = mask;
    while (value & 1 == 0) {
      value >>= 1;
      digit++;
    }
    return digit;
  }

  static List<int> digitsOf(int mask) {
    return <int>[
      for (var digit = 1; digit <= 9; digit++)
        if (mask & bit(digit) != 0) digit,
    ];
  }

  static final List<List<int>> rows = List<List<int>>.generate(
    9,
    (r) => List<int>.generate(9, (c) => r * 9 + c, growable: false),
    growable: false,
  );

  static final List<List<int>> cols = List<List<int>>.generate(
    9,
    (c) => List<int>.generate(9, (r) => r * 9 + c, growable: false),
    growable: false,
  );

  static final List<List<int>> boxes = List<List<int>>.generate(9, (b) {
    final startRow = (b ~/ 3) * 3;
    final startCol = (b % 3) * 3;
    return <int>[
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++) (startRow + r) * 9 + startCol + c,
    ];
  }, growable: false);

  static final List<List<int>> units = <List<int>>[...rows, ...cols, ...boxes];

  static final List<List<int>> peers = List<List<int>>.generate(81, (cell) {
    final result = <int>{
      ...rows[row(cell)],
      ...cols[col(cell)],
      ...boxes[box(cell)],
    }..remove(cell);
    return List<int>.unmodifiable(result.toList()..sort());
  }, growable: false);

  static bool arePeers(int a, int b) {
    return a != b && (row(a) == row(b) || col(a) == col(b) || box(a) == box(b));
  }

  static int mirror(int cell) => 80 - cell;
}
