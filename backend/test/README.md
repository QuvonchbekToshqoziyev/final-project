# `backend/test/`

## Responsibility
Automated tests for the Dart backend SQLite database and Shelf REST API routes.

## Contents
- `server_test.dart`: Verifies `/health`, cohort filtering on `/api/instructors`, 5-minute granular `/api/instructors/:id/slots`, and booking creation/cancellation transactions.

## Main Logic / Flow
Each test opens an in-memory SQLite database, seeds sample records, invokes `buildApiRouter` directly with `shelf.Request`, and asserts HTTP status codes and JSON payloads.

## Directory Dependencies
- **Uses:** `backend/lib/`
- **Used by:** `dart test` inside `backend/`.
