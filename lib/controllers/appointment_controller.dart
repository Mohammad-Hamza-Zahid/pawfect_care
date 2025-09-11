import 'package:flutter/material.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:pawfect_care/services/appointment_service.dart';

class AppointmentController extends ChangeNotifier {
  final AppointmentService _service = AppointmentService();

  List<Appointment> _appointments = [];
  List<Appointment> get appointments => _appointments;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // ✅ Fetch all appointments for the logged-in user
  Future<void> loadAppointments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _appointments = await _service.fetchAppointments();
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // ✅ Get appointments for a specific pet
  List<Appointment> appointmentsForPet(String petId) {
    return _appointments.where((a) => a.petId == petId).toList();
  }

  // ✅ Book appointment (save in Firestore)
  Future<void> bookAppointment({
    required String petId,
    required DateTime dateTime,
    required String withWhom,
    required String reason,
  }) async {
    try {
      final appt = await _service.bookAppointment(
        petId: petId,
        dateTime: dateTime,
        withWhom: withWhom,
        reason: reason,
      );
      _appointments.add(appt);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ✅ Cancel appointment
  Future<void> cancelAppointment(String id) async {
    final success = await _service.cancelAppointment(id);
    if (success) {
      final idx = _appointments.indexWhere((a) => a.id == id);
      if (idx != -1) {
        _appointments[idx].status = 'cancelled';
        notifyListeners();
      }
    }
  }

  // ✅ Reschedule appointment
  Future<void> rescheduleAppointment(String id, DateTime newTime) async {
    final success = await _service.rescheduleAppointment(id, newTime);
    if (success) {
      final idx = _appointments.indexWhere((a) => a.id == id);
      if (idx != -1) {
        _appointments[idx] = Appointment(
          id: _appointments[idx].id,
          userId: _appointments[idx].userId,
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
}
