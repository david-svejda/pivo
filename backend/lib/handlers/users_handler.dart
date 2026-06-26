import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../database.dart';

Router usersRouter(AppDatabase db) {
  final router = Router();

  router.get('/', (Request req) {
    final users = db.getUsers().map((u) => u.toJson()).toList();
    return _json(users);
  });

  router.post('/', (Request req) async {
    final body = await _parseBody(req);
    final name = body['name'] as String?;
    final isAdmin = body['isAdmin'] as bool? ?? false;
    if (name == null || name.trim().isEmpty) {
      return _error('name is required', 400);
    }
    final user = db.createUser(name.trim(), isAdmin);
    return _json(user.toJson(), 201);
  });

  router.put('/<id>', (Request req, String id) async {
    final userId = int.tryParse(id);
    if (userId == null) return _error('invalid id', 400);
    final body = await _parseBody(req);
    final name = body['name'] as String?;
    final isAdmin = body['isAdmin'] as bool? ?? false;
    if (name == null || name.trim().isEmpty) {
      return _error('name is required', 400);
    }
    final user = db.updateUser(userId, name.trim(), isAdmin);
    if (user == null) return _error('not found', 404);
    return _json(user.toJson());
  });

  router.delete('/<id>', (Request req, String id) {
    final userId = int.tryParse(id);
    if (userId == null) return _error('invalid id', 400);
    final deleted = db.deleteUser(userId);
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
