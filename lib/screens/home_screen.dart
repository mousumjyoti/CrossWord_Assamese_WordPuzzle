import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import 'puzzle_list_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> categories = [
    {"name": "সহজ", "color": Colors.teal.shade400, "icon": Icons.sentiment_satisfied_alt},
    {"name": "সাধাৰণ", "color": Colors.blue.shade400, "icon": Icons.sentiment_neutral},
    {"name": "কঠিন", "color": Colors.deepPurple.shade400, "icon": Icons.sentiment_dissatisfied},
    {"name": "অলপ কঠিন", "color": Colors.orange.shade500, "icon": Icons.warning_amber_rounded},
    {"name": "অতি কঠিন", "color": Colors.red.shade400, "icon": Icons.whatshot},
    {"name": "বিষয়ভিত্তিক", "color": Colors.indigo.shade400, "icon": Icons.category},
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
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text("Crosswords", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                Icon(Icons.star, color: Colors.amberAccent),
                SizedBox(width: 4),
                Text("7", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.teal.shade700,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.grid_on, color: Colors.white, size: 48),
                  SizedBox(height: 12),
                  Text(
                    'Assamese Crossword',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.bar_chart, color: Colors.teal.shade700),
              title: Text('Stats', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => StatsScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.settings, color: Colors.teal.shade700),
              title: Text('Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.store, color: Colors.teal.shade700),
              title: Text('Store', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Store coming soon!")));
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.share, color: Colors.teal.shade700),
              title: Text('Share App', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Share functionality coming soon!")));
              },
            ),
            ListTile(
              leading: Icon(Icons.star_rate, color: Colors.amber.shade700),
              title: Text('Rate App', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Rate App functionality coming soon!")));
              },
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0, left: 4.0),
                child: Text(
                  "Choose Difficulty",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.teal.shade900,
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, 
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return GestureDetector(
                      onTap: () => _openCategory(cat['name']),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              (cat['color'] as Color).withOpacity(0.8),
                              cat['color'] as Color,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: (cat['color'] as Color).withOpacity(0.4),
                              blurRadius: 8,
                              offset: Offset(2, 4),
                            )
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              cat['icon'],
                              size: 40,
                              color: Colors.white.withOpacity(0.9),
                            ),
                            SizedBox(height: 12),
                            Text(
                              cat['name'],
                              style: TextStyle(
                                fontSize: 20, 
                                fontWeight: FontWeight.bold, 
                                color: Colors.white,
                                letterSpacing: 1.1,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
