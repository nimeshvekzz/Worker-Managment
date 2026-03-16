class Worker {
  final String id;
  final String name;
  final String phone;
  final String jobType;
  final double dailyWage;
  final String joiningDate;
  final String? siteId;
  final String? photoPath;

  Worker({
    required this.id,
    required this.name,
    required this.phone,
    required this.jobType,
    required this.dailyWage,
    required this.joiningDate,
    this.siteId,
    this.photoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'job_type': jobType,
      'daily_wage': dailyWage,
      'joining_date': joiningDate,
      'site_id': siteId,
      'photo_path': photoPath,
    };
  }

  factory Worker.fromMap(Map<String, dynamic> map) {
    return Worker(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      jobType: map['job_type'] as String,
      dailyWage: (map['daily_wage'] as num).toDouble(),
      joiningDate: map['joining_date'] as String,
      siteId: map['site_id'] as String?,
      photoPath: map['photo_path'] as String?,
    );
  }

  Worker copyWith({
    String? id,
    String? name,
    String? phone,
    String? jobType,
    double? dailyWage,
    String? joiningDate,
    String? siteId,
    String? photoPath,
  }) {
    return Worker(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      jobType: jobType ?? this.jobType,
      dailyWage: dailyWage ?? this.dailyWage,
      joiningDate: joiningDate ?? this.joiningDate,
      siteId: siteId ?? this.siteId,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}
