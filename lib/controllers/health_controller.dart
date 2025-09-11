import 'package:flutter/material.dart';
import 'package:pawfect_care/models/health_model.dart';
import 'package:pawfect_care/services/health_service.dart';

class HealthRecordController extends ChangeNotifier {
  final HealthRecordService _service;

  List<HealthRecord> _records = [];

  HealthRecordController(this._service);

  List<HealthRecord> get records => _records;

  Future<void> loadRecords() async {
    _records = await _service.fetchHealthRecords();
    notifyListeners();
  }

  Future<void> loadRecordsForPet(String petId) async {
    _records = await _service.fetchRecordsForPet(petId);
    notifyListeners();
  }

  Future<void> addRecord({
    required String petId,
    required String type,
    required DateTime date,
    DateTime? nextDue,
    String notes = '',
  }) async {
    final record = await _service.addHealthRecord(
      petId: petId,
      type: type,
      date: date,
      nextDue: nextDue,
      notes: notes,
    );
    _records.add(record);
    notifyListeners();
  }

  Future<void> updateRecord(HealthRecord updatedRecord) async {
    final success = await _service.updateHealthRecord(updatedRecord);
    if (success) {
      final idx = _records.indexWhere((r) => r.id == updatedRecord.id);
      if (idx != -1) {
        _records[idx] = updatedRecord;
        notifyListeners();
      }
    }
  }

  Future<void> deleteRecord(String id) async {
    final success = await _service.deleteHealthRecord(id);
    if (success) {
      _records.removeWhere((r) => r.id == id);
      notifyListeners();
    }
  }
}