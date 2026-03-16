class Site {
  final String id;
  final String name;
  final String address;
  final String manager;
  final String startDate;

  Site({
    required this.id,
    required this.name,
    required this.address,
    required this.manager,
    required this.startDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'manager': manager,
      'start_date': startDate,
    };
  }

  factory Site.fromMap(Map<String, dynamic> map) {
    return Site(
      id: map['id'] as String,
      name: map['name'] as String,
      address: map['address'] as String,
      manager: map['manager'] as String,
      startDate: map['start_date'] as String,
    );
  }

  Site copyWith({
    String? id,
    String? name,
    String? address,
    String? manager,
    String? startDate,
  }) {
    return Site(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      manager: manager ?? this.manager,
      startDate: startDate ?? this.startDate,
    );
  }
}
