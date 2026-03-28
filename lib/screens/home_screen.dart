import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import 'puzzle_list_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> categories = [
    {"name": "সহজ", "color": Colors.green.shade400},
    {"name": "সাধাৰণ", "color": Colors.blue.shade400},
    {"name": "কঠিন", "color": Colors.indigo.shade400},
    {"name": "অলপ কঠিন", "color": Colors.orange.shade400},
    {"name": "অতি কঠিন", "color": Colors.purple.shade400},
    {"name": "বিষয়ভিত্তিক", "color": Colors.green.shade600},
  ];

  @override
  void initState() {
    super.initState();
    _syncWithCloud();
  }

  Future<void> _syncWithCloud() async {
    // Silently sync from cloud using DatabaseHelper
    await DatabaseHelper.instance.syncPuzzlesFromCloud();
  }

  void _openCategory(String categoryName) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PuzzleListScreen(category: categoryName)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Crosswords", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo.shade600,
        foregroundColor: Colors.white,
        leading: Icon(Icons.menu),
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
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, 
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.9,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            return GestureDetector(
              onTap: () => _openCategory(cat['name']),
              child: Container(
                decoration: BoxDecoration(
                  color: cat['color'],
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
                  ],
                ),
                child: Center(
                  child: Text(
                    cat['name'],
                    style: TextStyle(
                      fontSize: 24, 
                      fontWeight: FontWeight.bold, 
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
