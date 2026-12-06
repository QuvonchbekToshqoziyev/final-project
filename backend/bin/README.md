# `backend/bin/`

## Responsibility
Provides the executable CLI entrypoint for launching the standalone Dart HTTP server.

## Contents
- `server.dart`: Parses `PORT` and `DB_PATH` environment variables, initializes SQLite + seed data, and starts the Shelf HTTP server.

## Main Logic / Flow
Initializes `BackendDatabase`, runs `seedDatabase` if empty, attaches `logRequests()` middleware to `buildApiRouter`, and binds `InternetAddress.anyIPv4` on port `8080`.

## Directory Dependencies
- **Uses:** `backend/lib/` (`database.dart`, `seed_data.dart`, `routes.dart`)
- **Used by:** Developers or live demo scripts running `dart run bin/server.dart`.
