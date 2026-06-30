import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../database.dart';

Router consumptionRouter(AppDatabase db) {
  final router = Router();

  router.post('/', (Request req) async {
    final body = await _parseBody(req);
    final userId = body['userId'] as int?;
    final beverageId = body['beverageId'] as int?;
    final quantity = (body['quantity'] as num?)?.toDouble() ?? 1;
    if (userId == null || beverageId == null) {
      return _error('userId and beverageId are required', 400);
    }
    if (quantity <= 0) return _error('quantity must be positive', 400);
    final user = db.getUserById(userId);
    if (user == null) return _error('user not found', 404);
    final bev = db.getBeverageById(beverageId);
    if (bev == null) return _error('beverage not found', 404);
    final record = db.recordConsumption(userId, beverageId, quantity);
    return _json(record.toJson(), 201);
  });

  router.get('/', (Request req) {
    final records = db.getAllConsumption().map((r) => r.toJson()).toList();
    return _json(records);
  });

  router.get('/report', (Request req) {
    final entries = db.getReport().map((e) => e.toJson()).toList();
    return _json(entries);
  });

  router.get('/target-totals', (Request req) {
    return _json(db.getUserTargetConsumption());
  });

  router.get('/user/<id>', (Request req, String id) {
    final userId = int.tryParse(id);
    if (userId == null) return _error('invalid id', 400);
    final records =
        db.getConsumptionByUser(userId).map((r) => r.toJson()).toList();
    return _json(records);
  });

  return router;
}

Future<Map<String, dynamic>> _parseBody(Request req) async {
  final body = await req.readAsString();
  return body.isEmpty ? {} : (json.decode(body) as Map<String, dynamic>);
}

Response _json(dynamic data, [int status = 200]) => Response(
      status,
      body: json.encode(data),
      headers: {'Content-Type': 'application/json'},
    );

Response _error(String message, int status) => Response(
      status,
      body: json.encode({'error': message}),
      headers: {'Content-Type': 'application/json'},
    );
