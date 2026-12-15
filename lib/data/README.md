# `lib/data/`

## Responsibility
Cross-platform persistence (`sqflite` on mobile/desktop, `SharedPreferences` JSON store on Web), REST networking (`ApiClient`), embedded Dart HTTP server, Gemini AI integration, and repository coordination.

## Contents
- `local_database.dart`: Conditional export selecting `local_database_io.dart` (`dart:io`) or `local_database_web.dart` (browser).
- `local_database_interface.dart`: Platform-neutral `LocalDatabaseStore` contract for CRUD operations.
- `local_database_io.dart`: SQLite schema, desktop FFI initialization, and transactional CRUD operations.
- `local_database_web.dart`: Browser-compatible `SharedPreferences` (`localStorage`) persistence implementing `LocalDatabaseStore`.
- `seed_fixtures.dart`: Shared canonical seed data builder used by both IO SQLite and Web persistence.
- `preferences_service.dart`: Persists onboarding completion, student profile, dark mode, server mode, simulated error flag, and Gemini API key.
- `embedded_dart_server.dart`: Conditional export selecting `embedded_dart_server_io.dart` (`dart:io`) or `embedded_dart_server_stub.dart` (Web).
- `embedded_dart_server_io.dart`: Runs a real `dart:io` `HttpServer` on localhost backed by `LocalDatabase` so REST calls work out-of-the-box on mobile/desktop.
- `embedded_dart_server_stub.dart`: Web stub where TCP server sockets are unavailable.
- `web_local_http_client.dart`: Browser `http.BaseClient` adapter dispatching embedded `/api/*` requests to `LocalDatabaseStore` while forwarding external URLs.
- `api_client.dart`: Executes `GET`/`POST`/`PATCH` HTTP requests, handles timeouts/errors, and throws `ApiException` for Retry UI testing.
- `gemini_ai_service.dart`: Calls Gemini `generateContent` REST endpoint when an API key is configured, with a smart offline advisor fallback.
- `office_hours_repository.dart`: Coordinates REST API calls with local persistence for notifications, notes, reminders, favorites, and AI history.

## Main Logic / Flow
UI and Riverpod providers talk only to `OfficeHoursRepository`, which sends HTTP requests through `ApiClient` (to `EmbeddedDartServer`, `WebLocalHttpClient`, or `backend/`) and persists local user data in `LocalDatabase` and `PreferencesService`.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`
- **Used by:** `lib/main.dart`, `lib/state/`, and `test/`.
