import 'local_database.dart';

/// Web stub for `EmbeddedDartServer` where `dart:io` sockets are unavailable.
class EmbeddedDartServer {
  EmbeddedDartServer(this._db);

  // ignore: unused_field
  final LocalDatabase _db;

  String get baseUrl => 'http://127.0.0.1:8080';
  bool get isRunning => false;

  Future<void> start() async {}
  Future<void> stop() async {}
}
