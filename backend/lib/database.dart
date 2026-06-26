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
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        name             TEXT    NOT NULL,
        amount_in_stock  REAL    NOT NULL DEFAULT 0,
        price_per_unit   REAL    NOT NULL DEFAULT 0,
        unit             TEXT    NOT NULL DEFAULT 'ks'
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS consumption (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id      INTEGER NOT NULL REFERENCES users(id),
        beverage_id  INTEGER NOT NULL REFERENCES beverages(id),
        quantity     REAL    NOT NULL DEFAULT 1,
        timestamp    TEXT    NOT NULL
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
            'SELECT id, name, amount_in_stock, price_per_unit, unit FROM beverages ORDER BY name')
        .map(Beverage.fromRow)
        .toList();
  }

  Beverage? getBeverageById(int id) {
    final rows = _db.select(
        'SELECT id, name, amount_in_stock, price_per_unit, unit FROM beverages WHERE id = ?',
        [id]);
    return rows.isEmpty ? null : Beverage.fromRow(rows.first);
  }

  Beverage createBeverage(
      String name, double amountInStock, double pricePerUnit, String unit) {
    _db.execute(
        'INSERT INTO beverages (name, amount_in_stock, price_per_unit, unit) VALUES (?, ?, ?, ?)',
        [name, amountInStock, pricePerUnit, unit]);
    return getBeverageById(_db.lastInsertRowId)!;
  }

  Beverage? updateBeverage(int id, String name, double amountInStock,
      double pricePerUnit, String unit) {
    _db.execute(
        'UPDATE beverages SET name = ?, amount_in_stock = ?, price_per_unit = ?, unit = ? WHERE id = ?',
        [name, amountInStock, pricePerUnit, unit, id]);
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
}
