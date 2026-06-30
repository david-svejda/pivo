import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/user.dart';
import '../models/beverage.dart';
import '../models/consumption.dart';
import '../models/drinking_settings.dart';
import '../models/user_target_total.dart';
import '../models/app_stats.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiService {
  String get _base => AppConfig.baseUrl;

  Map<String, String> get _headers => {'Content-Type': 'application/json'};

  Future<dynamic> _get(String path) async {
    final res = await http.get(Uri.parse('$_base/api/$path'));
    return _handle(res);
  }

  Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$_base/api/$path'),
      headers: _headers,
      body: json.encode(body),
    );
    return _handle(res);
  }

  Future<dynamic> _put(String path, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$_base/api/$path'),
      headers: _headers,
      body: json.encode(body),
    );
    return _handle(res);
  }

  Future<void> _delete(String path) async {
    final res = await http.delete(Uri.parse('$_base/api/$path'));
    if (res.statusCode != 204 && res.statusCode ~/ 100 != 2) {
      throw ApiException(res.statusCode, res.body);
    }
  }

  dynamic _handle(http.Response res) {
    if (res.statusCode ~/ 100 == 2) {
      if (res.body.isEmpty) return null;
      return json.decode(res.body);
    }
    final msg = (() {
      try {
        return (json.decode(res.body) as Map)['error'] as String? ?? res.body;
      } catch (_) {
        return res.body;
      }
    })();
    throw ApiException(res.statusCode, msg);
  }

  // ── Users ──────────────────────────────────────────────────────────────────

  Future<List<User>> getUsers() async {
    final data = await _get('users') as List;
    return data.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<User> createUser(String name, {bool isAdmin = false}) async {
    final data = await _post('users', {'name': name, 'isAdmin': isAdmin});
    return User.fromJson(data as Map<String, dynamic>);
  }

  Future<User> updateUser(int id, String name, {required bool isAdmin}) async {
    final data =
        await _put('users/$id', {'name': name, 'isAdmin': isAdmin});
    return User.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteUser(int id) => _delete('users/$id');

  // ── Beverages ──────────────────────────────────────────────────────────────

  Future<List<Beverage>> getBeverages() async {
    final data = await _get('beverages') as List;
    return data
        .map((e) => Beverage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Beverage> createBeverage({
    required String name,
    required double amountInStock,
    required double pricePerUnit,
    required String unit,
    required bool countsTowardTarget,
  }) async {
    final data = await _post('beverages', {
      'name': name,
      'amountInStock': amountInStock,
      'pricePerUnit': pricePerUnit,
      'unit': unit,
      'countsTowardTarget': countsTowardTarget,
    });
    return Beverage.fromJson(data as Map<String, dynamic>);
  }

  Future<Beverage> updateBeverage({
    required int id,
    required String name,
    required double amountInStock,
    required double pricePerUnit,
    required String unit,
    required bool countsTowardTarget,
  }) async {
    final data = await _put('beverages/$id', {
      'name': name,
      'amountInStock': amountInStock,
      'pricePerUnit': pricePerUnit,
      'unit': unit,
      'countsTowardTarget': countsTowardTarget,
    });
    return Beverage.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteBeverage(int id) => _delete('beverages/$id');

  // ── Consumption ────────────────────────────────────────────────────────────

  Future<ConsumptionRecord> recordConsumption({
    required int userId,
    required int beverageId,
    required double quantity,
  }) async {
    final data = await _post('consumption', {
      'userId': userId,
      'beverageId': beverageId,
      'quantity': quantity,
    });
    return ConsumptionRecord.fromJson(data as Map<String, dynamic>);
  }

  Future<List<ConsumptionRecord>> getAllConsumption() async {
    final data = await _get('consumption') as List;
    return data
        .map((e) => ConsumptionRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ConsumptionRecord>> getConsumptionByUser(int userId) async {
    final data = await _get('consumption/user/$userId') as List;
    return data
        .map((e) => ConsumptionRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<UserTargetTotal>> getUserTargetTotals() async {
    final data = await _get('consumption/target-totals') as List;
    return data
        .map((e) => UserTargetTotal.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ReportEntry>> getReport() async {
    final data = await _get('consumption/report') as List;
    return data
        .map((e) => ReportEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  Future<DrinkingSettings> getSettings() async {
    final data = await _get('settings');
    return DrinkingSettings.fromJson(data as Map<String, dynamic>);
  }

  Future<AppStats> getStats() async {
    final data = await _get('stats');
    return AppStats.fromJson(data as Map<String, dynamic>);
  }

  Future<DrinkingSettings> updateDrinkingTarget(double target) async {
    final data = await _put('settings', {'drinkingTarget': target});
    return DrinkingSettings.fromJson(data as Map<String, dynamic>);
  }
}
