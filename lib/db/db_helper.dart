import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/truck.dart';
import '../models/vendor.dart';
import '../models/borrow_vendor.dart';
import '../models/trip.dart';
import '../models/borrow_transaction.dart';
import '../models/diesel_expense.dart';

class DbHelper {
  DbHelper._internal();
  static final DbHelper instance = DbHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'raw_material_app.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE trucks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        truck_number TEXT NOT NULL,
        truck_name TEXT,
        driver_name TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE vendors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE borrow_vendors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE trips (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        truck_id INTEGER NOT NULL,
        vendor_id INTEGER NOT NULL,
        material TEXT,
        quantity REAL,
        amount REAL NOT NULL,
        notes TEXT,
        FOREIGN KEY (truck_id) REFERENCES trucks(id),
        FOREIGN KEY (vendor_id) REFERENCES vendors(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE borrow_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        borrow_vendor_id INTEGER NOT NULL,
        material TEXT,
        quantity REAL,
        cost REAL NOT NULL,
        truck_id INTEGER,
        notes TEXT,
        FOREIGN KEY (borrow_vendor_id) REFERENCES borrow_vendors(id),
        FOREIGN KEY (truck_id) REFERENCES trucks(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE diesel_expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        truck_id INTEGER NOT NULL,
        cost REAL NOT NULL,
        liters REAL,
        notes TEXT,
        FOREIGN KEY (truck_id) REFERENCES trucks(id)
      )
    ''');
  }

  // ---------------- TRUCKS ----------------
  Future<int> insertTruck(Truck t) async =>
      (await database).insert('trucks', t.toMap()..remove('id'));

  Future<int> updateTruck(Truck t) async =>
      (await database).update('trucks', t.toMap(), where: 'id = ?', whereArgs: [t.id]);

  Future<int> deleteTruck(int id) async =>
      (await database).delete('trucks', where: 'id = ?', whereArgs: [id]);

  Future<List<Truck>> getTrucks() async {
    final rows = await (await database).query('trucks', orderBy: 'truck_number ASC');
    return rows.map((r) => Truck.fromMap(r)).toList();
  }

  // ---------------- VENDORS ----------------
  Future<int> insertVendor(Vendor v) async =>
      (await database).insert('vendors', v.toMap()..remove('id'));

  Future<int> updateVendor(Vendor v) async =>
      (await database).update('vendors', v.toMap(), where: 'id = ?', whereArgs: [v.id]);

  Future<int> deleteVendor(int id) async =>
      (await database).delete('vendors', where: 'id = ?', whereArgs: [id]);

  Future<List<Vendor>> getVendors() async {
    final rows = await (await database).query('vendors', orderBy: 'name ASC');
    return rows.map((r) => Vendor.fromMap(r)).toList();
  }

  // ---------------- BORROW VENDORS ----------------
  Future<int> insertBorrowVendor(BorrowVendor v) async =>
      (await database).insert('borrow_vendors', v.toMap()..remove('id'));

  Future<int> updateBorrowVendor(BorrowVendor v) async => (await database)
      .update('borrow_vendors', v.toMap(), where: 'id = ?', whereArgs: [v.id]);

  Future<int> deleteBorrowVendor(int id) async =>
      (await database).delete('borrow_vendors', where: 'id = ?', whereArgs: [id]);

  Future<List<BorrowVendor>> getBorrowVendors() async {
    final rows = await (await database).query('borrow_vendors', orderBy: 'name ASC');
    return rows.map((r) => BorrowVendor.fromMap(r)).toList();
  }

  // ---------------- TRIPS ----------------
  Future<int> insertTrip(Trip t) async =>
      (await database).insert('trips', t.toMap()..remove('id'));

  Future<int> updateTrip(Trip t) async =>
      (await database).update('trips', t.toMap(), where: 'id = ?', whereArgs: [t.id]);

  Future<int> deleteTrip(int id) async =>
      (await database).delete('trips', where: 'id = ?', whereArgs: [id]);

  Future<List<Trip>> getTrips({int? truckId, int? vendorId, String? month}) async {
    final where = <String>[];
    final args = <Object?>[];
    if (truckId != null) {
      where.add('truck_id = ?');
      args.add(truckId);
    }
    if (vendorId != null) {
      where.add('vendor_id = ?');
      args.add(vendorId);
    }
    if (month != null) {
      where.add("strftime('%Y-%m', date) = ?");
      args.add(month);
    }
    final rows = await (await database).query(
      'trips',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC, id DESC',
    );
    return rows.map((r) => Trip.fromMap(r)).toList();
  }

  // ---------------- BORROW TRANSACTIONS ----------------
  Future<int> insertBorrowTransaction(BorrowTransaction t) async =>
      (await database).insert('borrow_transactions', t.toMap()..remove('id'));

  Future<int> updateBorrowTransaction(BorrowTransaction t) async =>
      (await database).update('borrow_transactions', t.toMap(),
          where: 'id = ?', whereArgs: [t.id]);

  Future<int> deleteBorrowTransaction(int id) async => (await database)
      .delete('borrow_transactions', where: 'id = ?', whereArgs: [id]);

  Future<List<BorrowTransaction>> getBorrowTransactions(
      {int? borrowVendorId, String? month}) async {
    final where = <String>[];
    final args = <Object?>[];
    if (borrowVendorId != null) {
      where.add('borrow_vendor_id = ?');
      args.add(borrowVendorId);
    }
    if (month != null) {
      where.add("strftime('%Y-%m', date) = ?");
      args.add(month);
    }
    final rows = await (await database).query(
      'borrow_transactions',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC, id DESC',
    );
    return rows.map((r) => BorrowTransaction.fromMap(r)).toList();
  }

  // ---------------- DIESEL EXPENSES ----------------
  Future<int> insertDiesel(DieselExpense d) async =>
      (await database).insert('diesel_expenses', d.toMap()..remove('id'));

  Future<int> updateDiesel(DieselExpense d) async => (await database)
      .update('diesel_expenses', d.toMap(), where: 'id = ?', whereArgs: [d.id]);

  Future<int> deleteDiesel(int id) async =>
      (await database).delete('diesel_expenses', where: 'id = ?', whereArgs: [id]);

  Future<List<DieselExpense>> getDieselExpenses({int? truckId, String? month}) async {
    final where = <String>[];
    final args = <Object?>[];
    if (truckId != null) {
      where.add('truck_id = ?');
      args.add(truckId);
    }
    if (month != null) {
      where.add("strftime('%Y-%m', date) = ?");
      args.add(month);
    }
    final rows = await (await database).query(
      'diesel_expenses',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC, id DESC',
    );
    return rows.map((r) => DieselExpense.fromMap(r)).toList();
  }

  // ---------------- REPORTS ----------------

  /// Overall totals for a given month (yyyy-MM).
  Future<Map<String, double>> monthlyOverallSummary(String month) async {
    final db = await database;

    final tripAgg = await db.rawQuery(
      "SELECT COUNT(*) as cnt, COALESCE(SUM(amount),0) as total FROM trips WHERE strftime('%Y-%m', date) = ?",
      [month],
    );
    final borrowAgg = await db.rawQuery(
      "SELECT COALESCE(SUM(cost),0) as total FROM borrow_transactions WHERE strftime('%Y-%m', date) = ?",
      [month],
    );
    final dieselAgg = await db.rawQuery(
      "SELECT COALESCE(SUM(cost),0) as total FROM diesel_expenses WHERE strftime('%Y-%m', date) = ?",
      [month],
    );

    final tripCount = (tripAgg.first['cnt'] as int?) ?? 0;
    final revenue = (tripAgg.first['total'] as num?)?.toDouble() ?? 0.0;
    final borrowCost = (borrowAgg.first['total'] as num?)?.toDouble() ?? 0.0;
    final dieselCost = (dieselAgg.first['total'] as num?)?.toDouble() ?? 0.0;

    return {
      'tripCount': tripCount.toDouble(),
      'revenue': revenue,
      'borrowCost': borrowCost,
      'dieselCost': dieselCost,
      'netEstimate': revenue - borrowCost - dieselCost,
    };
  }

  /// Per-truck breakdown (trips, revenue, diesel) for a given month.
  Future<List<Map<String, dynamic>>> monthlyTruckSummary(String month) async {
    final db = await database;
    final trucks = await getTrucks();
    final result = <Map<String, dynamic>>[];

    for (final truck in trucks) {
      final tripAgg = await db.rawQuery(
        "SELECT COUNT(*) as cnt, COALESCE(SUM(amount),0) as total FROM trips WHERE truck_id = ? AND strftime('%Y-%m', date) = ?",
        [truck.id, month],
      );
      final dieselAgg = await db.rawQuery(
        "SELECT COALESCE(SUM(cost),0) as total FROM diesel_expenses WHERE truck_id = ? AND strftime('%Y-%m', date) = ?",
        [truck.id, month],
      );

      result.add({
        'truck': truck,
        'tripCount': (tripAgg.first['cnt'] as int?) ?? 0,
        'revenue': (tripAgg.first['total'] as num?)?.toDouble() ?? 0.0,
        'dieselCost': (dieselAgg.first['total'] as num?)?.toDouble() ?? 0.0,
      });
    }
    return result;
  }

  /// Per-vendor totals. If month is null, all-time.
  Future<List<Map<String, dynamic>>> vendorSummary({String? month}) async {
    final db = await database;
    final vendors = await getVendors();
    final result = <Map<String, dynamic>>[];

    for (final vendor in vendors) {
      final where = StringBuffer('vendor_id = ?');
      final args = <Object?>[vendor.id];
      if (month != null) {
        where.write(" AND strftime('%Y-%m', date) = ?");
        args.add(month);
      }
      final agg = await db.rawQuery(
        'SELECT COUNT(*) as cnt, COALESCE(SUM(amount),0) as total FROM trips WHERE $where',
        args,
      );
      result.add({
        'vendor': vendor,
        'tripCount': (agg.first['cnt'] as int?) ?? 0,
        'totalAmount': (agg.first['total'] as num?)?.toDouble() ?? 0.0,
      });
    }
    return result;
  }

  /// Per-borrow-vendor totals. If month is null, all-time.
  Future<List<Map<String, dynamic>>> borrowVendorSummary({String? month}) async {
    final db = await database;
    final borrowVendors = await getBorrowVendors();
    final result = <Map<String, dynamic>>[];

    for (final bv in borrowVendors) {
      final where = StringBuffer('borrow_vendor_id = ?');
      final args = <Object?>[bv.id];
      if (month != null) {
        where.write(" AND strftime('%Y-%m', date) = ?");
        args.add(month);
      }
      final agg = await db.rawQuery(
        'SELECT COUNT(*) as cnt, COALESCE(SUM(quantity),0) as qty, COALESCE(SUM(cost),0) as total FROM borrow_transactions WHERE $where',
        args,
      );
      result.add({
        'borrowVendor': bv,
        'txnCount': (agg.first['cnt'] as int?) ?? 0,
        'totalQuantity': (agg.first['qty'] as num?)?.toDouble() ?? 0.0,
        'totalCost': (agg.first['total'] as num?)?.toDouble() ?? 0.0,
      });
    }
    return result;
  }
}
