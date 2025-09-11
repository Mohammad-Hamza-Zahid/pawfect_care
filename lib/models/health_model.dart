class HealthRecord {
  final String id;
  final String petId;
  final String type;
  final DateTime date;
  final DateTime? nextDue;
  final String notes;

  HealthRecord({
    required this.id,
    required this.petId,
    required this.type,
    required this.date,
    this.nextDue,
    this.notes = '',
  });

  // Create a copy with optional new values
  HealthRecord copyWith({
    String? id,
    String? petId,
    String? type,
    DateTime? date,
    DateTime? nextDue,
    String? notes,
  }) {
    return HealthRecord(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      type: type ?? this.type,
      date: date ?? this.date,
      nextDue: nextDue ?? this.nextDue,
      notes: notes ?? this.notes,
    );
  }

  // Convert to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'petId': petId,
      'type': type,
      'date': date.toIso8601String(),
      'nextDue': nextDue?.toIso8601String(),
      'notes': notes,
    };
  }

  // Create from JSON map
  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    return HealthRecord(
      id: json['id'] as String,
      petId: json['petId'] as String,
      type: json['type'] as String,
      date: DateTime.parse(json['date'] as String),
      nextDue: json['nextDue'] != null ? DateTime.parse(json['nextDue'] as String) : null,
      notes: json['notes'] as String? ?? '',
    );
  }
}