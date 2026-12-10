import 'package:flutter/material.dart';

import 'package:sudoku/core/core.dart';
import 'shared/theme/sudoku_design.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return DevCoreApp(title: 'Sudoku', design: SudokuDesign.build());
  }
}
