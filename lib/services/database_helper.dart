import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/puzzle.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('crossword.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 2, onCreate: _createDB, onUpgrade: _onUpgrade);
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE puzzles ADD COLUMN category TEXT DEFAULT \'\'');
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE puzzles (
        puzzle_id TEXT PRIMARY KEY,
        category TEXT DEFAULT '',
        theme TEXT NOT NULL,
        grid_size INTEGER NOT NULL
      )
    ''');
    
    await db.execute('''
      CREATE TABLE clues (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        puzzle_id TEXT NOT NULL,
        number INTEGER NOT NULL,
        direction TEXT NOT NULL,
        clue TEXT NOT NULL,
        answer TEXT NOT NULL,
        row INTEGER NOT NULL,
        col INTEGER NOT NULL,
        FOREIGN KEY (puzzle_id) REFERENCES puzzles (puzzle_id)
      )
    ''');
  }

  Future<void> cachePuzzle(Puzzle puzzle) async {
    final db = await instance.database;
    await db.insert(
      'puzzles',
      {
        'puzzle_id': puzzle.puzzleId,
        'category': puzzle.category,
        'theme': puzzle.theme,
        'grid_size': puzzle.gridSize,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Delete existing clues for this puzzle
    await db.delete('clues', where: 'puzzle_id = ?', whereArgs: [puzzle.puzzleId]);

    for (var clue in puzzle.clues) {
      await db.insert('clues', {
        'puzzle_id': puzzle.puzzleId,
        'number': clue.number,
        'direction': clue.direction,
        'clue': clue.clue,
        'answer': clue.answer,
        'row': clue.row,
        'col': clue.col,
      });
    }
  }

  Future<List<Puzzle>> getAllPuzzles() async {
    final db = await instance.database;
    final puzzlesQuery = await db.query('puzzles');
    
    List<Puzzle> results = [];
    for (var p in puzzlesQuery) {
      final puzzleId = p['puzzle_id'] as String;
      final cluesQuery = await db.query('clues', where: 'puzzle_id = ?', whereArgs: [puzzleId]);
      
      List<PuzzleClue> clues = cluesQuery.map((c) => PuzzleClue(
        number: c['number'] as int,
        direction: c['direction'] as String,
        clue: c['clue'] as String,
        answer: c['answer'] as String,
        row: c['row'] as int,
        col: c['col'] as int,
      )).toList();
      
      results.add(Puzzle(
        puzzleId: puzzleId,
        category: p['category'] as String? ?? '',
        theme: p['theme'] as String,
        gridSize: p['grid_size'] as int,
        clues: clues,
      ));
    }
    return results;
  }

  Future<void> syncPuzzlesFromCloud() async {
    try {
      final supabase = Supabase.instance.client;
      final data = await supabase.from('puzzles').select('*, clues(*)');
      
      for (var row in data) {
        final Puzzle puzzle = Puzzle.fromJson(row);
        await cachePuzzle(puzzle);
      }
    } catch (e) {
      print('Sync Error: $e');
    }
  }
}
