import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../database.dart';

Router beveragesRouter(AppDatabase db) {
  final router = Router();

  router.get('/', (Request req) {
    final beverages = db.getBeverages().map((b) => b.toJson()).toList();
    return _json(beverages);
  });

  router.post('/', (Request req) async {
    final body = await _parseBody(req);
    final name = body['name'] as String?;
    final amount = (body['amountInStock'] as num?)?.toDouble() ?? 0;
    final price = (body['pricePerUnit'] as num?)?.toDouble() ?? 0;
    final unit = body['unit'] as String? ?? 'ks';
    final counts = body['countsTowardTarget'] as bool? ?? false;
    if (name == null || name.trim().isEmpty) {
      return _error('name is required', 400);
    }
    final bev = db.createBeverage(name.trim(), amount, price, unit, counts);
    return _json(bev.toJson(), 201);
  });

  router.put('/<id>', (Request req, String id) async {
    final bevId = int.tryParse(id);
    if (bevId == null) return _error('invalid id', 400);
    final body = await _parseBody(req);
    final name = body['name'] as String?;
    final amount = (body['amountInStock'] as num?)?.toDouble() ?? 0;
    final price = (body['pricePerUnit'] as num?)?.toDouble() ?? 0;
    final unit = body['unit'] as String? ?? 'ks';
    final counts = body['countsTowardTarget'] as bool? ?? false;
    if (name == null || name.trim().isEmpty) {
      return _error('name is required', 400);
    }
    final bev =
        db.updateBeverage(bevId, name.trim(), amount, price, unit, counts);
    if (bev == null) return _error('not found', 404);
    return _json(bev.toJson());
  });

  router.delete('/<id>', (Request req, String id) {
    final bevId = int.tryParse(id);
    if (bevId == null) return _error('invalid id', 400);
    final deleted = db.deleteBeverage(bevId);
    if (!deleted) return _error('not found', 404);
    return Response(204);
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
