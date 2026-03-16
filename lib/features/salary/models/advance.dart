class Advance {
  final String id;
  final String workerId;
  final double amount;
  final String date;
  final String? reason;

  Advance({
    required this.id,
    required this.workerId,
    required this.amount,
    required this.date,
    this.reason,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'worker_id': workerId,
      'amount': amount,
      'date': date,
      'reason': reason,
    };
  }

  factory Advance.fromMap(Map<String, dynamic> map) {
    return Advance(
      id: map['id'] as String,
      workerId: map['worker_id'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: map['date'] as String,
      reason: map['reason'] as String?,
    );
  }
}
