import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:doc_appointment/cuscolors.dart';

class ViewAppointmentsScreenDoc extends StatefulWidget {
  final String doctorId;

  ViewAppointmentsScreenDoc({required this.doctorId});

  @override
  _ViewAppointmentsScreenDocState createState() =>
      _ViewAppointmentsScreenDocState();
}

class _ViewAppointmentsScreenDocState extends State<ViewAppointmentsScreenDoc> {
  bool isLoading = true;
  Map<String, List<Map<String, dynamic>>> groupedAppointments = {};
  DateTime? selectedDate;
  bool sortAscending = true;

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  void _fetchAppointments() async {
    try {
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: widget.doctorId)
          .orderBy('appointmentTime', descending: !sortAscending)
          .get();

      final Map<String, List<Map<String, dynamic>>> groupedData = {
        'pending': [],
        'accepted': [],
        'rejected': [],
      };

      for (var doc in snapshot.docs) {
        final Map<String, dynamic> appointmentData =
            doc.data() as Map<String, dynamic>;

        final DocumentSnapshot patientSnapshot = await FirebaseFirestore
            .instance
            .collection('patients')
            .doc(appointmentData['patientId'])
            .get();

        if (patientSnapshot.exists) {
          appointmentData['patientDetails'] =
              patientSnapshot.data() as Map<String, dynamic>;
        } else {
          appointmentData['patientDetails'] = null;
        }

        final String status = appointmentData['status'] ?? 'pending';
        groupedData[status]?.add({
          'id': doc.id,
          ...appointmentData,
        });
      }

      setState(() {
        groupedAppointments = groupedData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load appointments: $e")),
      );
    }
  }

  void _updateAppointmentStatus(String appointmentId, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(appointmentId)
          .update({'status': status});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Appointment $status successfully.")),
      );

      _fetchAppointments();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update appointment status: $e")),
      );
    }
  }

  void _filterAppointmentsByDate(DateTime date) {
    setState(() {
      selectedDate = date;
    });
  }

  void _toggleSortOrder() {
    setState(() {
      sortAscending = !sortAscending;
      _fetchAppointments();
    });
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment) {
    final DateTime appointmentDate =
        DateTime.parse(appointment['appointmentTime']);

    if (selectedDate != null && !isSameDay(appointmentDate, selectedDate!)) {
      return SizedBox.shrink();
    }

    final patient = appointment['patientDetails'];
    final String patientName = patient?['name'] ?? 'Unknown Patient';
    final String patientPhone = patient?['phone'] ?? 'N/A';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 20,
      shadowColor: cuscolors.cred,
      child: ListTile(
        title: Text(
          'Patient Name: $patientName',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 5,
            ),
            Text(
              "Date: ${DateFormat('MMM dd, yyyy').format(appointmentDate)}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(
              height: 5,
            ),
            Text(
              "Time: ${DateFormat('hh:mm a').format(appointmentDate)}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(
              height: 5,
            ),
            Text(
              "Phone: $patientPhone",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        trailing: Column(
          children: [
            Expanded(
              child: IconButton(
                onPressed: () =>
                    _updateAppointmentStatus(appointment['id'], 'accepted'),
                icon: Icon(
                  Icons.check,
                  color: cuscolors.cgreen,
                ),
              ),
            ),
            Expanded(
              child: IconButton(
                onPressed: () =>
                    _updateAppointmentStatus(appointment['id'], 'rejected'),
                icon: Icon(
                  Icons.cancel,
                  color: cuscolors.cred,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupedAppointments(
      String status, List<Map<String, dynamic>> appointments) {
    return appointments.isEmpty
        ? SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                status.toUpperCase(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: cuscolors.darkblue,
                ),
              ),
              SizedBox(height: 8),
              ...appointments.map(_buildAppointmentCard).toList(),
            ],
          );
  }

  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Appointments",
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
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today, color: cuscolors.cwhite),
            onPressed: () async {
              DateTime? pickedDate = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (pickedDate != null) {
                _filterAppointmentsByDate(pickedDate);
              }
            },
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (groupedAppointments.isNotEmpty) ...[
                      _buildGroupedAppointments(
                          'Pending', groupedAppointments['pending']!),
                      SizedBox(height: 16),
                      _buildGroupedAppointments(
                          'Accepted', groupedAppointments['accepted']!),
                      SizedBox(height: 16),
                      _buildGroupedAppointments(
                          'Rejected', groupedAppointments['rejected']!),
                    ],
                    if (groupedAppointments.isEmpty)
                      Center(child: Text("No appointments found.")),
                  ],
                ),
              ),
            ),
    );
  }
}
