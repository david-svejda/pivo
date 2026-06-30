import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../database.dart';

Router settingsRouter(AppDatabase db) {
  final router = Router();

  router.get('/', (Request req) {
    return _json({
      'drinkingTarget': db.getDrinkingTarget(),
      'totalConsumed': db.getTotalConsumedTowardTarget(),
    });
  });

  router.put('/', (Request req) async {
    final body = await _parseBody(req);
    final target = (body['drinkingTarget'] as num?)?.toDouble();
    if (target == null || target < 0) {
      return _error('drinkingTarget must be a non-negative number', 400);
    }
    db.setSetting('drinking_target', target.toString());
    return _json({
      'drinkingTarget': db.getDrinkingTarget(),
      'totalConsumed': db.getTotalConsumedTowardTarget(),
    });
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
