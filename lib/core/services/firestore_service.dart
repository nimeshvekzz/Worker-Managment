import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_construction_worker_management_system/features/worker/models/worker.dart';
import 'package:smart_construction_worker_management_system/features/site/models/site.dart';
import 'package:smart_construction_worker_management_system/features/attendance/models/attendance.dart';
import 'package:smart_construction_worker_management_system/features/salary/models/advance.dart';
import 'package:smart_construction_worker_management_system/core/models/salary_report.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── SITES ──────────────────────────────────────────────────────────────────

  Future<void> insertSite(Site site) async {
    await _db.collection('sites').doc(site.id).set(site.toMap());
  }

  Future<List<Site>> getSites() async {
    final snapshot = await _db.collection('sites').orderBy('name').get();
    return snapshot.docs.map((doc) => Site.fromMap(doc.data())).toList();
  }

  Future<Site?> getSiteById(String id) async {
    final doc = await _db.collection('sites').doc(id).get();
    if (!doc.exists) return null;
    return Site.fromMap(doc.data()!);
  }

  Future<void> updateSite(Site site) async {
    await _db.collection('sites').doc(site.id).update(site.toMap());
  }

  Future<void> deleteSite(String id) async {
    await _db.collection('sites').doc(id).delete();
  }

  // ─── WORKERS ────────────────────────────────────────────────────────────────

  Future<void> insertWorker(Worker worker) async {
    await _db.collection('workers').doc(worker.id).set(worker.toMap());
  }

  Future<List<Worker>> getWorkers() async {
    final snapshot = await _db.collection('workers').orderBy('name').get();
    return snapshot.docs.map((doc) => Worker.fromMap(doc.data())).toList();
  }

  Future<List<Worker>> getWorkersBySite(String siteId) async {
    final snapshot = await _db
        .collection('workers')
        .where('site_id', isEqualTo: siteId)
        .get();
    return snapshot.docs.map((doc) => Worker.fromMap(doc.data())).toList();
  }

  Future<Worker?> getWorkerById(String id) async {
    final doc = await _db.collection('workers').doc(id).get();
    if (!doc.exists) return null;
    return Worker.fromMap(doc.data()!);
  }

  Future<void> updateWorker(Worker worker) async {
    await _db.collection('workers').doc(worker.id).update(worker.toMap());
  }

  Future<void> deleteWorker(String id) async {
    await _db.collection('workers').doc(id).delete();
  }

  Future<int> getWorkerCount() async {
    final snapshot = await _db.collection('workers').count().get();
    return snapshot.count ?? 0;
  }

  // ─── ATTENDANCE ─────────────────────────────────────────────────────────────

  Future<void> markAttendance(Attendance attendance) async {
    await _db
        .collection('attendance')
        .doc(attendance.id)
        .set(attendance.toMap());
  }

  Future<List<Attendance>> getAttendanceByDate(String date) async {
    final snapshot = await _db
        .collection('attendance')
        .where('date', isEqualTo: date)
        .get();
    return snapshot.docs.map((doc) => Attendance.fromMap(doc.data())).toList();
  }

  Future<List<Attendance>> getAttendanceByWorker(String workerId) async {
    final snapshot = await _db
        .collection('attendance')
        .where('worker_id', isEqualTo: workerId)
        .get();
    final list =
        snapshot.docs.map((doc) => Attendance.fromMap(doc.data())).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<int> getTodayPresentCount(String date) async {
    final snapshot = await _db
        .collection('attendance')
        .where('date', isEqualTo: date)
        .where('status', whereIn: ['present', 'half_day'])
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  // ─── ADVANCES ───────────────────────────────────────────────────────────────

  Future<void> insertAdvance(Advance advance) async {
    await _db.collection('advances').doc(advance.id).set(advance.toMap());
  }

  Future<List<Advance>> getAdvancesByWorker(String workerId) async {
    final snapshot = await _db
        .collection('advances')
        .where('worker_id', isEqualTo: workerId)
        .get();
    final list =
        snapshot.docs.map((doc) => Advance.fromMap(doc.data())).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<List<Advance>> getAllAdvances() async {
    final snapshot = await _db
        .collection('advances')
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs.map((doc) => Advance.fromMap(doc.data())).toList();
  }

  Future<double> getTotalAdvancesByWorker(String workerId) async {
    final snapshot = await _db
        .collection('advances')
        .where('worker_id', isEqualTo: workerId)
        .get();
    double total = 0;
    for (var doc in snapshot.docs) {
      total += (doc.data()['amount'] as num).toDouble();
    }
    return total;
  }

  Future<double> getTotalAdvancesByWorkerAndMonth(
    String workerId,
    int month,
    int year,
  ) async {
    final monthStr = month.toString().padLeft(2, '0');
    final prefix = '$year-$monthStr';

    final snapshot = await _db
        .collection('advances')
        .where('worker_id', isEqualTo: workerId)
        .get();

    double total = 0;
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final date = data['date'] as String;
      if (date.startsWith(prefix)) {
        total += (data['amount'] as num).toDouble();
      }
    }
    return total;
  }

  Future<void> deleteAdvance(String id) async {
    await _db.collection('advances').doc(id).delete();
  }

  // ─── SALARY REPORT ──────────────────────────────────────────────────────────

  Future<SalaryReport> getSalaryReport(
    String workerId,
    int month,
    int year,
  ) async {
    final worker = await getWorkerById(workerId);
    if (worker == null) {
      throw Exception('Worker not found: $workerId');
    }

    final monthStr = month.toString().padLeft(2, '0');
    final prefix = '$year-$monthStr';

    final attendanceSnapshot = await _db
        .collection('attendance')
        .where('worker_id', isEqualTo: workerId)
        .get();

    int present = 0, halfDay = 0, absent = 0;
    for (var doc in attendanceSnapshot.docs) {
      final data = doc.data();
      final date = data['date'] as String;
      if (date.startsWith(prefix)) {
        final status = data['status'] as String;
        if (status == 'present') present++;
        if (status == 'half_day') halfDay++;
        if (status == 'absent') absent++;
      }
    }

    final totalAdvances = await getTotalAdvancesByWorkerAndMonth(
      workerId,
      month,
      year,
    );

    return SalaryReport(
      workerId: workerId,
      workerName: worker.name,
      jobType: worker.jobType,
      presentDays: present,
      halfDays: halfDay,
      absentDays: absent,
      dailyWage: worker.dailyWage,
      totalAdvances: totalAdvances,
    );
  }

  Future<List<SalaryReport>> getBulkSalaryReports(
    int month,
    int year, {
    String? siteId,
  }) async {
    final workers = siteId == null ? await getWorkers() : await getWorkersBySite(siteId);
    if (workers.isEmpty) return [];

    final monthStr = month.toString().padLeft(2, '0');
    final prefix = '$year-$monthStr';

    // 1. Fetch all attendance for this month in one go
    final attendanceSnapshot = await _db
        .collection('attendance')
        .where('date', isGreaterThanOrEqualTo: '$prefix-01')
        .where('date', isLessThanOrEqualTo: '$prefix-31')
        .get();

    // 2. Fetch all advances for this month in one go
    final advancesSnapshot = await _db
        .collection('advances')
        .where('date', isGreaterThanOrEqualTo: '$prefix-01')
        .where('date', isLessThanOrEqualTo: '$prefix-31')
        .get();

    // 3. Group data by workerId
    final Map<String, List<Attendance>> attendanceMap = {};
    for (var doc in attendanceSnapshot.docs) {
      final att = Attendance.fromMap(doc.data());
      attendanceMap.putIfAbsent(att.workerId, () => []).add(att);
    }

    final Map<String, double> advancesMap = {};
    for (var doc in advancesSnapshot.docs) {
      final data = doc.data();
      final wId = data['worker_id'] as String;
      final amount = (data['amount'] as num).toDouble();
      advancesMap[wId] = (advancesMap[wId] ?? 0) + amount;
    }

    // 4. Build reports using local data
    return workers.map((worker) {
      final wAttendance = attendanceMap[worker.id] ?? [];
      int present = 0, halfDay = 0, absent = 0;
      for (var att in wAttendance) {
        if (att.status == AttendanceStatus.present) present++;
        if (att.status == AttendanceStatus.halfDay) halfDay++;
        if (att.status == AttendanceStatus.absent) absent++;
      }

      return SalaryReport(
        workerId: worker.id,
        workerName: worker.name,
        jobType: worker.jobType,
        presentDays: present,
        halfDays: halfDay,
        absentDays: absent,
        dailyWage: worker.dailyWage,
        totalAdvances: advancesMap[worker.id] ?? 0.0,
      );
    }).toList();
  }

  Future<double> getMonthlyTotalSalary(int month, int year) async {
    final reports = await getBulkSalaryReports(month, year);
    return reports.fold<double>(0.0, (total, r) => total + r.finalSalary);
  }
}