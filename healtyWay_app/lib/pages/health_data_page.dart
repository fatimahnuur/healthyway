import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HealthDataPage extends StatefulWidget {
  const HealthDataPage({super.key});

  @override
  State<HealthDataPage> createState() => _HealthDataPageState();
}

class _HealthDataPageState extends State<HealthDataPage> {

  int steps = 0;
  double water = 0;

  @override
  void initState(){
    super.initState();
    load();
  }

  Future load() async{
    final p = await SharedPreferences.getInstance();
    water = (p.getInt("waterCount") ?? 0).toDouble();
    steps = 6842;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text("Health Data",style: TextStyle(color: Colors.white),),
        centerTitle: true,
        backgroundColor: Colors.black87,
      ),

      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment:CrossAxisAlignment.start,children: [

          const Text("Daily Summary",
              style: TextStyle(fontSize:20,fontWeight:FontWeight.w700)),
          const SizedBox(height:18),

          _tile("Steps Today", "$steps / 10000"),
          _tile("Water Intake", "${water.toInt()} / 8 glasses"),
          _tile("Calories Burned", "1450 kcal"),
          _tile("Sleep Hours", "7.5 / 8"),

          const SizedBox(height:25),

          const Text("Recommendation",style: TextStyle(fontSize:18,fontWeight: FontWeight.w700)),
          const SizedBox(height:10),

          const Text(
            "Health status is stable. Continue staying active, "
                "drink enough water, maintain balanced food and "
                "Get 7-8 hours of quality sleep daily.",
            style: TextStyle(fontSize:16,height:1.4),
          )
        ]),
      ),
    );
  }

  Widget _tile(String t,String v)=>Container(
    padding: const EdgeInsets.all(16),
    margin: const EdgeInsets.only(bottom:12),
    decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow:[BoxShadow(color: Colors.black12,blurRadius:5)]
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(t,style: const TextStyle(fontSize:16,fontWeight:FontWeight.w600)),
        Text(v,style: const TextStyle(fontSize:16,color:Colors.green,fontWeight:FontWeight.bold)),
      ],
    ),
  );
}
