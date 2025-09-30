import 'package:doc_appointment/cuscolors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class PatientHistoryScreen_doc extends StatefulWidget {
  final String doctorId;

  PatientHistoryScreen_doc({required this.doctorId});

  @override
  _PatientHistoryScreen_docState createState() =>
      _PatientHistoryScreen_docState();
}

class _PatientHistoryScreen_docState extends State<PatientHistoryScreen_doc> {
  bool isLoading = true;
  List<Map<String, dynamic>> patientHistory = [];
  DateTime? selectedDate; // Variable to store the selected date

  @override
  void initState() {
    super.initState();
    _fetchPatientHistory();
  }

  void _fetchPatientHistory({DateTime? filterDate}) async {
    try {
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: widget.doctorId)
          .where('status', whereIn: ['accepted', 'rejected'])
          .orderBy('appointmentTime',
              descending: true) // Ensure Firestore order
          .get();

      if (snapshot.docs.isEmpty) {
        print("No data found for doctorId ${widget.doctorId}");
      }

      // Fetch patient details for each appointment
      List<Map<String, dynamic>> tempPatientHistory = [];
      for (var doc in snapshot.docs) {
        var appointmentData = doc.data() as Map<String, dynamic>;
        var patientId = appointmentData['patientId'];
        DateTime appointmentDate =
            DateTime.parse(appointmentData['appointmentTime']);

        // If a filter date is provided, only include appointments from that date
        if (filterDate != null &&
            (appointmentDate.year != filterDate.year ||
                appointmentDate.month != filterDate.month ||
                appointmentDate.day != filterDate.day)) {
          continue;
        }

        // Fetch patient details from the 'patients' collection
        var patientDoc = await FirebaseFirestore.instance
            .collection('patients')
            .doc(patientId)
            .get();

        if (patientDoc.exists) {
          var patientData = patientDoc.data() as Map<String, dynamic>;

          // Combine patient data with appointment data
          tempPatientHistory.add({
            'id': doc.id,
            'patientId': patientData['id'],
            'patientName': patientData['name'],
            'patientPhone': patientData['phone'],
            'appointmentTime': appointmentData['appointmentTime'],
            'status': appointmentData['status'],
          });
        }
      }

      // Sort the fetched data based on appointmentTime (descending order)
      tempPatientHistory.sort((a, b) {
        DateTime aDate = DateTime.parse(a['appointmentTime']);
        DateTime bDate = DateTime.parse(b['appointmentTime']);
        return bDate.compareTo(aDate); // Sort in descending order
      });

      setState(() {
        patientHistory = tempPatientHistory;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load patient history: $e")),
      );
    }
  }

  // Convert string 'appointmentTime' to DateTime, assuming it's in ISO 8601 format
  DateTime _parseAppointmentTime(String appointmentTime) {
    try {
      return DateTime.parse(appointmentTime);
    } catch (e) {
      return DateTime.now(); // Fallback to current date in case of an error
    }
  }

  Widget _buildPatientCard(Map<String, dynamic> patient) {
    DateTime appointmentDate =
        _parseAppointmentTime(patient['appointmentTime']);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 20,
      shadowColor: cuscolors.cred,
      child: ListTile(
        title: Text(
          patient['patientName'] ?? 'Unknown Patient',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
                "Phone: ${patient['patientPhone'] ?? 'N/A'}"), // Display patient's phone
            Text(
              "Appointment Date: ${DateFormat('MMM dd, yyyy').format(appointmentDate)}", // Format appointment date
            ),
            Text("Status: ${patient['status']}"),
          ],
        ),
        //  trailing: Icon(Icons.arrow_forward_ios),
        onTap: () {
          // Navigate to detailed view (if needed)
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PatientDetailScreen(
                patientId: patient['patientId'],
                patientName: patient['patientName'] ?? 'Unknown Patient',
              ),
            ),
          );
        },
      ),
    );
  }

  // Open the DatePicker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime picked = await showDatePicker(
          context: context,
          initialDate: selectedDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        ) ??
        DateTime.now();

    if (picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        isLoading = true;
      });
      // Fetch the patient history again with the selected date filter
      _fetchPatientHistory(filterDate: selectedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Patient History",
          style: TextStyle(color: cuscolors.cwhite),
        ),
        backgroundColor: cuscolors.darkblue,
        leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(
              Icons.arrow_back,
              color: cuscolors.cwhite,
            )),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today, color: cuscolors.cwhite),
            onPressed: () {
              _selectDate(context); // Open the date picker
            },
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : patientHistory.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 80, color: cuscolors.cgrey),
                      SizedBox(height: 10),
                      Text("No history available.",
                          style:
                              TextStyle(fontSize: 16, color: cuscolors.cgrey)),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView(
                    children: patientHistory
                        .map((patient) => _buildPatientCard(patient))
                        .toList(),
                  ),
                ),
    );
  }
}

class PatientDetailScreen extends StatelessWidget {
  final String patientId;
  final String patientName;

  PatientDetailScreen({required this.patientId, required this.patientName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Patient Details"),
        backgroundColor: cuscolors.darkblue,
      ),
      body: Center(
        child: Text(
          "Details for $patientName\n(ID: $patientId)",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
