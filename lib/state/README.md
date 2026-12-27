# `lib/state/`

## Responsibility
Centralizes all application state management using `flutter_riverpod` 3.x (`Notifier`, `AsyncNotifier`, `FutureProvider`, `Provider`) with zero business logic in UI widgets.

## Contents
- `service_providers.dart` — Dependency injection providers for `PreferencesService`, `LocalDatabaseService`, `RestApiService`, and `GeminiAiService`.
- `app_state_providers.dart` — State notifiers and async providers for auth, settings, providers directory, orders, chat, reviews, notifications, currency rates, weather, and AI diagnosis.

## Main Logic / Flow
Widgets watch Riverpod providers and invoke notifier methods (`createOrder`, `acceptOrder`, `completeOrder`, `toggleOnline`, `runDiagnosis`), which persist changes to SQLite/SharedPreferences and refresh reactive state.

## Dependencies
- **Uses**: `lib/models/`, `lib/data/`, `flutter_riverpod`
- **Used by**: `lib/main.dart`, `lib/routing/`, `lib/ui/`, `test/`