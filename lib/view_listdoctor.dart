import 'package:doc_appointment/DoctorDetailsScreen.dart';
import 'package:doc_appointment/cuscolors.dart';
import 'package:doc_appointment/patientdashboard.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorsListScreen extends StatefulWidget {
  final String patientId;
  DoctorsListScreen({required this.patientId});
  @override
  _DoctorsListScreenState createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends State<DoctorsListScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> doctorsList = [];
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchDoctorsList();
  }

  void _fetchDoctorsList() async {
    setState(() {
      isLoading = true;
    });

    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('doctors').get();
      setState(() {
        doctorsList = snapshot.docs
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
        SnackBar(content: Text("Error fetching doctors list: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Doctors List",
            style: TextStyle(
              color: cuscolors.cwhite,
              fontWeight: FontWeight.bold,
            )),
        backgroundColor: cuscolors.cgreen,
        leading: IconButton(
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (c) => PatientDashboard()));
            },
            icon: Icon(
              Icons.arrow_back,
              color: cuscolors.cwhite,
            )),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search Doctor',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),
          isLoading
              ? Center(child: CircularProgressIndicator())
              : Expanded(
                  child: ListView.builder(
                    itemCount: doctorsList.length,
                    itemBuilder: (context, index) {
                      if (_searchController.text.isEmpty ||
                          doctorsList[index]['name']
                              .toLowerCase()
                              .contains(_searchController.text.toLowerCase())) {
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          shadowColor: cuscolors.corange,
                          elevation: 20,
                          child: ListTile(
                            title: Text(
                                doctorsList[index]['name'] ?? 'Unknown Doctor'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Specialization: ${doctorsList[index]['specialization'] ?? 'Not Available'}",
                                  style: TextStyle(fontSize: 14),
                                ),
                                Text(
                                  "Available: ${doctorsList[index]['startTime']} - ${doctorsList[index]['endTime']}",
                                  style: TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                            trailing: Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              // Navigate to the doctor details screen
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DoctorDetailsScreen(
                                      doctor: doctorsList[index],
                                      patientId: widget.patientId),
                                ),
                              );
                            },
                          ),
                        );
                      }
                      return Container(); // If doctor name doesn't match search
                    },
                  ),
                ),
        ],
      ),
    );
  }
}
