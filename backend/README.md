# `backend/`

## Responsibility
Standalone pure-Dart REST API backend and SQLite database server for the Office-Hours Booking App.

## Contents
- `pubspec.yaml`: Declares Dart server dependencies (`shelf`, `shelf_router`, `sqlite3`, `test`, `lints`).
- `analysis_options.yaml`: Enables recommended Dart lint rules.
- `bin/`: Server entrypoint executable (`server.dart`).
- `lib/`: Database schema, seed data, and REST router implementation.
- `test/`: Backend integration tests verifying endpoints and 5-minute slot booking transactions.

## Main Logic / Flow
`bin/server.dart` opens a SQLite database via `BackendDatabase.open`, seeds realistic university data once via `seedDatabase`, wires routes using `buildApiRouter`, and serves JSON over HTTP on port `8080`.

## Directory Dependencies
- **Uses:** `backend/lib/`, `backend/bin/`
- **Used by:** External REST mode of `lib/data/api_client.dart` in the Flutter mobile app.
