// Login Screen
import 'package:doc_appointment/cuscolors.dart';
import 'package:doc_appointment/dashboard_doctor.dart';
import 'package:doc_appointment/patientdashboard.dart';
import 'package:doc_appointment/sessionmanger.dart';
import 'package:doc_appointment/signupscreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginScreen extends StatelessWidget {
  final String role;
  LoginScreen({required this.role});

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> loginUser(BuildContext context) async {
    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );
      String userId = userCredential.user!.uid;

      // Save the session
      await SessionManager.saveUserSession(userId);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Login Successful")));
      if (role == "doctor") {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (c) => DoctorDashboard()));
      } else if (role == "patient") {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (c) => PatientDashboard()));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          "$role Login",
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
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email",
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
                  loginUser(context);
                },
                child: Text(
                  "Login",
                  style: TextStyle(color: cuscolors.cwhite),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => SignUpScreen(role: role)),
                  );
                },
                child: Text("Don't have an account? Sign up here."),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
