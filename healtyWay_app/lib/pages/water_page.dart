import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WaterPage extends StatefulWidget {
  const WaterPage({super.key});

  @override
  State<WaterPage> createState() => _WaterPageState();
}

class _WaterPageState extends State<WaterPage> {

  int cups = 0;                     // 🔥 0–8 cups
  int dailyGoal = 8;                // 🔥 8 stakan = default
  List<Map<String, dynamic>> todayRecord = [];

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  /// 🔹 FIRESTORE + Shared backup
  Future<void> loadData() async {
    final doc = await FirebaseFirestore.instance.collection("users").doc(uid).get();

    if(doc.exists) {
      cups = doc["waterCount"] ?? 0;
      dailyGoal = doc["dailyGoal"] ?? 8;
    }
    setState(() {});
  }

  /// 🔥 SAVE to Firestore
  Future<void> saveData() async {
    await FirebaseFirestore.instance.collection("users").doc(uid).set({
      "waterCount": cups,
      "dailyGoal": dailyGoal,
    }, SetOptions(merge: true));
  }

  /// ➕ CUP ADD
  void addCup() {
    if(cups < dailyGoal) {
      setState(() => cups++);
      saveData();
    }
  }

  /// 🧽 CLEAR RESET
  void clearRecord() {
    setState(() => cups = 0);
    saveData();
  }

  @override
  Widget build(BuildContext context) {

    double percent = cups / dailyGoal;

    return Scaffold(
      backgroundColor: const Color(0xFFEFFDFF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: ()=> Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.blue, size:28),
            onPressed: clearRecord,
          )
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            const SizedBox(height:10),

            /// HEADER — 🔥 endi L emas CUP
            Column(
              children: [
                const Text("Daily Water Intake",
                    style: TextStyle(fontSize:22,fontWeight:FontWeight.w700)),
                const SizedBox(height:4),

                Text("$cups / $dailyGoal cups",
                    style: const TextStyle(
                        fontSize:45,fontWeight:FontWeight.bold,color: Colors.blue)),

                Text("Remaining ${dailyGoal - cups} cups",
                    style: const TextStyle(fontSize:16,color:Colors.black54)),
              ],
            ),

            //=========== ADD BUTTON ===========
            SizedBox(
              height: 280,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [

                  Positioned.fill(
                    child: Lottie.asset("assets/lottie/water.json", fit: BoxFit.cover),
                  ),

                  InkWell(
                    onTap: addCup,
                    child: Container(
                      height:80,width:80,
                      decoration: _btn(Colors.blue),
                      child: const Icon(Icons.add, size:42, color:Colors.white),
                    ),
                  ),

                  const Positioned(bottom:25,
                    child: Text("+1 cup",
                        style: TextStyle(color: Colors.white,fontSize:15,fontWeight:FontWeight.w600)),
                  )
                ],
              ),
            ),

            const SizedBox(height:25),

            /// PROGRESS BAR 🔥 CUP SYSTEM
            Container(
              padding: const EdgeInsets.all(22),
              margin: const EdgeInsets.symmetric(horizontal:24),
              decoration: _box(),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: percent,
                    minHeight: 12,
                    color: Colors.blue,
                    backgroundColor: Colors.blue.withOpacity(.3),
                  ),
                  const SizedBox(height:8),
                  Text("${(percent*100).toStringAsFixed(0)}% Complete", style: const TextStyle(fontSize:16)),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  /// UI Styles ---
  BoxDecoration _box()=>BoxDecoration(
      color: Colors.white,borderRadius: BorderRadius.circular(22),
      boxShadow:[BoxShadow(color:Colors.black12.withOpacity(.07),blurRadius:10)]);

  BoxDecoration _btn(Color c)=>BoxDecoration(
      color:c,shape:BoxShape.circle,
      boxShadow:[BoxShadow(color:c.withOpacity(.4),blurRadius:12)]);
}
