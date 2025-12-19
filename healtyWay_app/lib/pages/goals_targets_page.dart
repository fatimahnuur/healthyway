import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoalsTargetsPage extends StatefulWidget {
  const GoalsTargetsPage({super.key});

  @override
  State<GoalsTargetsPage> createState() => _GoalsTargetsPageState();
}

class _GoalsTargetsPageState extends State<GoalsTargetsPage> {

  List<String> history = [];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future loadHistory() async {
    final p = await SharedPreferences.getInstance();
    setState(() => history = p.getStringList("goals_history") ?? []);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Goals & Targets",style: TextStyle(fontSize:20,fontWeight: FontWeight.bold,color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.black87,
      ),

      body: history.isEmpty
          ? const Center(child: Text("Hali maqsad bajarilmagan 🙂"))
          : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: history.length,
          itemBuilder: (_,i){

            return Container(
              margin: const EdgeInsets.only(bottom:12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black12,blurRadius:4)]
              ),
              child: Text(history[i],style: const TextStyle(fontSize:17,fontWeight: FontWeight.w600)),
            );
          }),
    );
  }
}
