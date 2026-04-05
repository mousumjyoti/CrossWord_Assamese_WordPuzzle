import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../state/puzzle_provider.dart';
import '../widgets/crossword_grid.dart';
import '../widgets/assamese_keyboard.dart';
import '../models/puzzle.dart';

class PuzzleScreen extends StatefulWidget {
  final String title;

  PuzzleScreen({required this.title});

  @override
  _PuzzleScreenState createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 4));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.lightbulb_outline), // Hint Icon
            onSelected: (value) {
              var provider = Provider.of<PuzzleProvider>(context, listen: false);
              if (value == 'letter') {
                provider.revealLetter();
              } else if (value == 'word') {
                provider.revealWord();
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem(
                  value: 'letter',
                  child: Text("এটা আখৰ দেখুৱাওক (Reveal Letter)"),
                ),
                PopupMenuItem(
                  value: 'word',
                  child: Text("শব্দটো দেখুৱাওক (Reveal Word)"),
                ),
              ];
            },
          ),
          IconButton(
            icon: Icon(Icons.check),
            onPressed: () {
              _checkCompletion(context);
            },
          )
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: CrosswordGrid(),
                ),
              ),
              _buildClueSection(context),
              AssameseKeyboard(),
            ],
          ),
          Align(
            alignment: Alignment.center,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.red,
                Colors.yellow,
              ],
              numberOfParticles: 80,
              gravity: 0.1,
              emissionFrequency: 0.05,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClueSection(BuildContext context) {
    var provider = Provider.of<PuzzleProvider>(context);
    PuzzleClue? currentClue = provider.currentClue;
    
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        children: [
          // Direction Tabs Mimic (visual)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildDirectionTab("সমান্তৰাল (ACROSS)", provider.activeDirection == "across"),
              SizedBox(width: 16),
              _buildDirectionTab("উলম্ব (DOWN)", provider.activeDirection == "down"),
            ],
          ),
          SizedBox(height: 12),
          // Clue text
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios, color: Colors.teal.shade700, size: 16),
                onPressed: () {
                   // Navigate previous clue logic
                },
              ),
              Expanded(
                child: Text(
                  currentClue != null ? "${currentClue.number}. ${currentClue.clue}" : "",
                  style: TextStyle(color: Colors.teal.shade900, fontSize: 16, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: Icon(Icons.arrow_forward_ios, color: Colors.teal.shade700, size: 16),
                onPressed: () {
                   // Navigate next clue logic
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionTab(String text, bool isActive) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? Colors.teal.shade100 : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isActive ? Colors.teal.shade600 : Colors.grey.shade300),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isActive ? Colors.teal.shade800 : Colors.grey.shade600, 
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal
        ),
      ),
    );
  }

  void _checkCompletion(BuildContext context) {
    var provider = Provider.of<PuzzleProvider>(context, listen: false);
    bool allCorrect = true;
    for (var cell in provider.grid.values) {
       if (cell.currentValue != cell.correctValue) {
         allCorrect = false;
         break;
       }
    }
    
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(allCorrect ? 'শুভেচ্ছা!' : 'চেষ্টা কৰক!'),
        content: Text(allCorrect ? 'আপুনি শব্দ-শৃংখলটো সম্পূৰ্ণ কৰিলে।' : 'কিছুমান উত্তৰ ভুল বা খালী আছে।'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (allCorrect) {
                _confettiController.play();
              }
            },
            child: Text('OK'),
          )
        ],
      )
    );
  }
}
