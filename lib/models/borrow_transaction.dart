class BorrowTransaction {
  final int? id;
  final String date; // yyyy-MM-dd
  final int borrowVendorId;
  final String? material;
  final double? quantity;
  final double cost;
  final int? truckId; // optional
  final String? notes;

  BorrowTransaction({
    this.id,
    required this.date,
    required this.borrowVendorId,
    this.material,
    this.quantity,
    required this.cost,
    this.truckId,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'borrow_vendor_id': borrowVendorId,
        'material': material,
        'quantity': quantity,
        'cost': cost,
        'truck_id': truckId,
        'notes': notes,
      };

  factory BorrowTransaction.fromMap(Map<String, dynamic> map) =>
      BorrowTransaction(
        id: map['id'] as int?,
        date: map['date'] as String,
        borrowVendorId: map['borrow_vendor_id'] as int,
        material: map['material'] as String?,
        quantity: (map['quantity'] as num?)?.toDouble(),
        cost: (map['cost'] as num).toDouble(),
        truckId: map['truck_id'] as int?,
        notes: map['notes'] as String?,
      );
}
