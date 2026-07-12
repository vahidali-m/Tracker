class DieselExpense {
  final int? id;
  final String date; // yyyy-MM-dd
  final int truckId;
  final double cost;
  final double? liters;
  final String? notes;

  DieselExpense({
    this.id,
    required this.date,
    required this.truckId,
    required this.cost,
    this.liters,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'truck_id': truckId,
        'cost': cost,
        'liters': liters,
        'notes': notes,
      };

  factory DieselExpense.fromMap(Map<String, dynamic> map) => DieselExpense(
        id: map['id'] as int?,
        date: map['date'] as String,
        truckId: map['truck_id'] as int,
        cost: (map['cost'] as num).toDouble(),
        liters: (map['liters'] as num?)?.toDouble(),
        notes: map['notes'] as String?,
      );
}
