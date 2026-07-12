class Truck {
  final int? id;
  final String truckNumber;
  final String? truckName;
  final String? driverName;

  Truck({
    this.id,
    required this.truckNumber,
    this.truckName,
    this.driverName,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'truck_number': truckNumber,
        'truck_name': truckName,
        'driver_name': driverName,
      };

  factory Truck.fromMap(Map<String, dynamic> map) => Truck(
        id: map['id'] as int?,
        truckNumber: map['truck_number'] as String,
        truckName: map['truck_name'] as String?,
        driverName: map['driver_name'] as String?,
      );

  String get displayName =>
      (truckName != null && truckName!.trim().isNotEmpty)
          ? '$truckNumber ($truckName)'
          : truckNumber;
}
