import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:uuid/uuid.dart';

class AppointmentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = Uuid();

  Future<List<Appointment>> fetchAppointments() async {
    final snapshot = await _firestore.collection('appointments').get();
    return snapshot.docs
        .map((doc) => Appointment.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<List<Appointment>> fetchAppointmentsForPet(String petId) async {
    final snapshot = await _firestore
        .collection('appointments')
        .where('petId', isEqualTo: petId)
        .get();
    return snapshot.docs
        .map((doc) => Appointment.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<Appointment> bookAppointment({
  required String petId,
  required DateTime dateTime,
  required String withWhom,
  required String reason,
  String status = 'pending',  // default pending
}) async {
  final id = _uuid.v4();
  final appt = Appointment(
    id: id,
    petId: petId,
    dateTime: dateTime,
    withWhom: withWhom,
    reason: reason,
    status: status,
  );

  await _firestore.collection('appointments').doc(id).set(appt.toMap());
  return appt;
}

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