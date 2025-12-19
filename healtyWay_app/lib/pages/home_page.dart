import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme.dart';
import 'activity_page.dart';
import 'profile_page.dart';
import 'water_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String username = "User";
  int waterCount = 0;
  int steps = 0;
  int calories = 0;
  double sleep = 0;

  List<bool> goals = [false, false, false, false];
  String get uid => FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    loadAllData();
    FirebaseFirestore.instance.collection("users").doc(uid).snapshots().listen((_) => loadAllData());
  }

  void reloadAfterPop(Future nav) => nav.then((_) => loadAllData());

  Future loadAllData() async {
    final p = await SharedPreferences.getInstance();
    final doc = await FirebaseFirestore.instance.collection("users").doc(uid).get();

    if (doc.exists) {
      final d = doc.data()!;
      username = d["name"] ?? "User";
      waterCount = d["waterCount"] ?? 0;
      steps = d["steps"]?.toInt() ?? 0;
      calories = d["calories"]?.toInt() ?? 0;
      sleep = (d["sleep"] ?? 0).toDouble();
    }

    List<String>? saved = p.getStringList("goals_state");
    if (saved != null) goals = saved.map((e) => e == "1").toList();
    setState(() {});
  }

  Future saveGoals() async =>
      (await SharedPreferences.getInstance()).setStringList("goals_state", goals.map((e) => e ? "1" : "0").toList());

  Future saveWater() async {
    (await SharedPreferences.getInstance()).setInt("waterCount", waterCount);
    FirebaseFirestore.instance.collection("users").doc(uid).set({"waterCount": waterCount}, SetOptions(merge: true));
  }

  Future saveSteps() async {
    (await SharedPreferences.getInstance()).setInt("steps", steps);
    FirebaseFirestore.instance.collection("users").doc(uid).set({"steps": steps}, SetOptions(merge: true));
  }

  Future saveCalories() async {
    (await SharedPreferences.getInstance()).setInt("calories", calories);
    FirebaseFirestore.instance.collection("users").doc(uid).set({"calories": calories}, SetOptions(merge: true));
  }

  Future saveSleep() async {
    (await SharedPreferences.getInstance()).setDouble("sleep", sleep);
    FirebaseFirestore.instance.collection("users").doc(uid).set({"sleep": sleep}, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 50),
        child: Column(children: [

          // HEADER
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.dark,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(42)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text("Hello, $username!",
                        style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    const Text("Let's achieve your goals today",
                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                  ]),
                ),
                const CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, color: Colors.white, size: 26),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          _progressSection(),
          const SizedBox(height: 25),
          _goalsSection(),
          const SizedBox(height: 25),
          _quoteSection(),
          const SizedBox(height: 25),
          _waterCard(),
        ]),
      ),
    );
  }

  //====================== PROGRESS BLOCK ======================
  Widget _progressSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("Today's Progress",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 18),

        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _progressCard("Water", Icons.water_drop, waterCount, 8,
              bg: const Color(0xFFCBEAD8), bar: const Color(0xFF6AB497),
              onTap: ()=> reloadAfterPop(Navigator.push(context, MaterialPageRoute(builder: (_)=>const WaterPage()))),
              onAdd: (){ if(waterCount<8){ waterCount++; saveWater(); setState((){});} }),

          _progressCard("Steps", Icons.directions_walk, steps, 10000,
              bg: const Color(0xFFEDE6C3), bar: const Color(0xFF867D36),
              onTap: ()=> reloadAfterPop(Navigator.push(context, MaterialPageRoute(builder: (_)=>const ActivityPage()))),
              onAdd: (){ steps+=300; saveSteps(); setState((){}); }),
        ]),
        const SizedBox(height: 18),

        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _progressCard("Calories", Icons.local_fire_department, calories, 2000,
              bg: const Color(0xFFF4DAC0), bar: const Color(0xFFD38B43),
              onTap: ()=> reloadAfterPop(Navigator.push(context, MaterialPageRoute(builder: (_)=>const ActivityPage()))),
              onAdd: (){ calories+=50; saveCalories(); setState((){}); }),

          _progressCard("Sleep", Icons.nightlight_round, sleep, 8,
              bg: const Color(0xFFECE5BE), bar: const Color(0xFF6E6530),
              onTap: ()=> reloadAfterPop(Navigator.push(context, MaterialPageRoute(builder: (_)=>const ProfilePage()))),
              onAdd: (){ if(sleep<8){ sleep+=0.5; saveSleep(); setState((){});} }),
        ]),
      ]),
    );
  }

  // ⬇️ HERE IS WHERE I UPGRADED THE PROGRESS BAR!
  Widget _progressCard(String title, IconData icon,num value,num max,
      {required Color bg, required Color bar, required Function onTap, required Function onAdd}) {
    return GestureDetector(
      onTap: ()=> onTap(),
      onLongPress: ()=> onAdd(),
      child: SizedBox(
        width: 145,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[
            Container(padding:const EdgeInsets.all(10),
                decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(14)),
                child:Icon(icon,color:bar,size:22)),
            const SizedBox(width:10),
            Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w600))
          ]),
          const SizedBox(height:6),
          Text("$value / $max",style:const TextStyle(fontSize:14,fontWeight:FontWeight.bold)),
          const SizedBox(height:6),

          // ★ NEW — THICKER + SHORTER PROGRESS BAR!
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 8, // thicker 🔥
              width: 120, // shorter 🔥
              child: LinearProgressIndicator(
                value: value / max,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation(bar),
              ),
            ),
          )
        ]),
      ),
    );
  }

  //============== GOALS ==================
  Widget _goalsSection(){
    return Container(
      margin: const EdgeInsets.symmetric(horizontal:18),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(22)),
      child: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text("Today's Goals",style:TextStyle(fontSize:18,fontWeight:FontWeight.w700)),
        const SizedBox(height:16),
        _goalTile("Morning yoga",0), _goalTile("Drink 8 glasses of water",1),
        _goalTile("Walk 10,000 steps",2), _goalTile("Eat healthy lunch",3),
      ]),
    );
  }

  Widget _goalTile(String text,int i){
    return GestureDetector(
      onTap:(){ goals[i]=!goals[i]; saveGoals(); setState((){}); },
      child:Container(
        margin:const EdgeInsets.only(bottom:12),
        padding:const EdgeInsets.symmetric(horizontal:16,vertical:14),
        decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16),
            boxShadow:[const BoxShadow(color:Colors.black12,blurRadius:4,offset:Offset(0,2))]),
        child:Row(children:[
          Icon(goals[i]?Icons.check_circle:Icons.circle,size:22),
          const SizedBox(width:10),
          Text(text,style:TextStyle(fontSize:15,
              decoration:goals[i]?TextDecoration.lineThrough:null,
              color:goals[i]?Colors.black45:Colors.black))
        ]),
      ),
    );
  }

  Widget _quoteSection()=>Container(
    margin:const EdgeInsets.symmetric(horizontal:18),
    padding:const EdgeInsets.all(22),
    decoration:BoxDecoration(color:Colors.green[100],borderRadius:BorderRadius.circular(22)),
    child:Row(children:[
      const Icon(Icons.format_quote,size:32,color:Colors.grey),
      const SizedBox(width:12),
      const Expanded(child:Text("Health is the real wealth — take care of your body.",
          style:TextStyle(fontSize:16,fontWeight:FontWeight.w600)))
    ]),
  );

  //================ WATER CARD ===================
  Widget _waterCard(){
    return InkWell(
      onTap:(){ if(waterCount<8){ waterCount++; saveWater(); setState((){});} },
      child:Container(
        width:double.infinity,
        margin:const EdgeInsets.symmetric(horizontal:18),
        padding:const EdgeInsets.symmetric(vertical:36,horizontal:20),
        decoration:BoxDecoration(
            gradient:const LinearGradient(colors:[Color(0xFF6FC8FF),Color(0xFF4186FF)]),
            borderRadius:BorderRadius.circular(22),
            boxShadow:[const BoxShadow(color:Colors.black26,blurRadius:8,offset:Offset(0,4))]
        ),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text("Water Intake",style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold)),
          const SizedBox(height:6),
          Text("$waterCount / 8 Cups",style:const TextStyle(color:Colors.white,fontSize:32,fontWeight:FontWeight.w900)),
          const SizedBox(height:12),

          LinearProgressIndicator(
            value: waterCount/8,
            minHeight: 10,
            backgroundColor: Colors.white54,
            valueColor: const AlwaysStoppedAnimation(Colors.white),
          )
        ]),
      ),
    );
  }
}
