import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:uuid/uuid.dart';

class AppointmentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Uuid _uuid = Uuid();

  // ✅ get current userId
  String get userId => _auth.currentUser!.uid;

  // ✅ Fetch all appointments for the logged-in user
  Future<List<Appointment>> fetchAppointments() async {
    final snapshot = await _firestore
        .collection('appointments')
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs
        .map((doc) => Appointment.fromMap(doc.id, doc.data()))
        .toList();
  }

  // ✅ Fetch appointments only for a specific pet of this user
  Future<List<Appointment>> fetchAppointmentsForPet(String petId) async {
    final snapshot = await _firestore
        .collection('appointments')
        .where('userId', isEqualTo: userId)
        .where('petId', isEqualTo: petId)
        .get();

    return snapshot.docs
        .map((doc) => Appointment.fromMap(doc.id, doc.data()))
        .toList();
  }

  // ✅ Book a new appointment
  Future<Appointment> bookAppointment({
    required String petId,
    required DateTime dateTime,
    required String withWhom,
    required String reason,
  }) async {
    final id = _uuid.v4();

    final appt = Appointment(
      id: id,
      userId: userId, // 👈 save current user
      petId: petId,
      dateTime: dateTime,
      withWhom: withWhom,
      reason: reason,
      status: 'scheduled',
    );

    await _firestore.collection('appointments').doc(id).set(appt.toMap());
    return appt;
  }

  // ✅ Cancel appointment
  Future<bool> cancelAppointment(String id) async {
    try {
      await _firestore
          .collection('appointments')
          .doc(id)
          .update({'status': 'cancelled'});
      return true;
    } catch (e) {
      print('Error cancelling appointment: $e');
      return false;
    }
  }

  // ✅ Reschedule appointment
  Future<bool> rescheduleAppointment(String id, DateTime newTime) async {
    try {
      await _firestore
          .collection('appointments')
          .doc(id)
          .update({'dateTime': Timestamp.fromDate(newTime)});
      return true;
    } catch (e) {
      print('Error rescheduling appointment: $e');
      return false;
    }
  }
}


