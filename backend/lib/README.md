# `backend/lib/`

## Responsibility
Contains the SQLite schema, initial seed generator, and REST API route handlers for the Dart backend.

## Contents
- `database.dart`: Opens SQLite (`sqlite3`) with Linux shared library fallback and creates normalized tables (`cohorts`, `campus_rooms`, `instructors`, `slots`, `bookings`, `instructor_requests`, `reviews`).
- `seed_data.dart`: Inserts 4 cohorts, 6 rooms, 6 instructors, 4 days × 12 five-minute slots per instructor, and sample bookings/requests/reviews.
- `routes.dart`: Implements `GET`/`POST`/`PATCH` Shelf routes with transactional 5-minute slot locking and CORS headers.

## Main Logic / Flow
Incoming HTTP requests hit `buildApiRouter`, execute parameterized SQLite queries, lock or release 5-minute slots inside transactions when bookings are created or cancelled, and return JSON responses.

## Directory Dependencies
- **Uses:** `sqlite3`, `shelf`, `shelf_router`
- **Used by:** `backend/bin/server.dart` and `backend/test/server_test.dart`.
