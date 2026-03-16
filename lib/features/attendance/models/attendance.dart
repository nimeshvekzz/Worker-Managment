enum AttendanceStatus { present, absent, halfDay }

extension AttendanceStatusExtension on AttendanceStatus {
  String get value {
    switch (this) {
      case AttendanceStatus.present:
        return 'present';
      case AttendanceStatus.absent:
        return 'absent';
      case AttendanceStatus.halfDay:
        return 'half_day';
    }
  }

  String get label {
    switch (this) {
      case AttendanceStatus.present:
        return 'P';
      case AttendanceStatus.absent:
        return 'A';
      case AttendanceStatus.halfDay:
        return 'H';
    }
  }

  static AttendanceStatus fromValue(String value) {
    switch (value) {
      case 'present':
        return AttendanceStatus.present;
      case 'half_day':
        return AttendanceStatus.halfDay;
      default:
        return AttendanceStatus.absent;
    }
  }
}

class Attendance {
  final String id;
  final String workerId;
  final String date; // yyyy-MM-dd
  final AttendanceStatus status;

  Attendance({
    required this.id,
    required this.workerId,
    required this.date,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'worker_id': workerId,
      'date': date,
      'status': status.value,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'] as String,
      workerId: map['worker_id'] as String,
      date: map['date'] as String,
      status: AttendanceStatusExtension.fromValue(map['status'] as String),
    );
  }
}
