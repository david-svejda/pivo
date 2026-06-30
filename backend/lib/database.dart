import 'package:sqlite3/sqlite3.dart';
import 'models/user.dart';
import 'models/beverage.dart';
import 'models/consumption.dart';

class AppDatabase {
  final Database _db;

  AppDatabase(String path) : _db = sqlite3.open(path) {
    _migrate();
  }

  void _migrate() {
    _db.execute('PRAGMA foreign_keys = ON');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        name     TEXT    NOT NULL,
        is_admin INTEGER NOT NULL DEFAULT 0
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS beverages (
        id                    INTEGER PRIMARY KEY AUTOINCREMENT,
        name                  TEXT    NOT NULL,
        amount_in_stock       REAL    NOT NULL DEFAULT 0,
        price_per_unit        REAL    NOT NULL DEFAULT 0,
        unit                  TEXT    NOT NULL DEFAULT 'ks',
        counts_toward_target  INTEGER NOT NULL DEFAULT 0
      )
    ''');
    // Add column to existing databases that predate this field.
    final bevCols = _db
        .select('PRAGMA table_info(beverages)')
        .map((r) => r['name'] as String)
        .toSet();
    if (!bevCols.contains('counts_toward_target')) {
      _db.execute(
          'ALTER TABLE beverages ADD COLUMN counts_toward_target INTEGER NOT NULL DEFAULT 0');
    }
    _db.execute('''
      CREATE TABLE IF NOT EXISTS consumption (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id      INTEGER NOT NULL REFERENCES users(id),
        beverage_id  INTEGER NOT NULL REFERENCES beverages(id),
        quantity     REAL    NOT NULL DEFAULT 1,
        timestamp    TEXT    NOT NULL
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  void close() => _db.dispose();

  // ── Users ──────────────────────────────────────────────────────────────────

  List<User> getUsers() {
    return _db
        .select('SELECT id, name, is_admin FROM users ORDER BY name')
        .map(User.fromRow)
        .toList();
  }

  User? getUserById(int id) {
    final rows = _db
        .select('SELECT id, name, is_admin FROM users WHERE id = ?', [id]);
    return rows.isEmpty ? null : User.fromRow(rows.first);
  }

  User createUser(String name, bool isAdmin) {
    _db.execute('INSERT INTO users (name, is_admin) VALUES (?, ?)',
        [name, isAdmin ? 1 : 0]);
    return getUserById(_db.lastInsertRowId)!;
  }

  User? updateUser(int id, String name, bool isAdmin) {
    _db.execute('UPDATE users SET name = ?, is_admin = ? WHERE id = ?',
        [name, isAdmin ? 1 : 0, id]);
    return getUserById(id);
  }

  bool deleteUser(int id) {
    _db.execute('DELETE FROM users WHERE id = ?', [id]);
    return _db.updatedRows > 0;
  }

  // ── Beverages ──────────────────────────────────────────────────────────────

  List<Beverage> getBeverages() {
    return _db
        .select(
            'SELECT id, name, amount_in_stock, price_per_unit, unit, counts_toward_target FROM beverages ORDER BY name')
        .map(Beverage.fromRow)
        .toList();
  }

  Beverage? getBeverageById(int id) {
    final rows = _db.select(
        'SELECT id, name, amount_in_stock, price_per_unit, unit, counts_toward_target FROM beverages WHERE id = ?',
        [id]);
    return rows.isEmpty ? null : Beverage.fromRow(rows.first);
  }

  Beverage createBeverage(String name, double amountInStock,
      double pricePerUnit, String unit, bool countsTowardTarget) {
    _db.execute(
        'INSERT INTO beverages (name, amount_in_stock, price_per_unit, unit, counts_toward_target) VALUES (?, ?, ?, ?, ?)',
        [name, amountInStock, pricePerUnit, unit, countsTowardTarget ? 1 : 0]);
    return getBeverageById(_db.lastInsertRowId)!;
  }

  Beverage? updateBeverage(int id, String name, double amountInStock,
      double pricePerUnit, String unit, bool countsTowardTarget) {
    _db.execute(
        'UPDATE beverages SET name = ?, amount_in_stock = ?, price_per_unit = ?, unit = ?, counts_toward_target = ? WHERE id = ?',
        [name, amountInStock, pricePerUnit, unit, countsTowardTarget ? 1 : 0, id]);
    return getBeverageById(id);
  }

  bool deleteBeverage(int id) {
    _db.execute('DELETE FROM beverages WHERE id = ?', [id]);
    return _db.updatedRows > 0;
  }

  // ── Consumption ────────────────────────────────────────────────────────────

  ConsumptionRecord recordConsumption(
      int userId, int beverageId, double quantity) {
    final timestamp = DateTime.now().toIso8601String();
    _db.execute(
        'INSERT INTO consumption (user_id, beverage_id, quantity, timestamp) VALUES (?, ?, ?, ?)',
        [userId, beverageId, quantity, timestamp]);
    _db.execute(
        'UPDATE beverages SET amount_in_stock = MAX(0, amount_in_stock - ?) WHERE id = ?',
        [quantity, beverageId]);
    return getConsumptionRecordById(_db.lastInsertRowId)!;
  }

  ConsumptionRecord? getConsumptionRecordById(int id) {
    final rows = _db.select('''
      SELECT c.id, u.name AS user_name, b.name AS beverage_name, b.unit,
             c.quantity, b.price_per_unit, c.timestamp
      FROM consumption c
      JOIN users u ON u.id = c.user_id
      JOIN beverages b ON b.id = c.beverage_id
      WHERE c.id = ?
    ''', [id]);
    return rows.isEmpty ? null : ConsumptionRecord.fromRow(rows.first);
  }

  List<ConsumptionRecord> getAllConsumption() {
    return _db.select('''
      SELECT c.id, u.name AS user_name, b.name AS beverage_name, b.unit,
             c.quantity, b.price_per_unit, c.timestamp
      FROM consumption c
      JOIN users u ON u.id = c.user_id
      JOIN beverages b ON b.id = c.beverage_id
      ORDER BY c.timestamp DESC
    ''').map(ConsumptionRecord.fromRow).toList();
  }

  List<ConsumptionRecord> getConsumptionByUser(int userId) {
    return _db.select('''
      SELECT c.id, u.name AS user_name, b.name AS beverage_name, b.unit,
             c.quantity, b.price_per_unit, c.timestamp
      FROM consumption c
      JOIN users u ON u.id = c.user_id
      JOIN beverages b ON b.id = c.beverage_id
      WHERE c.user_id = ?
      ORDER BY c.timestamp DESC
    ''', [userId]).map(ConsumptionRecord.fromRow).toList();
  }

  List<ReportEntry> getReport() {
    return _db.select('''
      SELECT u.name AS user_name, b.name AS beverage_name,
             SUM(c.quantity)                    AS total_quantity,
             SUM(c.quantity * b.price_per_unit) AS total_cost
      FROM consumption c
      JOIN users u ON u.id = c.user_id
      JOIN beverages b ON b.id = c.beverage_id
      GROUP BY c.user_id, c.beverage_id
      ORDER BY u.name, b.name
    ''').map(ReportEntry.fromRow).toList();
  }

  // ── Settings ───────────────────────────────────────────────────────────────

  String? getSetting(String key) {
    final rows = _db.select('SELECT value FROM settings WHERE key = ?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  void setSetting(String key, String value) {
    _db.execute(
        'INSERT INTO settings (key, value) VALUES (?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value',
        [key, value]);
  }

  double getDrinkingTarget() {
    final v = getSetting('drinking_target');
    return v == null ? 0 : (double.tryParse(v) ?? 0);
  }

  List<Map<String, dynamic>> getUserTargetConsumption() {
    return _db.select('''
      SELECT u.id AS user_id, u.name AS user_name,
             COALESCE((
               SELECT SUM(c.quantity)
               FROM consumption c
               JOIN beverages b ON b.id = c.beverage_id
               WHERE c.user_id = u.id AND b.counts_toward_target = 1
             ), 0) AS total
      FROM users u
      ORDER BY total DESC, u.name
    ''').map((r) => {
          'userId': r['user_id'] as int,
          'userName': r['user_name'] as String,
          'total': (r['total'] as num).toDouble(),
        }).toList();
  }

  Map<String, dynamic> getStats() {
    final rows = _db.select('''
      SELECT b.name, b.counts_toward_target,
             SUM(c.quantity)                    AS total_quantity,
             SUM(c.quantity * b.price_per_unit) AS total_cost
      FROM consumption c
      JOIN beverages b ON b.id = c.beverage_id
      GROUP BY c.beverage_id
      ORDER BY total_quantity DESC
    ''');

    double totalCost = 0;
    double totalQuantity = 0;
    double targetQuantity = 0;
    final byBeverage = <Map<String, dynamic>>[];

    for (final row in rows) {
      final qty = (row['total_quantity'] as num).toDouble();
      final cost = (row['total_cost'] as num).toDouble();
      final counts = (row['counts_toward_target'] as int) != 0;
      totalCost += cost;
      totalQuantity += qty;
      if (counts) targetQuantity += qty;
      byBeverage.add({
        'name': row['name'] as String,
        'totalQuantity': qty,
        'totalCost': cost,
        'countsTowardTarget': counts,
      });
    }

    return {
      'totalCost': totalCost,
      'totalQuantity': totalQuantity,
      'targetQuantity': targetQuantity,
      'byBeverage': byBeverage,
      'overallLeader': _queryLeader(''),
      'todayLeader': _queryLeader("AND DATE(c.timestamp) = DATE('now')"),
    };
  }

  Map<String, dynamic>? _queryLeader(String extraWhere) {
    final rows = _db.select('''
      SELECT u.name, SUM(c.quantity) AS total
      FROM consumption c
      JOIN users u ON u.id = c.user_id
      JOIN beverages b ON b.id = c.beverage_id
      WHERE b.counts_toward_target = 1 $extraWhere
      GROUP BY c.user_id
      ORDER BY total DESC
      LIMIT 1
    ''');
    if (rows.isEmpty) return null;
    return {
      'name': rows.first['name'] as String,
      'total': (rows.first['total'] as num).toDouble(),
    };
  }

  double getTotalConsumedTowardTarget() {
    final rows = _db.select('''
      SELECT COALESCE(SUM(c.quantity), 0) AS total
      FROM consumption c
      JOIN beverages b ON b.id = c.beverage_id
      WHERE b.counts_toward_target = 1
    ''');
    return (rows.first['total'] as num).toDouble();
  }
}
