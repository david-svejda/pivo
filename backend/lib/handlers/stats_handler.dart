import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../database.dart';

Router statsRouter(AppDatabase db) {
  final router = Router();

  router.get('/', (Request req) {
    return Response(
      200,
      body: json.encode(db.getStats()),
      headers: {'Content-Type': 'application/json'},
    );
  });

  return router;
}
