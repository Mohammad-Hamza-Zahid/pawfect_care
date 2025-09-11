import 'package:pawfect_care/models/health_model.dart';
import 'package:uuid/uuid.dart';

class HealthRecordService {
  final List<HealthRecord> _records = [];
  final Uuid _uuid = Uuid();

  // Fetch all health records (simulate async)
  Future<List<HealthRecord>> fetchHealthRecords() async {
    await Future.delayed(Duration(milliseconds: 500));
    return List.unmodifiable(_records);
  }

  // Fetch health records for a specific pet
  Future<List<HealthRecord>> fetchRecordsForPet(String petId) async {
    await Future.delayed(Duration(milliseconds: 300));
    return _records.where((r) => r.petId == petId).toList();
  }

  // Add a new health record
  Future<HealthRecord> addHealthRecord({
    required String petId,
    required String type,
    required DateTime date,
    DateTime? nextDue,
    String notes = '',
  }) async {
    final record = HealthRecord(
      id: _uuid.v4(),
      petId: petId,
      type: type,
      date: date,
      nextDue: nextDue,
      notes: notes,
    );
    _records.add(record);
    await Future.delayed(Duration(milliseconds: 300));
    return record;
  }

  // Update an existing health record by id
  Future<bool> updateHealthRecord(HealthRecord updatedRecord) async {
    final idx = _records.indexWhere((r) => r.id == updatedRecord.id);
    if (idx != -1) {
      _records[idx] = updatedRecord;
      await Future.delayed(Duration(milliseconds: 300));
      return true;
    }
    return false;
  }

  // Delete a health record by id
  Future<bool> deleteHealthRecord(String id) async {
    final idx = _records.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _records.removeAt(idx);
      await Future.delayed(Duration(milliseconds: 300));
      return true;
    }
    return false;
  }
}