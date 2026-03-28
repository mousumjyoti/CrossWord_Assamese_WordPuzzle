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
      number: json['number'],
      direction: json['direction'],
      clue: json['clue'],
      answer: json['answer'],
      row: json['row'],
      col: json['col'],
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
      puzzleId: json['puzzle_id'],
      category: json['category'] ?? '',
      theme: json['theme'],
      gridSize: json['grid_size'],
      clues: (json['clues'] as List)
          .map((c) => PuzzleClue.fromJson(c))
          .toList(),
    );
  }
}
