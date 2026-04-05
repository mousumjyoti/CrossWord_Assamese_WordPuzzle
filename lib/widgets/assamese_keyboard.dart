import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/puzzle_provider.dart';

class AssameseKeyboard extends StatefulWidget {
  @override
  _AssameseKeyboardState createState() => _AssameseKeyboardState();
}

class _AssameseKeyboardState extends State<AssameseKeyboard> {
  bool isShift = false;

  final List<List<String>> row1Normal = [
    ['ৌ', 'ৈ', 'া', 'ী', 'ূ', 'ব', 'হ', 'গ', 'ড', 'জ', 'ড়']
  ];
  final List<List<String>> row2Normal = [
    ['ো', 'ে', '্', 'ি', 'ু', 'প', 'ৰ', 'ক', 'ত', 'চ', 'ট']
  ];
  final List<List<String>> row3Normal = [
    ['ঁ', 'ং', 'ম', 'ন', 'ৱ', 'ল', 'স', 'য']
  ];

  final List<List<String>> row1Shift = [
    ['ঔ', 'ঐ', 'আ', 'ঈ', 'ঊ', 'ভ', 'ঙ', 'ঘ', 'ঢ', 'ঝ', 'ঢ়']
  ];
  final List<List<String>> row2Shift = [
    ['ও', 'এ', 'অ', 'ই', 'উ', 'ফ', 'খ', 'থ', 'ছ', 'ঠ']
  ];
  final List<List<String>> row3Shift = [
    ['অঁ', 'ঃ', 'ণ', 'শ', 'ষ', 'য়', 'ক্ষ', 'জ্ঞ']
  ];

  @override
  Widget build(BuildContext context) {
    var provider = Provider.of<PuzzleProvider>(context, listen: false);

    List<String> r1 = isShift ? row1Shift[0] : row1Normal[0];
    List<String> r2 = isShift ? row2Shift[0] : row2Normal[0];
    List<String> r3 = isShift ? row3Shift[0] : row3Normal[0];

    return Container(
      color: Colors.grey.shade800,
      padding: EdgeInsets.only(top: 8.0, bottom: 8.0, left: 4.0, right: 4.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRow(r1, provider),
          SizedBox(height: 6),
          _buildRow(r2, provider),
          SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSpecialKey(
                icon: isShift ? Icons.keyboard_capslock : Icons.keyboard_arrow_up,
                color: isShift ? Colors.blue.shade200 : Colors.grey.shade700,
                onTap: () {
                  setState(() {
                    isShift = !isShift;
                  });
                },
              ),
              SizedBox(width: 6),
              ...r3.map((char) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3.0),
                child: _buildKey(char, provider),
              )).toList(),
              SizedBox(width: 6),
              _buildSpecialKey(
                icon: Icons.backspace_outlined,
                color: Colors.grey.shade700,
                onTap: () {
                  provider.deleteChar();
                },
              ),
            ],
          ),
          SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSpecialKey(
                text: "?123",
                color: Colors.grey.shade700,
                width: 60,
                onTap: () {
                  // Switch to numbers (optional functionality)
                },
              ),
              SizedBox(width: 6),
              _buildSpecialKey(
                icon: Icons.language,
                color: Colors.grey.shade700,
                width: 45,
                onTap: () {},
              ),
              SizedBox(width: 6),
              Expanded(
                child: _buildSpecialKey(
                  text: "space",
                  color: Colors.grey.shade300,
                  textColor: Colors.black87,
                  onTap: () {
                    // Space may not be needed in crossword, but for UI accuracy
                  },
                ),
              ),
              SizedBox(width: 6),
              _buildSpecialKey(
                text: ".",
                color: Colors.grey.shade700,
                width: 45,
                onTap: () {},
              ),
              SizedBox(width: 6),
              _buildSpecialKey(
                icon: Icons.keyboard_return,
                color: Colors.blue.shade600,
                width: 60,
                onTap: () {
                  // Enter/Submit
                },
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildRow(List<String> characters, PuzzleProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: characters.map((char) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3.0),
        child: _buildKey(char, provider),
      )).toList(),
    );
  }

  Widget _buildKey(String text, PuzzleProvider provider) {
    // Width logic based on screen width
    double screenWidth = MediaQuery.of(context).size.width;
    double keyWidth = (screenWidth - 8 - (10 * 6)) / 11;

    return GestureDetector(
      onTap: () {
        provider.inputChar(text);
      },
      child: Container(
        width: keyWidth,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black45,
              blurRadius: 1,
              offset: Offset(0, 1),
            )
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(fontSize: 20, color: Colors.black87, fontWeight: FontWeight.normal),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialKey({IconData? icon, String? text, required Color color, Color textColor = Colors.white, double? width, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width ?? 45,
        height: 48,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black45,
              blurRadius: 1,
              offset: Offset(0, 1),
            )
          ],
        ),
        child: Center(
          child: icon != null 
              ? Icon(icon, color: Colors.white)
              : Text(text!, style: TextStyle(color: textColor, fontSize: 16)),
        ),
      ),
    );
  }
}
