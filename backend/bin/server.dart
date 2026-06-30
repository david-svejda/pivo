import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_static/shelf_static.dart';
import 'package:pivo_backend/database.dart';
import 'package:pivo_backend/handlers/users_handler.dart';
import 'package:pivo_backend/handlers/beverages_handler.dart';
import 'package:pivo_backend/handlers/consumption_handler.dart';
import 'package:pivo_backend/handlers/settings_handler.dart';
import 'package:pivo_backend/handlers/stats_handler.dart';

void main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final dbPath = Platform.environment['DB_PATH'] ?? 'pivo.db';

  final db = AppDatabase(dbPath);

  final api = Router();
  api.mount('/users', usersRouter(db).call);
  api.mount('/beverages', beveragesRouter(db).call);
  api.mount('/consumption', consumptionRouter(db).call);
  api.mount('/settings', settingsRouter(db).call);
  api.mount('/stats', statsRouter(db).call);

  Handler handler;

  final webDir = Directory('web');
  if (webDir.existsSync()) {
    final staticHandler =
        createStaticHandler('web', defaultDocument: 'index.html');
    handler = Cascade()
        .add(_apiHandler(api))
        .add(staticHandler)
        .handler;
  } else {
    handler = _apiHandler(api);
  }

  final pipeline = Pipeline()
      .addMiddleware(_corsMiddleware())
      .addMiddleware(logRequests())
      .addHandler(handler);

  final server = await io.serve(pipeline, InternetAddress.anyIPv4, port);
  print('Pivo server listening on port ${server.port}');
}

// Strips the /api prefix and delegates to the API router.
Handler _apiHandler(Router api) => (Request req) {
      if (req.url.path.startsWith('api/')) {
        final stripped = req.change(path: 'api/');
        return api(stripped);
      }
      return Response.notFound('{"error":"not found"}',
          headers: {'Content-Type': 'application/json'});
    };

Middleware _corsMiddleware() {
  const headers = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
  };
  return (Handler inner) => (Request req) async {
        if (req.method == 'OPTIONS') {
          return Response.ok('', headers: headers);
        }
        final res = await inner(req);
        return res.change(headers: headers);
      };
}
