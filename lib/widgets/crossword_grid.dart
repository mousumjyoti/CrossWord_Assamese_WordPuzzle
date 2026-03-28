import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/puzzle_provider.dart';

class CrosswordGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var provider = Provider.of<PuzzleProvider>(context);
    if (provider.puzzle == null) {
      return Center(child: CircularProgressIndicator());
    }

    int n = provider.gridSize;
    // Calculate size of each cell
    double screenWidth = MediaQuery.of(context).size.width;
    double cellPad = 2.0;
    double containerPad = 16.0;
    double cellSize = (screenWidth - containerPad * 2) / n;

    return Container(
      padding: EdgeInsets.all(containerPad),
      child: Column(
        children: List.generate(n, (row) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(n, (col) {
              String key = "$row,$col";
              Cell? cell = provider.grid[key];
              
              if (cell == null) {
                // Empty block
                return Container(
                  width: cellSize,
                  height: cellSize,
                  margin: EdgeInsets.all(cellPad),
                  color: Colors.transparent, // Or dark block depending on style
                );
              }

              // Highlight logic
              bool isActiveCell = (row == provider.activeRow && col == provider.activeCol);
              bool isActiveLine = false;
              if (provider.activeDirection == "across" && row == provider.activeRow) {
                // Check if this cell is part of the active across clue
                if (provider.currentClue != null && cell.clues.contains(provider.currentClue)) {
                  isActiveLine = true;
                }
              } else if (provider.activeDirection == "down" && col == provider.activeCol) {
                // Check if this cell is part of the active down clue
                if (provider.currentClue != null && cell.clues.contains(provider.currentClue)) {
                  isActiveLine = true;
                }
              }

              Color bgColor = Colors.white;
              if (isActiveCell) {
                bgColor = Colors.yellow.withOpacity(0.5);
              } else if (isActiveLine) {
                bgColor = Colors.lightBlue.withOpacity(0.3);
              }

              return GestureDetector(
                onTap: () {
                  provider.selectCell(row, col);
                },
                child: Container(
                  width: cellSize,
                  height: cellSize,
                  margin: EdgeInsets.all(cellPad),
                  decoration: BoxDecoration(
                    color: bgColor,
                    border: Border.all(color: Colors.black54, width: 1.0),
                    borderRadius: BorderRadius.circular(1.0),
                  ),
                  child: Stack(
                    children: [
                      if (cell.number != null)
                        Positioned(
                          top: 2,
                          left: 2,
                          child: Text(
                            cell.number.toString(),
                            style: TextStyle(fontSize: max(cellSize * 0.25, 8.0), fontWeight: FontWeight.bold),
                          ),
                        ),
                      Center(
                        child: Text(
                          cell.currentValue,
                          style: TextStyle(
                            fontSize: max(cellSize * 0.5, 12.0),
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          );
        }),
      ),
    );
  }
}
