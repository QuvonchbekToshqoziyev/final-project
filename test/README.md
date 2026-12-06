# `test/`

## Responsibility
Automated unit and widget tests for the OfficeHours · KIWI Flutter application.

## Contents
- `core_models_test.dart`: Verifies form validators, 5-minute window generation, and contiguous slot validation.

## Main Logic / Flow
Tests validate core domain rules independently before UI screens and persistence are connected.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`
- **Used by:** `flutter test`.
