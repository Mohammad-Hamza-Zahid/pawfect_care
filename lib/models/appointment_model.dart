import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String id;
  final String userId;   // 👈 add userId to track owner
  final String petId;
  final DateTime dateTime;
  final String withWhom; 
  final String reason;
  String status;

  Appointment({
    required this.id,
    required this.userId,  // 👈 required in constructor
    required this.petId,
    required this.dateTime,
    required this.withWhom,
    required this.reason,
    this.status = 'scheduled',
  });

  // ✅ Convert Firestore map → Appointment
  factory Appointment.fromMap(String id, Map<String, dynamic> map) {
    return Appointment(
      id: id,
      userId: map['userId'] ?? '',
      petId: map['petId'] ?? '',
      dateTime: (map['dateTime'] as Timestamp).toDate(),
      withWhom: map['withWhom'] ?? '',
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'scheduled',
    );
  }

  // ✅ Convert Appointment → Firestore map
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,   // 👈 save userId
      'petId': petId,
      'dateTime': Timestamp.fromDate(dateTime),
      'withWhom': withWhom,
      'reason': reason,
      'status': status,
    };
  }
}
