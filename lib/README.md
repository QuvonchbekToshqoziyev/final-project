# `lib/`

## Responsibility
Root source directory for the OfficeHours · KIWI Flutter mobile application.

## Contents
- `core/`: Theme, static constants, form validators, and 5-minute date/time helpers.
- `models/`: Immutable domain classes and JSON serialization for cohorts, instructors, 5-minute slots, bookings, requests, reminders, notes, reviews, and AI suggestions.
- `widgets/`: Reusable presentation widgets (`AsyncStateView`, `StatusBadge`, `SectionHeader`, `KiwiAppBar`, `AppShellScaffold`).

## Main Logic / Flow
Initial foundation stage providing shared styling, validation rules, domain models, and shell navigation widgets before data, state, and feature screens are added by team branches.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/widgets/`
- **Used by:** `test/` and upcoming feature modules (`data/`, `state/`, `screens/`).
