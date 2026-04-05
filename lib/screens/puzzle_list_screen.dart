import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
  String dropdownValue = 'All puzzles';

  @override
  void initState() {
    super.initState();
    _loadPuzzles();
  }

  Future<void> _loadPuzzles() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final supabase = Supabase.instance.client;
      final data = await supabase.from('puzzles').select('*, clues(*)');
      
      List<Puzzle> fetchedPuzzles = [];
      for (var row in data) {
        try {
          final puzzle = Puzzle.fromJson(row);
          
          // Use more lenient check for category 
          bool matchesCategory = puzzle.category.trim() == widget.category.trim() || 
                                 puzzle.category.contains(widget.category.trim()) ||
                                 (widget.category == 'Themed' && puzzle.category.contains('বিষয়ভিত্তিক'));
                                 
          if (matchesCategory) {
            fetchedPuzzles.add(puzzle);
          }
          
          // Cache *after* adding to list, so DB errors don't hide the puzzle from the session
          await DatabaseHelper.instance.cachePuzzle(puzzle);
        } catch (e) {
          print("Error processing puzzle row: \$e");
        }
      }

      if (mounted) {
        setState(() {
          _puzzles = fetchedPuzzles;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching from supabase: \$e");
      final allPuzzles = await DatabaseHelper.instance.getAllPuzzles();
      if (mounted) {
        setState(() {
          _puzzles = allPuzzles.where((p) {
             return p.category.trim() == widget.category.trim() || 
                    p.category.contains(widget.category.trim()) ||
                    (widget.category == 'Themed' && p.category.contains('বিষয়ভিত্তিক'));
          }).toList();
          _isLoading = false;
        });
      }
    }
  }

  void _openPuzzle(Puzzle puzzle) {
    var provider = Provider.of<PuzzleProvider>(context, listen: false);
    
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
    // Standard mock checkerboard if no clues
    if (puzzle.clues.isEmpty) {
        return GridView.builder(
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: puzzle.gridSize,
              crossAxisSpacing: 1,
              mainAxisSpacing: 1,
            ),
            itemCount: puzzle.gridSize * puzzle.gridSize,
            itemBuilder: (context, index) {
              return Container(
                color: (index % 3 == 0) ? Colors.grey.shade800 : Colors.white,
              );
            },
        );
    }
    
    List<List<bool>> grid = List.generate(puzzle.gridSize, (_) => List.generate(puzzle.gridSize, (_) => false));
    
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

  @override
  Widget build(BuildContext context) {
    String displayCategory = widget.category == "বিষয়ভিত্তিক" ? "Themed" : widget.category;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(displayCategory, style: TextStyle(fontWeight: FontWeight.normal, fontSize: 20)),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                Icon(Icons.star, color: Colors.yellowAccent, size: 20),
                SizedBox(width: 4),
                Text("7", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator())
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Colors.white,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: dropdownValue,
                    icon: Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
                    isExpanded: true,
                    style: TextStyle(color: Colors.grey.shade800, fontSize: 16),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownValue = newValue!;
                      });
                    },
                    items: <String>['All puzzles', 'Completed', 'In Progress']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Expanded(
                child: _puzzles.isEmpty 
                  ? Center(child: Text("No puzzles available in this category."))
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3, 
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.75, 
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
                                border: Border.all(color: Colors.grey.shade200),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: Offset(0, 2))
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(6.0),
                                      child: _buildGridThumbnail(puzzle),
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade700,
                                      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(8), bottomRight: Radius.circular(8))
                                    ),
                                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            title,
                                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text("0/19", style: TextStyle(color: Colors.white70, fontSize: 10)),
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
              ),
            ],
          ),
    );
  }
}
