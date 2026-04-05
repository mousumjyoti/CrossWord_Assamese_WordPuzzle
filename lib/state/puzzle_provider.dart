import 'package:flutter/material.dart';
import 'package:characters/characters.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/puzzle.dart';

class Cell {
  final int row;
  final int col;
  final String correctValue;
  int? number; // The clue number if it's the start of a word
  String currentValue = "";
  final List<PuzzleClue> clues; // Which clues this cell is part of

  Cell({
    required this.row,
    required this.col,
    required this.correctValue,
    this.number,
    required this.clues,
  });

  bool get isCorrect => currentValue == correctValue;
}

class PuzzleProvider with ChangeNotifier {
  Puzzle? _puzzle;
  Map<String, Cell> _grid = {}; // Key: "$row,$col"
  
  int _activeRow = -1;
  int _activeCol = -1;
  String _activeDirection = "across"; // "across" or "down"
  
  PuzzleProvider() {
    _loadProgress();
  }

  Puzzle? get puzzle => _puzzle;
  Map<String, Cell> get grid => _grid;
  int get gridSize => _puzzle?.gridSize ?? 0;
  
  int get activeRow => _activeRow;
  int get activeCol => _activeCol;
  String get activeDirection => _activeDirection;

  Cell? get activeCell => _grid["$_activeRow,$_activeCol"];
  
  PuzzleClue? get currentClue {
    if (_puzzle == null || activeCell == null) return null;
    try {
      return activeCell!.clues.firstWhere((c) => c.direction == _activeDirection);
    } catch (e) {
      if (activeCell!.clues.isNotEmpty) {
        return activeCell!.clues.first;
      }
      return null;
    }
  }

  void loadPuzzle(Map<String, dynamic> json) {
    _puzzle = Puzzle.fromJson(json);
    _initializeGrid();
    notifyListeners();
  }

  void _initializeGrid() {
    _grid.clear();
    if (_puzzle == null) return;

    for (var clue in _puzzle!.clues) {
      // Split the answer into Assamese characters using characters package
      var chars = clue.answer.characters.toList();
      int r = clue.row;
      int c = clue.col;

      for (int i = 0; i < chars.length; i++) {
        String key = "$r,$c";
        if (!_grid.containsKey(key)) {
          _grid[key] = Cell(
            row: r,
            col: c,
            correctValue: chars[i],
            number: i == 0 ? clue.number : null,
            clues: [clue],
          );
        } else {
          // If it already exists (intersection), just add this clue
          _grid[key]!.clues.add(clue);
          if (i == 0 && _grid[key]!.number == null) {
            _grid[key]!.number = clue.number;
          }
        }

        if (clue.direction == "across") {
          c++;
        } else {
          r++;
        }
      }
    }
    
    // Set initial active cell
    if (_grid.values.isNotEmpty) {
      var first = _grid.values.first;
      _activeRow = first.row;
      _activeCol = first.col;
      _activeDirection = first.clues.first.direction;
    }
  }

  void selectCell(int row, int col) {
    var cell = _grid["$row,$col"];
    if (cell != null) {
      if (_activeRow == row && _activeCol == col) {
        // Toggle direction if clicked again
        if (cell.clues.length > 1) {
          _activeDirection = _activeDirection == "across" ? "down" : "across";
        }
      } else {
        _activeRow = row;
        _activeCol = col;
        // set direction to one of the valid clues
        try {
          cell.clues.firstWhere((c) => c.direction == _activeDirection);
        } catch (e) {
          _activeDirection = cell.clues.first.direction;
        }
      }
      notifyListeners();
    }
  }

  void inputChar(String char) {
    if (activeCell == null) return;
    
    List<String> modifiers = ['া', 'ি', 'ী', 'ু', 'ূ', 'ৃ', 'ে', 'ৈ', 'ো', 'ৌ', 'ং', 'ঃ', 'ঁ', '্'];
    
    if (modifiers.contains(char)) {
      activeCell!.currentValue += char;
    } else {
      if (activeCell!.currentValue.isEmpty) {
        activeCell!.currentValue = char;
      } else if (activeCell!.currentValue.endsWith('্')) {
        activeCell!.currentValue += char;
      } else {
        // Auto-advance
        _moveToNextCell();
        if (activeCell != null) {
          activeCell!.currentValue = char;
        }
      }
    }
    _saveProgress();
    notifyListeners();
  }

  void deleteChar() {
    if (activeCell != null) {
      if (activeCell!.currentValue.isNotEmpty) {
        String current = activeCell!.currentValue;
        activeCell!.currentValue = current.substring(0, current.length - 1);
        _saveProgress();
      } else {
        _moveToPrevCell();
        if (activeCell != null) {
           activeCell!.currentValue = "";
           _saveProgress();
        }
      }
      notifyListeners();
    }
  }

  void revealLetter() {
    if (activeCell != null) {
       activeCell!.currentValue = activeCell!.correctValue;
       _saveProgress();
       notifyListeners();
    }
  }

  void revealWord() {
    if (currentClue == null) return;
    int r = currentClue!.row;
    int c = currentClue!.col;
    for (var char in currentClue!.answer.characters) {
      String key = "$r,$c";
      if (_grid.containsKey(key)) {
        _grid[key]!.currentValue = _grid[key]!.correctValue;
      }
      if (currentClue!.direction == "across") c++;
      else r++;
    }
    _saveProgress();
    notifyListeners();
  }

  void _moveToNextCell() {
    if (activeCell == null || currentClue == null) return;
    int nextR = _activeRow;
    int nextC = _activeCol;
    
    if (_activeDirection == "across") {
      nextC++;
    } else {
      nextR++;
    }
    
    String nextKey = "$nextR,$nextC";
    if (_grid.containsKey(nextKey) && _grid[nextKey]!.clues.contains(currentClue)) {
      _activeRow = nextR;
      _activeCol = nextC;
    }
  }

  void _moveToPrevCell() {
    if (activeCell == null || currentClue == null) return;
    int prevR = _activeRow;
    int prevC = _activeCol;
    
    if (_activeDirection == "across") {
      prevC--;
    } else {
      prevR--;
    }
    
    String prevKey = "$prevR,$prevC";
    if (_grid.containsKey(prevKey) && _grid[prevKey]!.clues.contains(currentClue)) {
      _activeRow = prevR;
      _activeCol = prevC;
    }
  }

  Future<void> _saveProgress() async {
    if (_puzzle == null) return;
    final prefs = await SharedPreferences.getInstance();
    
    // Use json conversion for simplicity, here we just save string
    Map<String, String> progress = {};
    _grid.forEach((key, cell) {
      if (cell.currentValue.isNotEmpty) {
        progress[key] = cell.currentValue;
      }
    });
    
    String str = progress.entries.map((e) => "${e.key}:${e.value}").join("|");
    await prefs.setString("progress_${_puzzle!.puzzleId}", str);
  }

  Future<void> _loadProgress() async {
    if (_puzzle == null) return;
    final prefs = await SharedPreferences.getInstance();
    String? str = prefs.getString("progress_${_puzzle!.puzzleId}");
    if (str != null && str.isNotEmpty) {
      var parts = str.split("|");
      for (var p in parts) {
        var kv = p.split(":");
        if (kv.length == 2) {
          if (_grid.containsKey(kv[0])) {
            _grid[kv[0]]!.currentValue = kv[1];
          }
        }
      }
    }
  }
}
