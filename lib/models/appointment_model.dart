import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String id;
  final String petId;
  final DateTime dateTime;
  final String withWhom; 
  final String reason;
  String status;

  Appointment({
    required this.id,
    required this.petId,
    required this.dateTime,
    required this.withWhom,
    required this.reason,
    this.status = 'scheduled',
  });

  
  factory Appointment.fromMap(String id, Map<String, dynamic> map) {
    return Appointment(
      id: id,
      petId: map['petId'] ?? '',
      dateTime: (map['dateTime'] as Timestamp).toDate(),
      withWhom: map['withWhom'] ?? '',
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'scheduled',
    );
  }

  
  Map<String, dynamic> toMap() {
    return {
      'petId': petId,
      'dateTime': Timestamp.fromDate(dateTime),
      'withWhom': withWhom,
      'reason': reason,
      'status': status,
    };
  }
}
