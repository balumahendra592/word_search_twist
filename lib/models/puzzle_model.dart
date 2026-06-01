class GridCell {
  final int row;
  final int col;
  const GridCell({required this.row, required this.col});

  @override
  bool operator ==(Object other) => other is GridCell && other.row == row && other.col == col;

  @override
  int get hashCode => row * 100 + col;
}

class WordPlacement {
  final String word;
  final int startRow;
  final int startCol;
  final int dirRow;
  final int dirCol;

  const WordPlacement({
    required this.word,
    required this.startRow,
    required this.startCol,
    required this.dirRow,
    required this.dirCol,
  });

  List<GridCell> get cells => List.generate(
        word.length,
        (i) => GridCell(row: startRow + dirRow * i, col: startCol + dirCol * i),
      );
}

class WordPuzzle {
  final int id;
  final String category;
  final int levelNumber;
  final int gridSize;
  final List<List<String>> grid;
  final List<WordPlacement> placements;
  final int coinReward;

  const WordPuzzle({
    required this.id,
    required this.category,
    required this.levelNumber,
    required this.gridSize,
    required this.grid,
    required this.placements,
    this.coinReward = 20,
  });

  List<String> get words => placements.map((p) => p.word).toList();
}
