# `lib/data/`

## Responsibility
Handles all local persistence (SQLite and SharedPreferences), seed data, public REST API calls, and Gemini Cloud AI integration.

## Contents
- `seed_data.dart` — Static Tashkent districts, 8 service categories, and initial demo providers, orders, messages, reviews, and notifications.
- `preferences_service.dart` — `SharedPreferences` wrapper for user session, onboarding flag, dark mode, favorites, and Gemini API key.
- `local_database_service.dart` — `sqflite` database schema, seeding, and CRUD operations for providers, orders, messages, reviews, and notifications.
- `rest_api_service.dart` — HTTP client for CBU.uz currency exchange rates and Open-Meteo Tashkent weather forecasts.
- `gemini_ai_service.dart` — Google Gemini `gemini-2.5-flash` REST client for problem diagnosis and repair chat with offline fallback.

## Main Logic / Flow
Exposes clean async methods that return typed models from `lib/models/` and throw descriptive exceptions on HTTP/network failures so the UI can render Retry states.

## Dependencies
- **Uses**: `lib/models/`, `sqflite`, `shared_preferences`, `http`, `path`
- **Used by**: `lib/state/`, `test/`
