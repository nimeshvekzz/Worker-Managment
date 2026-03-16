class SalaryReport {
  final String workerId;
  final String workerName;
  final String jobType;
  final int presentDays;
  final int halfDays;
  final int absentDays;
  final double dailyWage;
  final double totalAdvances;

  SalaryReport({
    required this.workerId,
    required this.workerName,
    required this.jobType,
    required this.presentDays,
    required this.halfDays,
    required this.absentDays,
    required this.dailyWage,
    required this.totalAdvances,
  });

  double get totalEarnings =>
      (presentDays * dailyWage) + (halfDays * dailyWage * 0.5);

  double get finalSalary => totalEarnings - totalAdvances;
}
