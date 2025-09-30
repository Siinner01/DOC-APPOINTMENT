import 'package:doc_appointment/cuscolors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DoctorDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> doctor;
  final String patientId;

  DoctorDetailsScreen({required this.doctor, required this.patientId});

  @override
  _DoctorDetailsScreenState createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  DateTime? selectedDate;
  DateTime? selectedSlot;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;
    final startTime = _convertTimeToDate(doctor['startTime']);
    final endTime = _convertTimeToDate(doctor['endTime']);
    final timeSlots = _generateTimeSlots(startTime, endTime);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          doctor['name'],
          style: TextStyle(
            color: cuscolors.cwhite,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: cuscolors.cgreen,
        leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(
              Icons.arrow_back,
              color: cuscolors.cwhite,
            )),
      ),
      body: SingleChildScrollView(
        // Wrapping body in a SingleChildScrollView to prevent overflow
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Specialization: ${doctor['specialization'] ?? 'N/A'}",
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cuscolors.cgrey,
                shape: RoundedRectangleBorder(),
              ),
              onPressed: () async {
                await _selectDate(context);
              },
              child: Text(
                  style: TextStyle(color: cuscolors.cwhite),
                  selectedDate == null
                      ? "Select Date"
                      : DateFormat('yyyy-MM-dd').format(selectedDate!)),
            ),
            SizedBox(height: 20),
            Text(
              "Available Time Slots:",
              style: TextStyle(color: cuscolors.cwhite),
            ),
            SizedBox(height: 10),
            // Displaying slots in rows
            Wrap(
              spacing: 10.0, // Space between the rows
              runSpacing: 10.0, // Space between the columns
              children: timeSlots.map((slot) {
                return ChoiceChip(
                  label: Text(TimeOfDay.fromDateTime(slot).format(context)),
                  selected: selectedSlot == slot,
                  onSelected: (selected) {
                    setState(() {
                      selectedSlot = selected ? slot : null;
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cuscolors.cgrey,
                shape: RoundedRectangleBorder(),
              ),
              onPressed: selectedSlot == null || selectedDate == null
                  ? null
                  : () {
                      _bookAppointment(doctor['id'], selectedSlot!);
                    },
              child: isLoading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text(
                      "Book Appointment",
                      style: TextStyle(color: cuscolors.cwhite),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime currentDate = DateTime.now();
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: currentDate,
      lastDate: DateTime(currentDate.year + 1),
    );
    if (pickedDate != null && pickedDate != selectedDate) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  DateTime _convertTimeToDate(String timeStr) {
    final now = DateTime.now();
    final timeFormat = DateFormat("h:mm a"); // 12-hour format
    final parsedTime = timeFormat.parse(timeStr);
    return DateTime(
        now.year, now.month, now.day, parsedTime.hour, parsedTime.minute);
  }

  List<DateTime> _generateTimeSlots(DateTime startTime, DateTime endTime) {
    List<DateTime> slots = [];
    DateTime currentSlot = startTime;
    while (currentSlot.isBefore(endTime)) {
      slots.add(currentSlot);
      currentSlot = currentSlot.add(Duration(minutes: 30));
    }
    return slots;
  }

  Future<void> _bookAppointment(String doctorId, DateTime selectedTime) async {
    setState(() {
      isLoading = true;
    });

    try {
      // Combining selectedDate and selectedSlot to form the full appointment time
      DateTime appointmentTime = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
        selectedTime.hour,
        selectedTime.minute,
      );

      // Check if this exact time slot is already booked for this doctor
      final snapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: doctorId)
          .where('appointmentTime',
              isEqualTo: appointmentTime.toIso8601String())
          .get();

      if (snapshot.docs.isEmpty) {
        // Slot is available, proceed with booking
        await FirebaseFirestore.instance.collection('appointments').add({
          'doctorId': doctorId,
          'patientId': widget.patientId, // Use real patient ID
          'appointmentTime': appointmentTime.toIso8601String(),
          'status': 'pending',
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Appointment booked successfully!")),
        );
        Navigator.pop(context);
      } else {
        // Slot already taken
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  "The selected time slot is already taken. Please choose a different date or time.")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error booking appointment: $e")),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }
}
