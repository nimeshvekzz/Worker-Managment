import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:smart_construction_worker_management_system/core/services/firestore_service.dart';
import 'package:smart_construction_worker_management_system/features/salary/models/advance.dart';

class AdvanceProvider extends ChangeNotifier {
  final _service = FirestoreService();
  final _uuid = const Uuid();
  List<Advance> _advances = [];

  List<Advance> get advances => _advances;

  Future<void> loadAllAdvances() async {
    _advances = await _service.getAllAdvances();
    notifyListeners();
  }

  Future<List<Advance>> getAdvancesForWorker(String workerId) async {
    return await _service.getAdvancesByWorker(workerId);
  }

  Future<double> getTotalAdvancesForWorker(String workerId) async {
    return await _service.getTotalAdvancesByWorker(workerId);
  }

  Future<void> addAdvance(Advance advance) async {
    final newAdvance = Advance(
      id: _uuid.v4(),
      workerId: advance.workerId,
      amount: advance.amount,
      date: advance.date,
      reason: advance.reason,
    );
    await _service.insertAdvance(newAdvance);
    await loadAllAdvances();
  }

  Future<void> deleteAdvance(String id) async {
    await _service.deleteAdvance(id);
    await loadAllAdvances();
  }
}
