import 'package:doc_appointment/cuscolors.dart';
import 'package:doc_appointment/homescreen.dart';
import 'package:doc_appointment/patient_history.dart';
import 'package:doc_appointment/sessionmanger.dart';
import 'package:doc_appointment/update_patientpro.dart';
import 'package:flutter/material.dart';
import './view_listdoctor.dart';

class PatientDashboard extends StatefulWidget {
  //final String doctorId;

//  DoctorDashboard({required this.doctorId});

  @override
  _PatientDashboard createState() => _PatientDashboard();
}

class _PatientDashboard extends State<PatientDashboard> {
  int totalAppointments = 0;
  bool isLoading = true;
  String? userID;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadPaitent();
  }

  void _logout(BuildContext context) async {
    // Logic to handle logout (e.g., clearing session)
    await SessionManager.clearUserSession();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (c) => HomeScreen()));
  }

  void loadPaitent() async {
    setState(() async {
      userID = await SessionManager.getUserSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          "Patient Dashboard",
          style: TextStyle(color: cuscolors.cwhite),
        ),
        backgroundColor: cuscolors.darkblue,
        actions: [
          IconButton(
            icon: Icon(
              Icons.logout,
              color: cuscolors.cwhite,
            ),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Update Profile Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cuscolors.cgreen,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (c) =>
                              UpdateProfileScreenPatient(patientId: userID!)));
                },
                child: Text(
                  "Update Profile",
                  style: TextStyle(color: cuscolors.cwhite, fontSize: 16),
                ),
              ),
            ),
            SizedBox(height: 16),

            // View List of Doctors Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cuscolors.darkblue,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (c) => DoctorsListScreen(
                                patientId: userID!,
                                //    patientId: userID!,
                              )));
                },
                child: Text(
                  "View List of Doctors",
                  style: TextStyle(color: cuscolors.cwhite, fontSize: 16),
                ),
              ),
            ),
            SizedBox(height: 16),

            // View Appointments Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cuscolors.corange,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (c) => PatientHistoryScreen(
                                patientId: userID!,
                              )));
                },
                child: Text(
                  "View Appointments",
                  style: TextStyle(color: cuscolors.cwhite, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
