import 'dart:io';

import 'package:office_hours_backend/database.dart';
import 'package:office_hours_backend/routes.dart';
import 'package:office_hours_backend/seed_data.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final dbPath = Platform.environment['DB_PATH'] ?? 'office_hours_backend.db';

  final database = BackendDatabase.open(dbPath);
  seedDatabase(database.db);

  final router = buildApiRouter(database.db);
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_corsMiddleware())
      .addHandler(router.call);

  final server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);
  stdout.writeln('Team KIWI Dart REST Server listening on http://${server.address.host}:${server.port}');
}

Middleware _corsMiddleware() {
  const corsHeaders = {
    'access-control-allow-origin': '*',
    'access-control-allow-methods': 'GET, POST, PATCH, DELETE, OPTIONS',
    'access-control-allow-headers': 'Origin, Content-Type',
  };
  return (Handler innerHandler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: corsHeaders);
      }
      final response = await innerHandler(request);
      return response.change(headers: corsHeaders);
    };
  };
}
