import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:smart_construction_worker_management_system/core/services/firestore_service.dart';
import 'package:smart_construction_worker_management_system/features/worker/models/worker.dart';

class WorkerProvider extends ChangeNotifier {
  final _service = FirestoreService();
  final _uuid = const Uuid();
  List<Worker> _workers = [];

  List<Worker> get workers => _workers;

  Future<void> loadWorkers() async {
    _workers = await _service.getWorkers();
    notifyListeners();
  }

  Future<void> addWorker(Worker worker) async {
    final newWorker = worker.copyWith(id: _uuid.v4());
    await _service.insertWorker(newWorker);
    await loadWorkers();
  }

  Future<void> updateWorker(Worker worker) async {
    await _service.updateWorker(worker);
    await loadWorkers();
  }

  Future<void> deleteWorker(String id) async {
    await _service.deleteWorker(id);
    await loadWorkers();
  }

  List<Worker> getWorkersBySite(String siteId) {
    return _workers.where((w) => w.siteId == siteId).toList();
  }
}
