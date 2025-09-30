import 'package:doc_appointment/cuscolors.dart';
import 'package:doc_appointment/loginscreen.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cuscolors.bgrey, // Light background color
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Welcome!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: cuscolors.cgrey,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Please select your role:',
              style: TextStyle(fontSize: 18, color: cuscolors.cblack),
            ),
            SizedBox(height: 40),
            // Doctor Button
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (_) => LoginScreen(role: "doctor")));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: cuscolors.darkblue,
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: Icon(
                Icons.local_hospital,
                color: cuscolors.cwhite,
              ),
              label: Text(
                'I am a Doctor',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: cuscolors.cwhite),
              ),
            ),
            SizedBox(height: 20),
            // Patient Button
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (_) => LoginScreen(role: "patient")));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: cuscolors.cgreen,
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: Icon(
                Icons.person,
                color: cuscolors.cblack,
              ),
              label: Text(
                'I am a Patient',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: cuscolors.cblack),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
