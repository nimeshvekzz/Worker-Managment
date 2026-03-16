import 'package:flutter/material.dart';
import 'package:smart_construction_worker_management_system/core/services/firestore_service.dart';
import 'package:smart_construction_worker_management_system/features/attendance/models/attendance.dart';
import 'package:smart_construction_worker_management_system/features/worker/models/worker.dart';

class AttendanceProvider extends ChangeNotifier {
  final _service = FirestoreService();

  Map<String, AttendanceStatus> _todayAttendance = {};
  List<Attendance> _workerHistory = [];

  Map<String, AttendanceStatus> get todayAttendance => _todayAttendance;
  List<Attendance> get workerHistory => _workerHistory;

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> loadTodayAttendance() async {
    final today = _formatDate(DateTime.now());
    await loadAttendanceForDate(today);
  }

  Future<void> loadAttendanceForDate(String date) async {
    final records = await _service.getAttendanceByDate(date);
    _todayAttendance = {for (var r in records) r.workerId: r.status};
    notifyListeners();
  }

  Future<void> loadWorkerHistory(String workerId) async {
    _workerHistory = await _service.getAttendanceByWorker(workerId);
    notifyListeners();
  }

  Future<void> _saveBatch(
    List<Worker> workers,
    Map<String, AttendanceStatus> statusMap,
    String date,
  ) async {
    final futures = workers.map((worker) {
      final status = statusMap[worker.id] ?? AttendanceStatus.absent;
      final id = '${worker.id}_$date';
      final record = Attendance(
        id: id,
        workerId: worker.id,
        date: date,
        status: status,
      );
      return _service.markAttendance(record);
    });
    await Future.wait(futures);
  }

  Future<void> saveAttendanceBatch(
    List<Worker> workers,
    Map<String, AttendanceStatus> statusMap,
    String date,
  ) async {
    await _saveBatch(workers, statusMap, date);
    _todayAttendance = statusMap;
    notifyListeners();
  }

  Future<int> getTodayPresentCount() async {
    final today = _formatDate(DateTime.now());
    return await _service.getTodayPresentCount(today);
  }
}
