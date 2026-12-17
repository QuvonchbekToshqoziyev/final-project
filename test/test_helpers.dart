import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:office_hours_app/data/local_database.dart';
import 'package:office_hours_app/data/web_local_http_client.dart';

/// Pumps frames while allowing background SQLite isolate calls to complete.
Future<void> pumpRealAsync(WidgetTester tester, {int cycles = 4}) async {
  for (var i = 0; i < cycles; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Creates an in-memory HTTP client backed by [LocalDatabase] so widget tests
/// exercise full HTTP JSON serialization inside `FakeAsync` without TCP sockets.
http.Client createMockApiClient(LocalDatabase db) {
  return WebLocalHttpClient(db: db, useLocalStore: () => true);
}
