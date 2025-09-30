import 'package:doc_appointment/cuscolors.dart';
import 'package:doc_appointment/patientdashboard.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PatientHistoryScreen extends StatefulWidget {
  final String patientId;
  //final String doctorId; required this.doctorId

  PatientHistoryScreen({required this.patientId});

  @override
  _PatientHistoryScreenState createState() => _PatientHistoryScreenState();
}

class _PatientHistoryScreenState extends State<PatientHistoryScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> patientHistory = [];

  @override
  void initState() {
    super.initState();
    _fetchPatientHistory();
  }

  // Fetch the history of appointments for a patient with the doctor
  void _fetchPatientHistory() async {
    setState(() {
      isLoading = true;
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .where('patientId', isEqualTo: widget.patientId)
          //  .where('doctorId', isEqualTo: widget.doctorId)
          .get();

      setState(() {
        patientHistory = snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data() as Map<String, dynamic>,
                })
            .toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching patient history: $e")),
      );
    }
  }

  // Build the UI for each patient history item
  Widget _buildHistoryCard(Map<String, dynamic> history) {
    final appointmentDate = DateTime.parse(history['appointmentTime']);
    final appointmentTime = "${appointmentDate.hour}:${appointmentDate.minute}";

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 20,
      shadowColor: cuscolors.cgrey,
      child: ListTile(
        title: Text(
          "Appointment on ${appointmentDate.toLocal()}",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text("Time: $appointmentTime"),
            Text("Status: ${history['status']}"),
            Text("Reason: ${history['reason'] ?? 'N/A'}"),
          ],
        ),
        // trailing: Icon(Icons.arrow_forward_ios),
        onTap: () {
          // Handle tap event to show more details if needed
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Your History with the Doctor",
          style: TextStyle(color: cuscolors.cwhite),
        ),
        backgroundColor: cuscolors.cgreen,
        leading: IconButton(
            onPressed: () {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (c) => PatientDashboard()));
            },
            icon: Icon(
              Icons.arrow_back,
              color: cuscolors.cwhite,
            )),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : patientHistory.isEmpty
              ? Center(child: Text("No history available with this doctor."))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView(
                    children: patientHistory
                        .map((history) => _buildHistoryCard(history))
                        .toList(),
                  ),
                ),
    );
  }
}
