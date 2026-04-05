class PuzzleClue {
  final int number;
  final String direction; // "across" or "down"
  final String clue;
  final String answer;
  final int row;
  final int col;

  PuzzleClue({
    required this.number,
    required this.direction,
    required this.clue,
    required this.answer,
    required this.row,
    required this.col,
  });

  factory PuzzleClue.fromJson(Map<String, dynamic> json) {
    return PuzzleClue(
      number: json['number'] ?? 0,
      direction: json['direction']?.toString() ?? '',
      clue: json['clue']?.toString() ?? '',
      answer: json['answer']?.toString() ?? '',
      row: json['row'] ?? 0,
      col: json['col'] ?? 0,
    );
  }
}

class Puzzle {
  final String puzzleId;
  final String category;
  final String theme;
  final int gridSize;
  final List<PuzzleClue> clues;

  Puzzle({
    required this.puzzleId,
    required this.category,
    required this.theme,
    required this.gridSize,
    required this.clues,
  });

  factory Puzzle.fromJson(Map<String, dynamic> json) {
    return Puzzle(
      puzzleId: json['puzzle_id']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      theme: json['theme']?.toString() ?? '',
      gridSize: json['grid_size'] ?? 10,
      clues: json['clues'] != null 
          ? (json['clues'] as List).map((c) => PuzzleClue.fromJson(c)).toList()
          : [],
    );
  }
}
