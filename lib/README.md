# `lib/`

## Responsibility
Root Dart source directory for the HomeServe Uzbekistan Flutter application.

## Contents
- `main.dart` — Application entrypoint that initializes `PreferencesService`, configures `ProviderScope`, and mounts `HomeServeApp` with Material 3 theming and `GoRouter`.

## Main Logic / Flow
`main()` ensures Flutter bindings are initialized, loads `SharedPreferences` asynchronously, overrides `preferencesServiceProvider`, and runs `HomeServeApp`, which watches theme and router state via Riverpod.

## Dependencies
- **Uses**: `lib/data/`, `lib/routing/`, `lib/state/`, `lib/ui/`
- **Used by**: Flutter runner (`flutter run`) and `test/`