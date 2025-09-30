import 'package:doc_appointment/cuscolors.dart';
import 'package:doc_appointment/homescreen.dart';
import 'package:doc_appointment/loginscreen.dart';
import 'package:doc_appointment/sessionmanger.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:doc_appointment/updateprofilescreen_doc.dart';
import 'package:doc_appointment/viewappointmentsscreen_doc.dart';
import 'package:doc_appointment/patienthistoryscreen_doc.dart';

class DoctorDashboard extends StatefulWidget {
  @override
  _DoctorDashboard createState() => _DoctorDashboard();
}

class _DoctorDashboard extends State<DoctorDashboard> {
  int totalAppointments = 0;
  bool isLoading = true;
  String? userID;

  @override
  void initState() {
    super.initState();
    _fetchTodayAppointments();
  }

  // Logout function
  void _logoutUser(BuildContext context) async {
    await SessionManager.clearUserSession();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(),
      ),
    );
  }

  // Fetch today's appointments for the logged-in doctor
  void _fetchTodayAppointments() async {
    userID = await SessionManager.getUserSession();

    try {
      DateTime today = DateTime.now();
      String formattedDate =
          "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

      // Query Firestore for today's appointments
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: userID)
          .where('appointmentTime', isGreaterThanOrEqualTo: formattedDate)
          .where('appointmentTime',
              isLessThanOrEqualTo: formattedDate + 'T23:59:59.999')
          .get();
      print("Total appointments: ${snapshot.docs.length}");
      print("Snapshot data: ${snapshot.docs}");

      setState(() {
        totalAppointments = snapshot.docs.length;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to fetch data: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          "Doctor Dashboard",
          style: TextStyle(color: cuscolors.cwhite),
        ),
        backgroundColor: cuscolors.darkblue,
        actions: [
          IconButton(
            icon: Icon(
              Icons.logout,
              color: cuscolors.cwhite,
            ),
            onPressed: () => _logoutUser(context),
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Today's Appointments",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    "$totalAppointments",
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: cuscolors.cgreen,
                    ),
                  ),
                  SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ViewAppointmentsScreenDoc(doctorId: userID!),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 50),
                      backgroundColor: cuscolors.darkblue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "View Appointments",
                      style: TextStyle(
                        fontSize: 18,
                        color: cuscolors.cwhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              UpdateProfileScreen_doc(doctorId: userID!),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 50),
                      backgroundColor: cuscolors.cgreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "Update Profile",
                      style: TextStyle(
                        fontSize: 18,
                        color: cuscolors.cwhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PatientHistoryScreen_doc(
                            doctorId: userID!,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 50),
                      backgroundColor: cuscolors.cgrey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "View History",
                      style: TextStyle(
                        fontSize: 18,
                        color: cuscolors.cwhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
