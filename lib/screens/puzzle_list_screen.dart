import 'package:flutter/material.dart';
import '../models/puzzle.dart';
import '../services/database_helper.dart';
import 'puzzle_screen.dart';
import 'package:provider/provider.dart';
import '../state/puzzle_provider.dart';

class PuzzleListScreen extends StatefulWidget {
  final String category;

  const PuzzleListScreen({Key? key, required this.category}) : super(key: key);

  @override
  _PuzzleListScreenState createState() => _PuzzleListScreenState();
}

class _PuzzleListScreenState extends State<PuzzleListScreen> {
  List<Puzzle> _puzzles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPuzzles();
  }

  Future<void> _loadPuzzles() async {
    final allPuzzles = await DatabaseHelper.instance.getAllPuzzles();
    setState(() {
      _puzzles = allPuzzles.where((p) => p.category == widget.category).toList();
      _isLoading = false;
    });
  }

  void _openPuzzle(Puzzle puzzle) {
    // Open the puzzle
    var provider = Provider.of<PuzzleProvider>(context, listen: false);
    
    // Simulate JSON based on the puzzle structure for the PuzzleProvider
    // Wait, PuzzleProvider needs JSON like from Supabase.
    Map<String, dynamic> puzzleJson = {
      "puzzle_id": puzzle.puzzleId,
      "theme": puzzle.theme,
      "category": puzzle.category,
      "grid_size": puzzle.gridSize,
      "clues": puzzle.clues.map((c) => {
        "number": c.number,
        "direction": c.direction,
        "clue": c.clue,
        "answer": c.answer,
        "row": c.row,
        "col": c.col
      }).toList(),
    };
    
    provider.loadPuzzle(puzzleJson);
    String title = puzzle.theme.isNotEmpty ? puzzle.theme : puzzle.puzzleId;
    Navigator.push(context, MaterialPageRoute(builder: (_) => PuzzleScreen(title: title)));
  }

  Widget _buildGridThumbnail(Puzzle puzzle) {
    // Create an empty boolean grid (false = black/blocked, true = white)
    List<List<bool>> grid = List.generate(puzzle.gridSize, (_) => List.generate(puzzle.gridSize, (_) => false));
    
    // Fill white spaces using clues
    for (var clue in puzzle.clues) {
      if (clue.direction == 'across') {
        for (int i = 0; i < clue.answer.length; i++) {
          if (clue.row < puzzle.gridSize && (clue.col + i) < puzzle.gridSize) {
            grid[clue.row][clue.col + i] = true;
          }
        }
      } else {
        for (int i = 0; i < clue.answer.length; i++) {
          if ((clue.row + i) < puzzle.gridSize && clue.col < puzzle.gridSize) {
            grid[clue.row + i][clue.col] = true;
          }
        }
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: GridView.builder(
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: puzzle.gridSize,
              crossAxisSpacing: 1,
              mainAxisSpacing: 1,
            ),
            itemCount: puzzle.gridSize * puzzle.gridSize,
            itemBuilder: (context, index) {
              int r = index ~/ puzzle.gridSize;
              int c = index % puzzle.gridSize;
              bool isWhite = grid[r][c];
              return Container(
                color: isWhite ? Colors.white : Colors.grey.shade800,
              );
            },
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.category, style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                Icon(Icons.star, color: Colors.yellowAccent),
                SizedBox(width: 4),
                Text("7", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator())
        : _puzzles.isEmpty 
          ? Center(child: Text("No puzzles available in this category."))
          : Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // 3 columns for thumbnails
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.8, // Taller than wide
                ),
                itemCount: _puzzles.length,
                itemBuilder: (context, index) {
                  final puzzle = _puzzles[index];
                  String title = puzzle.theme.isNotEmpty ? puzzle.theme : puzzle.puzzleId;
                  
                  return GestureDetector(
                    onTap: () => _openPuzzle(puzzle),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: _buildGridThumbnail(puzzle),
                            ),
                          ),
                          Container(
                            color: Colors.green.shade700,
                            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text("0/0", style: TextStyle(color: Colors.white70, fontSize: 9)),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
