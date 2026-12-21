# `test/`

## Responsibility
Contains automated unit and widget tests verifying models, persistence, REST API & AI services, form validation, search filtering, and async UI states.

## Contents
- `models_test.dart` — Unit tests for `AppUser`, `ServiceProvider`, `ServiceOrder`, `ChatMessage`, and `CurrencyRate` serialization.
- `services_test.dart` — Unit tests for `PreferencesService`, `RestApiService` (mock HTTP), `GeminiAiService` fallback, and `formatUzs`.
- `widget_test.dart` — Widget tests for `RoleSelectionScreen`, `CustomerRegisterScreen` validation, `CategoriesGridScreen` search, `AsyncStateView` retry, and `OrderCard`.

## Main Logic / Flow
Tests run deterministically offline using `SharedPreferences.setMockInitialValues` and `MockClient` from `package:http/testing.dart`.

## Dependencies
- **Uses**: `lib/models/`, `lib/data/`, `lib/state/`, `lib/ui/`, `flutter_test`, `http/testing.dart`
- **Used by**: `flutter test`
