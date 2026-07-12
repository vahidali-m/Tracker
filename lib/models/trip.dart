class Trip {
  final int? id;
  final String date; // yyyy-MM-dd
  final int truckId;
  final int vendorId;
  final String? material;
  final double? quantity;
  final double amount;
  final String? notes;

  Trip({
    this.id,
    required this.date,
    required this.truckId,
    required this.vendorId,
    this.material,
    this.quantity,
    required this.amount,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'truck_id': truckId,
        'vendor_id': vendorId,
        'material': material,
        'quantity': quantity,
        'amount': amount,
        'notes': notes,
      };

  factory Trip.fromMap(Map<String, dynamic> map) => Trip(
        id: map['id'] as int?,
        date: map['date'] as String,
        truckId: map['truck_id'] as int,
        vendorId: map['vendor_id'] as int,
        material: map['material'] as String?,
        quantity: (map['quantity'] as num?)?.toDouble(),
        amount: (map['amount'] as num).toDouble(),
        notes: map['notes'] as String?,
      );
}
