import 'package:doc_appointment/cuscolors.dart';
import 'package:doc_appointment/loginscreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Sign-Up Screen
class SignUpScreen extends StatelessWidget {
  final String role;
  SignUpScreen({required this.role});

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> signUpUser(BuildContext context) async {
    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );

      await FirebaseFirestore.instance
          .collection(role.toLowerCase() + "s")
          .doc(userCredential.user!.uid)
          .set({
        "name": nameController.text,
        "email": emailController.text,
        "phone": phoneController.text,
        "role": role,
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Sign-Up Successful")));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => LoginScreen(role: role)),
              );
            },
            icon: Icon(
              Icons.arrow_back,
              color: cuscolors.cwhite,
            )),
        title: Text(
          "$role Sign-Up",
          style: TextStyle(color: cuscolors.cwhite),
        ),
        backgroundColor: cuscolors.darkblue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'lib/assets/vector-doc.jpg',
                width: 250,
                height: 250,
              ),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: "Phone",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cuscolors.darkblue,
                ),
                onPressed: () {
                  signUpUser(context);
                },
                child: Text(
                  "Sign Up",
                  style: TextStyle(color: cuscolors.cwhite),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
