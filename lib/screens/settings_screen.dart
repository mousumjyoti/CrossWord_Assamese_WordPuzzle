import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: Text('Sound Effects', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            value: true,
            onChanged: (val) {},
            activeColor: Colors.teal.shade700,
          ),
          SwitchListTile(
            title: Text('Dark Mode', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            value: false,
            onChanged: (val) {},
            activeColor: Colors.teal.shade700,
          ),
          ListTile(
            leading: Icon(Icons.language),
            title: Text('Language', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            subtitle: Text('Assamese'),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('About', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
