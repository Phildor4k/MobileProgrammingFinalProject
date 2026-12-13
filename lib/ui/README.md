# `lib/ui/`

## Responsibility
Contains all presentation-layer code: Material 3 theming, reusable UI widgets, and 36 application screens.

## Contents
- `theme/` — Light and dark `ThemeData` definitions.
- `widgets/` — Reusable UI components (`AppShell`, `AsyncStateView`, `OrderCard`, `ProviderCard`, `StatusBadge`).
- `screens/` — All 36 distinct screens grouped by domain (auth, customer, order/AI/tools, business, profile/utility).

## Main Logic / Flow
Widgets remain purely declarative, reading reactive state from `lib/state/` and delegating user actions back to Riverpod notifiers and `GoRouter`.

## Dependencies
- **Uses**: `lib/models/`, `lib/data/seed_data.dart`, `lib/state/`, `go_router`, `flutter_riverpod`
- **Used by**: `lib/main.dart`, `lib/routing/`, `test/`