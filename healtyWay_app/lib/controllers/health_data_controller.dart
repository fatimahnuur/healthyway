import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HealthDataController extends ChangeNotifier {
  int water = 0;
  int steps = 0;
  int calories = 0;

  double weight = 0;
  double height = 0;
  String gender = "Ayol";

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  double get bmi {
    if (height == 0) return 0;
    return weight / ((height / 100) * (height / 100));
  }

  /// 🔥 FIRESTORE REAL-TIME LISTENER
  Future init() async {
    FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .snapshots()
        .listen((snap) {
      if (!snap.exists) return;

      water = snap["water"]?.toInt() ?? water;
      steps = snap["steps"]?.toInt() ?? steps;
      calories = snap["calories"]?.toInt() ?? calories;

      weight = (snap["weight"] ?? weight).toDouble();
      height = (snap["height"] ?? height).toDouble();
      gender = snap["gender"] ?? gender;

      notifyListeners();
    });
  }

  /// 🔥 Suv qo‘shish
  Future updateWater(int ml) async {
    water += ml;

    await FirebaseFirestore.instance.collection("users").doc(uid).set({
      "water": water,
    }, SetOptions(merge: true));

    notifyListeners();
  }

  /// 🔥 Qadam qo‘shish
  Future updateSteps(int v) async {
    steps = v;

    await FirebaseFirestore.instance.collection("users").doc(uid).set({
      "steps": steps,
    }, SetOptions(merge: true));

    notifyListeners();
  }

  /// 🔥 Kaloriya qo‘shish
  Future updateCalories(int kcal) async {
    calories = kcal;

    await FirebaseFirestore.instance.collection("users").doc(uid).set({
      "calories": calories,
    }, SetOptions(merge: true));

    notifyListeners();
  }

  /// 🔥 Profilni yangilash (weight, height, gender)
  Future updateProfile({
    double? newWeight,
    double? newHeight,
    String? newGender,
  }) async {
    if (newWeight != null) weight = newWeight;
    if (newHeight != null) height = newHeight;
    if (newGender != null) gender = newGender;

    await FirebaseFirestore.instance.collection("users").doc(uid).set({
      "weight": weight,
      "height": height,
      "gender": gender,
    }, SetOptions(merge: true));

    notifyListeners();
  }
}
