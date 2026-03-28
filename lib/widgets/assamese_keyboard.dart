import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/puzzle_provider.dart';

class AssameseKeyboard extends StatelessWidget {
  final List<String> letters = [
    'অ', 'আ', 'ই', 'ঈ', 'উ', 'ঊ', 'ঋ', 'এ', 'ঐ', 'ও', 'ঔ',
    'ক', 'খ', 'গ', 'ঘ', 'ঙ',
    'চ', 'ছ', 'জ', 'ঝ', 'ঞ',
    'ট', 'ঠ', 'ড', 'ঢ', 'ণ',
    'ত', 'থ', 'দ', 'ধ', 'ন',
    'প', 'ফ', 'ব', 'ভ', 'ম',
    'য', 'ৰ', 'ল', 'ৱ',
    'শ', 'ষ', 'স', 'হ',
    'ক্ষ', 'ড়', 'ঢ়', 'য়',
  ];

  final List<String> modifiers = [
    'া', 'ি', 'ী', 'ু', 'ূ', 'ৃ', 'ে', 'ৈ', 'ো', 'ৌ',
    'ং', 'ঃ', 'ঁ', '্'
  ];

  @override
  Widget build(BuildContext context) {
    var provider = Provider.of<PuzzleProvider>(context, listen: false);

    return Container(
      color: Colors.teal.shade50,
      height: 280, // slightly taller for better tap targets
      padding: EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.symmetric(horizontal: 4.0),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 10,
                childAspectRatio: 0.9,
                crossAxisSpacing: 3,
                mainAxisSpacing: 3,
              ),
              itemCount: letters.length,
              itemBuilder: (context, index) {
                return KeyboardKey(
                  text: letters[index],
                  onTap: () {
                    if (provider.activeCell != null) {
                       provider.inputChar(provider.activeCell!.currentValue + letters[index]);
                    }
                  },
                );
              },
            ),
          ),
          Divider(height: 1, color: Colors.teal.shade200),
          Container(
            height: 60, // >= 44dp height for accessibility
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: modifiers.length + 1, // +1 for delete
              itemBuilder: (context, index) {
                if (index == modifiers.length) {
                  return Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: IconButton(
                      iconSize: 32,
                      icon: Icon(Icons.backspace, color: Colors.teal.shade800),
                      tooltip: "মচি পেলাওক (Delete)",
                      onPressed: () {
                        provider.deleteChar();
                      },
                    ),
                  );
                }
                return InkWell(
                  onTap: () {
                    provider.appendModifier(modifiers[index]);
                  },
                  child: Semantics(
                    label: "আ-কাৰ (Vowel/Modifier ${modifiers[index]})",
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      margin: EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.teal.shade200),
                        boxShadow: [
                           BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1))
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'ক' + modifiers[index], // Display with mock char
                        style: TextStyle(fontSize: 22, color: Colors.teal.shade900),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class KeyboardKey extends StatelessWidget {
  final String text;
  final String? displayOverride;
  final VoidCallback onTap;

  KeyboardKey({required this.text, this.displayOverride, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Semantics(
        label: "আখৰ $text", // Assamese label for Talkback
        child: Container(
          margin: EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.teal.shade100, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 1,
                offset: Offset(0, 1),
              )
            ],
          ),
          child: Center(
            child: Text(
              displayOverride ?? text,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal.shade900),
            ),
          ),
        ),
      ),
    );
  }
}
