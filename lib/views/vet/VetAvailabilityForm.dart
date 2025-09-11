import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/views/vet/vet.dart';

class VetAvailabilityForm extends StatefulWidget {
  const VetAvailabilityForm({super.key});

  @override
  State<VetAvailabilityForm> createState() => _VetAvailabilityFormState();
}

class _VetAvailabilityFormState extends State<VetAvailabilityForm> {
  DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final _formKey = GlobalKey<FormState>();
  Future<void> addVetAvailability({
    required DateTime date,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
  }) async {
    try {
      final userId = _auth.currentUser!.uid;
      final start = DateTime(
        date.year,
        date.month,
        date.day,
        startTime.hour,
        startTime.minute,
      );
      final end = DateTime(
        date.year,
        date.month,
        date.day,
        endTime.hour,
        endTime.minute,
      );

      await _db.collection('users').doc(userId).collection('availability').add({
        'date': date.toIso8601String(),
        'startTime': start.toIso8601String(),
        'endTime': end.toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error saving availability: $e');
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: DateTime.now(),
    );
    if (date != null) setState(() => selectedDate = date);
  }

  Future<void> _pickStartTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (time != null) setState(() => startTime = time);
  }

  Future<void> _pickEndTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 17, minute: 0),
    );
    if (time != null) setState(() => endTime = time);
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (selectedDate == null || startTime == null || endTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select date and time slots')),
        );
        return;
      }

      // TODO: Save to Firestore or your backend
      final message =
          'Date: ${selectedDate!.toLocal()} '
          '\nStart: ${startTime!.format(context)} '
          '\nEnd: ${endTime!.format(context)}';

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Availability Saved'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set Availability')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              ListTile(
                title: Text(
                  selectedDate == null
                      ? 'Select Date'
                      : 'Date: ${selectedDate!.toLocal().toString().split(' ')[0]}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              ListTile(
                title: Text(
                  startTime == null
                      ? 'Select Start Time'
                      : 'Start: ${startTime!.format(context)}',
                ),
                trailing: const Icon(Icons.access_time),
                onTap: _pickStartTime,
              ),
              ListTile(
                title: Text(
                  endTime == null
                      ? 'Select End Time'
                      : 'End: ${endTime!.format(context)}',
                ),
                trailing: const Icon(Icons.access_time),
                onTap: _pickEndTime,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  await addVetAvailability(
                    date: selectedDate!,
                    startTime: startTime!,
                    endTime: endTime!,
                  ).then((value) {
                    goTo(context, VetScreen());
                  });
                },
                child: const Text('Save Availability'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
