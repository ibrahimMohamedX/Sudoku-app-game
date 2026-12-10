enum SudokuDifficulty {
  easy(minClues: 36, maxClues: 42, label: 'Easy'),
  medium(minClues: 30, maxClues: 35, label: 'Medium'),
  hard(minClues: 26, maxClues: 30, label: 'Hard'),
  expert(minClues: 22, maxClues: 27, label: 'Expert');

  const SudokuDifficulty({
    required this.minClues,
    required this.maxClues,
    required this.label,
  });

  final int minClues;
  final int maxClues;
  final String label;

  static SudokuDifficulty fromName(String? name) {
    for (final value in SudokuDifficulty.values) {
      if (value.name == name) {
        return value;
      }
    }
    return SudokuDifficulty.easy;
  }
}

enum SudokuTechnique {
  nakedSingle(tier: 0),
  hiddenSingle(tier: 0),
  pointing(tier: 1),
  claiming(tier: 1),
  nakedPair(tier: 1),
  hiddenPair(tier: 2),
  nakedTriple(tier: 2),
  xWing(tier: 2),
  xyWing(tier: 3);

  const SudokuTechnique({required this.tier});

  final int tier;
}
