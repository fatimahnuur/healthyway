import 'package:flutter/material.dart';

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final goals = [
      "Morning yoga",
      "Drink 8 glasses of water",
      "Walk 10,000 steps",
      "Eat healthy lunch",
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Today's Goals")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: goals.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text(goals[index]),
            ),
          );
        },
      ),
    );
  }
}
