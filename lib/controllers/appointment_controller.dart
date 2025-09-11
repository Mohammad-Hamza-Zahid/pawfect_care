import 'package:flutter/material.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:uuid/uuid.dart';  // Add this import

class AppointmentController extends ChangeNotifier {
  final List<Appointment> _appointments = [];
  final Uuid _uuid = Uuid();  // Initialize Uuid here

  List<Appointment> appointmentsForPet(String petId) =>
      _appointments.where((a) => a.petId == petId).toList();

  Appointment bookAppointment({
    required String petId,
    required DateTime dateTime,
    required String withWhom,
    required String reason,
  }) {
    final appt = Appointment(
      id: _uuid.v4(),
      petId: petId,
      dateTime: dateTime,
      withWhom: withWhom,
      reason: reason,
    );
    _appointments.add(appt);
    notifyListeners();
    return appt;
  }

  void cancelAppointment(String id) {
    final idx = _appointments.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _appointments[idx].status = 'cancelled';
      notifyListeners();
    }
  }

  void rescheduleAppointment(String id, DateTime newTime) {
    final idx = _appointments.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _appointments[idx] = Appointment(
        id: _appointments[idx].id,
        petId: _appointments[idx].petId,
        dateTime: newTime,
        withWhom: _appointments[idx].withWhom,
        reason: _appointments[idx].reason,
        status: _appointments[idx].status,
      );
      notifyListeners();
    }
  }
}