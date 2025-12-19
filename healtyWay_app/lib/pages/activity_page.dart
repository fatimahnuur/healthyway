import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'workout_list_page.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {

  // ================= DATA ================= //
  List<int> weekSteps = [6000, 8500, 9200, 4000, 12000, 7000, 3000];
  double height = 165;
  double weight = 55;
  String gender = "Female";
  String activity = "Medium";

  int todaySteps = 0;
  late StreamSubscription<StepCount> stepSub;

  String get uid => FirebaseAuth.instance.currentUser!.uid;
  double get bmi => weight / ((height/100)*(height/100));
  double get act => activity=="Passive"?1.2:activity=="Medium"?1.45:1.7;

  int get dailyCalories {
    double b = gender=="Male"
        ?10*weight+6.25*height-5*22+5
        :10*weight+6.25*height-5*22-161;
    return (b*act).round();
  }

  // ================= INIT ================= //
  @override
  void initState() {
    super.initState();
    requestPermission();
    initStepTracker();
  }

  Future requestPermission() async {
    await Permission.activityRecognition.request();
  }

  void initStepTracker() {
    stepSub = Pedometer.stepCountStream.listen((StepCount e) {
      setState(() {
        todaySteps = e.steps;
        weekSteps[3] = todaySteps;
      });
      updateDB();
    });
  }

  Future updateDB() async {
    await FirebaseFirestore.instance.collection("users").doc(uid).set({
      "height": height,
      "weight": weight,
      "gender": gender,
      "activity": activity,
      "steps": todaySteps,
      "bmi": bmi,
      "calories": dailyCalories,
    }, SetOptions(merge: true));
  }

  @override
  void dispose() {
    stepSub.cancel();
    super.dispose();
  }

  // ================= UI ================= //
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection("users").doc(uid).snapshots(),
      builder: (context, snap) {

        if (snap.hasData && snap.data!.data()!=null) {
          var d = snap.data!.data()!;
          height = d["height"]?.toDouble() ?? height;
          weight = d["weight"]?.toDouble() ?? weight;
          gender = d["gender"] ?? gender;
          activity = d["activity"] ?? activity;
          todaySteps = d["steps"] ?? 0;
          weekSteps[3] = todaySteps;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF4F4EE),
          appBar: AppBar(
            backgroundColor: Colors.black87,
            centerTitle:true,
            title:const Text("Activity Overview",style:TextStyle(color:Colors.white,fontSize:22)),
          ),

          body: SingleChildScrollView(
            padding:const EdgeInsets.all(22),
            child:Column(children:[

              // ========== STEPS ========== //
              stepsBox(),
              const SizedBox(height:26),

              // ========== BMI ========== //
              bmiBox(),
              const SizedBox(height:26),

              // ========== CALORIES ========== //
              caloriesBox(),
              const SizedBox(height:26),

              // ========== MACROS ========== //
              macrosTodayBox(),
              const SizedBox(height:26),

              // ========== WORKOUT CATEGORY ========== //
              workoutCategoriesBox(),
              const SizedBox(height:26),

              // ========== RECOMMENDED TRAINING ========== //
              recommendedWorkoutsBox(),
            ]),
          ),
        );
      },
    );
  }

  // ───────────── STEP WIDGET ───────────── //
  Widget stepsBox()=>Container(
    padding:const EdgeInsets.all(22),
    decoration:box(),
    child:Column(
      crossAxisAlignment:CrossAxisAlignment.start,
      children:[
        const Text("Live Steps 👣",style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
        Text("$todaySteps",style:const TextStyle(fontSize:40,fontWeight:FontWeight.bold)),
        const SizedBox(height:18),

        SizedBox(
          height:220,
          child:BarChart(BarChartData(
            borderData:FlBorderData(show:false),
            barGroups:List.generate(7,(i)=>BarChartGroupData(
              x:i,
              barRods:[BarChartRodData(
                toY:weekSteps[i].toDouble(),
                width:25,
                gradient:const LinearGradient(colors:[Color(0xFF3A8DFF),Color(0xFF0059FF)]),
                borderRadius:BorderRadius.circular(12),
              )],
            )),
          )),
        )
      ],
    ),
  );

  // ───────────── BMI ───────────── //
  Widget bmiBox()=>Container(
    padding:const EdgeInsets.all(22),
    decoration:box(),
    child:Column(children:[
      Text("BMI: ${bmi.toStringAsFixed(1)}",style:const TextStyle(fontSize:28,fontWeight:FontWeight.bold,color:Colors.blue)),
      Text(bmi<18.5?"Underweight":bmi<25?"Normal":bmi<30?"Overweight":"Obese"),

      slider("Height",height,120,200,(v){setState(()=>height=v);updateDB();}),
      slider("Weight",weight,35,120,(v){setState(()=>weight=v);updateDB();}),
    ]),
  );

  // ───────────── CALORIES ───────────── //
  Widget caloriesBox()=>Container(
    padding:const EdgeInsets.all(22),
    decoration:box(),
    child:Column(children:[
      const Text("Daily Calories",style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
      Text("$dailyCalories kcal",
          style:const TextStyle(fontSize:32,fontWeight:FontWeight.bold,color:Colors.green)),

      const SizedBox(height:12),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          activityBtn("Passive"),
          activityBtn("Medium"),
          activityBtn("Active"),
        ],
      ),
    ]),
  );

  Widget activityBtn(String t)=>InkWell(
    onTap:(){
      setState(()=>activity=t);
      updateDB();        // 🔥 Calories realtime o‘zgaradi
    },
    child:Container(
      padding:const EdgeInsets.symmetric(horizontal:18,vertical:8),
      decoration:BoxDecoration(
          borderRadius:BorderRadius.circular(40),
          color:activity==t?Colors.orange.withOpacity(.35):Colors.grey.shade200),
      child:Text(t,style:TextStyle(
          fontWeight:FontWeight.bold,
          color:activity==t?Colors.black:Colors.black54)),
    ),
  );


  Widget macrosTodayBox()=>Container(
    padding:const EdgeInsets.all(22),
    decoration:box(),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text("Macros Today",style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
      const SizedBox(height:16),
      macro("Protein", 65,120,Colors.brown),
      const SizedBox(height:14),
      macro("Carbs",180,250,Colors.orange),
      const SizedBox(height:14),
      macro("Fat",45,70,Colors.teal),
    ]),
  );

  Widget macro(String t,int c,int total,Color col)=>Column(
    children:[
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
        Text(t),Text("$c/$total")
      ]),
      const SizedBox(height:4),
      ClipRRect(
        borderRadius:BorderRadius.circular(20),
        child:LinearProgressIndicator(minHeight:10,value:c/total,color:col),
      )
    ],
  );

  // ───────────── WORKOUT LIST (QAYTDI) ───────────── //
  Widget workoutCategoriesBox()=>Container(
    padding:const EdgeInsets.all(22),
    decoration:box(),
    child:Column(
      crossAxisAlignment:CrossAxisAlignment.start,
      children:[
        const Text("Workout Categories",style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
        const SizedBox(height:18),
        Row(children:[
          chip("Cardio",Icons.run_circle,Colors.blue),
          const SizedBox(width:10),
          chip("Strength",Icons.fitness_center,Colors.red),
          const SizedBox(width:10),
          chip("Yoga",Icons.self_improvement,Colors.green),
        ])
      ],
    ),
  );

  Widget chip(String t, IconData i, Color c) => Expanded(
    child: InkWell(
      onTap: () {   // ❗ shu joy xato edi — to‘g‘riladim
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WorkoutListPage(category: t, icon: i, color: c),
          ),
        );
      },
      child: Container(
        height: 80,
        padding: const EdgeInsets.all(12),
        decoration: box(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(i, color: c, size: 26),
            Text(t)
          ],
        ),
      ),
    ),
  );


  // ───────────── Recommended ───────────── //
  Widget recommendedWorkoutsBox()=>Container(
    padding:const EdgeInsets.all(22),
    decoration:box(),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text("Recommended Workouts",style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
      const SizedBox(height:18),
      recommended("Morning Run","30 min","250 cal",Icons.directions_run),
      const SizedBox(height:14),
      recommended("Full Body Workout","45 min","320 cal",Icons.fitness_center),
      const SizedBox(height:14),
      recommended("Yoga Flow","20 min","100 cal",Icons.self_improvement),
    ]),
  );

  Widget recommended(String t,String ti,String cal,IconData i)=>Container(
    padding:const EdgeInsets.all(18),
    decoration:box(),
    child:Row(children:[
      CircleAvatar(radius:26,backgroundColor:Colors.grey.shade200,child:Icon(i,color:Colors.black)),
      const SizedBox(width:14),
      Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(t,style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
        Text("$ti • $cal")
      ])
    ]),
  );

  // GLOBAL UI
  Widget slider(String t,double v,double min,double max,Function(double)onC)=>
      Column(crossAxisAlignment:CrossAxisAlignment.start,children:
      [Text("$t: ${v.toStringAsFixed(0)}"),Slider(value:v,min:min,max:max,onChanged:onC)]);

  BoxDecoration box()=>BoxDecoration(
      color:Colors.white,borderRadius:BorderRadius.circular(22),
      boxShadow:[BoxShadow(color:Colors.black12.withOpacity(.07),blurRadius:8)]
  );
}
