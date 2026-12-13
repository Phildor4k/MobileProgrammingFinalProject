# `lib/models/`

## Responsibility
Defines all strongly-typed, null-safe Dart data models and JSON/SQLite serialization helpers.

## Contents
- `app_user.dart` — `AppUser` model representing a signed-in customer or business owner.
- `service_provider.dart` — `ServiceProvider` model representing a solo master (Usta) or service company.
- `service_order.dart` — `ServiceOrder` model representing a household service request and its lifecycle status.
- `chat_message.dart` — `ChatMessage` model for order-scoped customer/provider messages.
- `service_category.dart` — `ServiceCategory` model for household service categories and local Uzbek titles.
- `review.dart` — `ProviderReview` model for customer ratings and feedback.
- `notification_item.dart` — `AppNotification` model for persisted order and chat alerts.
- `external_data.dart` — `CurrencyRate`, `TashkentWeather`, `DailyForecast`, and `AiDiagnosisResult` models for REST APIs and Gemini AI.

## Main Logic / Flow
Provides immutable value objects with `copyWith`, `toMap`, and `fromMap` / `fromCbuJson` methods for clean persistence and network parsing.

## Dependencies
- **Uses**: Dart standard library (`dart:convert`)
- **Used by**: `lib/data/`, `lib/state/`, `lib/ui/`, `test/`
