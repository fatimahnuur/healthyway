import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../main.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final confirmC = TextEditingController();
  final nameC = TextEditingController();

  bool loading = false;

  Future signUp() async {
    if (passC.text != confirmC.text) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Passwords do not match!")));
      return;
    }

    try {
      setState(() => loading = true);

      // CREATE USER
      UserCredential userCred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
          email: emailC.text.trim(), password: passC.text.trim());

      // SAVE FIRESTORE
      await FirebaseFirestore.instance
          .collection("users")
          .doc(userCred.user!.uid)
          .set({
        "name": nameC.text.trim(),
        "email": emailC.text.trim(),
        "created_at": DateTime.now(),
        "weight": 0,
        "height": 0,
        "gender": "unknown",
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigation()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffeef1ff),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 50),

            // BACK BUTTON
            Row(
              children: [
                GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios)),
              ],
            ),

            const SizedBox(height: 10),



            const SizedBox(height: 10),

            const Text("Create your Account",
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),

            const SizedBox(height: 20),

            _inputField("Full Name", nameC),
            const SizedBox(height: 16),

            _inputField("Email", emailC),
            const SizedBox(height: 16),

            _inputField("Password", passC, password: true),
            const SizedBox(height: 16),

            _inputField("Confirm Password", confirmC, password: true),
            const SizedBox(height: 25),

            loading
                ? const CircularProgressIndicator()
                : _blueButton("Sign up", signUp),

            const SizedBox(height: 25),

            const Text("- Or sign up with -",
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 15),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,

            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(String title, TextEditingController c,
      {bool password = false}) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: c,
        obscureText: password,
        decoration: InputDecoration(
          labelText: title,
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _blueButton(String text, Function onTap) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
            color: const Color(0xff1c3faa),
            borderRadius: BorderRadius.circular(12)),
        alignment: Alignment.center,
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
      ),
    );
  }

  Widget _socialIcon(String path) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12)),
      child: Image.asset(path, height: 25),
    );
  }
}
