import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'goals_targets_page.dart';
import 'health_data_page.dart';
import 'app_settings_page.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final nameC = TextEditingController();
  final weightC = TextEditingController();
  final heightC = TextEditingController();

  String gender = "Ayol";
  double bmi = 0;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  /// BMI hisoblash
  void calcBMI({bool refresh = false}) {
    double w = double.tryParse(weightC.text) ?? 0;
    double h = (double.tryParse(heightC.text) ?? 0) / 100;
    if (h > 0) bmi = w / (h * h);
    if (refresh) setState(() {});
  }

  Future saveToFirestore() async {
    await FirebaseFirestore.instance.collection("users").doc(uid).set({
      "name": nameC.text.trim(),
      "weight": double.tryParse(weightC.text) ?? 0,
      "height": double.tryParse(heightC.text) ?? 0,
      "gender": gender,
      "bmi": bmi,
    }, SetOptions(merge: true));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile Updated ✓"), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection("users").doc(uid).snapshots(),
      builder: (context, snapshot) {

        if (snapshot.hasData && snapshot.data!.data() != null) {
          final d = snapshot.data!.data() as Map<String, dynamic>;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (nameC.text.isEmpty) nameC.text = d["name"] ?? "";
            if (weightC.text.isEmpty) weightC.text = d["weight"]?.toString() ?? "";
            if (heightC.text.isEmpty) heightC.text = d["height"]?.toString() ?? "";
            gender = d["gender"] ?? "Ayol";
            calcBMI();
          });
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF6F7F2),
          appBar: AppBar(
            backgroundColor: Colors.black87,
            centerTitle: true,
            title: const Text("Profile", style: TextStyle(fontSize: 22, color: Colors.white)),
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // 🔥 HEADER FIXED – NO OVERFLOW
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E3D27),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Row(
                    children: [

                      /// 🔥 Expanded qo‘yildi — overflow yo‘qoldi
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Hello, ${nameC.text.isEmpty ? "User" : nameC.text}!",
                              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Let's achieve your health goals today",
                              style: TextStyle(color: Colors.white70),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 12),

                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.person, color: Colors.white, size: 32),
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                const Text("Edit Profile", style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),

                field("Ism", nameC),
                field("Vazn (kg)", weightC, number: true),
                field("Bo‘y (cm)", heightC, number: true),

                Row(children: [
                  genderBtn("Ayol"),
                  const SizedBox(width: 10),
                  genderBtn("Erkak"),
                ]),

                const SizedBox(height: 20),
                saveButton(),
                const SizedBox(height: 30),

                const Text("Settings", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),

                item(Icons.track_changes, "Goals & Targets",
                        ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> const GoalsTargetsPage()))),
                divider(),

                item(Icons.health_and_safety, "Health Data",
                        ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> const HealthDataPage()))),
                divider(),

                item(Icons.settings, "App Settings",
                        ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> const AppSettingsPage()))),
                divider(),

                const SizedBox(height: 30),

                Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=> const LoginPage()));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14)),
                    child: const Text("Log out", style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget field(String text, TextEditingController c,{bool number=false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        keyboardType: number ? TextInputType.number : null,
        decoration: InputDecoration(labelText: text, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
        onChanged: (_)=> calcBMI(refresh:true),
      ),
    );
  }

  Widget genderBtn(String t)=> Expanded(
    child: GestureDetector(
      onTap: ()=> setState(()=> gender=t),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: gender==t?Colors.green:Colors.grey.shade300,borderRadius: BorderRadius.circular(12)),
        child: Text(t,style: TextStyle(color: gender==t?Colors.white:Colors.black,fontWeight:FontWeight.w600)),
      ),
    ),
  );

  Widget saveButton()=> ElevatedButton(
    onPressed: saveToFirestore,
    style: ElevatedButton.styleFrom(backgroundColor: Colors.green,minimumSize: const Size(double.infinity,52)),
    child: const Text("Save",style: TextStyle(fontSize:18,color:Colors.white)),
  );

  Widget item(IconData i,String t,Function onTap)=> InkWell(
    onTap: ()=>onTap(),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical:14),
      child: Row(children:[Icon(i,size:26),const SizedBox(width:16),Text(t,style: TextStyle(fontSize:17)),const Spacer(),Icon(Icons.arrow_forward_ios,size:16)]),
    ),
  );

  Widget divider()=> Container(height:1,color:Colors.black12.withOpacity(.15),margin: const EdgeInsets.symmetric(vertical:4));
}
