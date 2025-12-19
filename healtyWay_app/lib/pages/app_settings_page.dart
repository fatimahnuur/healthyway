import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart'; // <<< MUHIM! HealthyWayApp.of() ishlashi uchun

class AppSettingsPage extends StatefulWidget {
  const AppSettingsPage({super.key});

  @override
  State<AppSettingsPage> createState() => _AppSettingsPageState();
}

class _AppSettingsPageState extends State<AppSettingsPage> {
  bool notifications = true;
  bool isDark = false;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDark = prefs.getBool("dark_mode") ?? false;
      notifications = prefs.getBool("notify") ?? true;
    });
  }

  Future saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("notify", notifications);
    prefs.setBool("dark_mode", isDark);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Settings Saved ✓")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("App Settings", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black87,
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ================= DARK MODE =================
            SwitchListTile(
              title: const Text("Dark Mode", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              value: isDark,
              onChanged: (v) {
                setState(()=> isDark = v);
                HealthyWayApp.of(context)?.toggleTheme();   // <<< REAL DARK/LIGHT SWITCH
              },
              secondary: const Icon(Icons.dark_mode_rounded),
            ),

            // ================= NOTIFY =================
            SwitchListTile(
              title: const Text("Notifications", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              value: notifications,
              onChanged: (v) => setState(()=> notifications = v),
              secondary: const Icon(Icons.notifications_active),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: saveSettings,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("SAVE", style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
