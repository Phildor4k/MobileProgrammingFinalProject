# HomeServe Uzbekistan

A cross-platform Flutter application for local household services and service-provider management in Uzbekistan (Tashkent districts). Household customers can browse local service categories (`Elektrik`, `Santexnik`, `Texnika Ta'miri`, `Dezinfeksiya`, `Qulf Ochish`, `Care`, `Remont`, `Bog'bonlik`), get AI-assisted problem diagnosis and fair UZS price estimates, check live CBU.uz exchange rates and Tashkent weather advisories, submit requests, and chat directly with masters. Solo masters and multi-service companies get a dedicated business workspace to toggle availability, filter orders, chat with clients, and track total profit.

## How to Run

1. Ensure Flutter 3.x (`flutter --version`) and Dart 3.x are installed.
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. (Optional) Pass a Gemini API key at build/run time, or enter it inside **Settings** in the app:
   ```bash
   flutter run --dart-define=GEMINI_API_KEY=YOUR_KEY
   ```
4. Run static analysis and tests:
   ```bash
   flutter analyze
   flutter test
   ```

## Tech Stack
- **Framework**: Flutter 3.x, Dart 3.x
- **State Management**: `flutter_riverpod` 3.x (`Notifier`, `AsyncNotifier`, `FutureProvider`)
- **Navigation**: `go_router` (36 distinct screens, parameterized routes with arguments)
- **Persistence**: `sqflite` (orders, providers, chat messages, reviews, notifications) + `shared_preferences` (user session, dark mode, favorites, Gemini API key)
- **REST APIs**: Central Bank of Uzbekistan (`cbu.uz`) exchange rates & Open-Meteo Tashkent weather forecast
- **AI Model**: Google Gemini Cloud AI (`gemini-2.5-flash`) with deterministic offline fallback

## Team Contributions (Team Flutter101)

| Member | Role | Screens / Features Coded |
| --- | --- | --- |
| **Baxriddinov Akbarxon** | Database, Persistence & REST API | Core Dart models (`lib/models/`), `SeedData`, SQLite (`LocalDatabaseService`), `PreferencesService`, `RestApiService` (CBU.uz & Open-Meteo), `AsyncStateView`, Riverpod service providers, and `services_test.dart` |
| **Abdujabborov Shaxriyor** | Team Lead, Auth, Theme & Customer Flow | Material 3 `AppTheme`, `SplashScreen`, `OnboardingScreen`, `RoleSelectionScreen`, `CustomerRegisterScreen`, `ProviderRegisterScreen`, `LoginScreen`, `CustomerHomeScreen`, Categories, Districts & Booking screens, `ProviderCard`, and `widget_test.dart` |
| **Ne'matov Ozodbek** | Orders, Chat & Gemini AI | `ChatMessage` & `ProviderReview` models, `OrderCard`, `StatusBadge`, `OrderDetailScreen`, `OrderChatScreen`, `QuickEstimateScreen`, `AiChatAssistantScreen`, `CurrencyConverterScreen`, `WeatherAlertsScreen`, `GeminiAiService`, and `models_test.dart` |
| **Musashayxov Muhammadsobir** | Business Workspace, Routing & State | `AppNotification` model, `GoRouter` (36 routes), `AppShell`, `BusinessHomeScreen`, `BusinessOrdersScreen`, `BusinessAnalyticsScreen`, `BusinessServicesManageScreen`, `BusinessScheduleScreen`, `BusinessReviewsScreen`, `app_state_providers.dart`, Profile/Settings screens, and `main.dart` |
