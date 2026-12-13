# `lib/ui/screens/`

## Responsibility
Implements all 36 distinct user-facing screens for Household Customers, Solo Masters / Companies, AI & REST API tools, and Profile/Settings.

## Contents
- `auth_screens.dart` — `SplashScreen`, `OnboardingScreen`, `RoleSelectionScreen`, `CustomerRegisterScreen`, `ProviderRegisterScreen`, `LoginScreen`.
- `customer_screens.dart` — `CustomerHomeScreen`, `CategoriesGridScreen`, `CategoryDetailScreen`, `ProviderListScreen`, `ProviderDetailScreen`, `CreateOrderScreen`, `SavedProvidersScreen`, `DistrictExploreScreen`, `DistrictDetailScreen`, `CustomerOrdersScreen`, `OrderReviewScreen`.
- `order_and_ai_screens.dart` — `OrderDetailScreen`, `OrderChatScreen`, `QuickEstimateScreen`, `AiChatAssistantScreen`, `CurrencyConverterScreen`, `WeatherAlertsScreen`.
- `business_screens.dart` — `BusinessHomeScreen`, `BusinessOrdersScreen`, `BusinessAnalyticsScreen`, `BusinessServicesManageScreen`, `BusinessScheduleScreen`, `BusinessReviewsScreen`.
- `profile_and_utility_screens.dart` — `UnifiedProfileScreen`, `EditProfileScreen`, `SettingsScreen`, `NotificationsScreen`, `HelpFaqScreen`, `AboutTeamScreen`, `EmergencyHotlinesScreen`.

## Main Logic / Flow
Each screen subscribes to Riverpod providers, uses `AsyncStateView` for async network/database states, validates forms with `GlobalKey<FormState>`, and navigates via `GoRouter`.

## Dependencies
- **Uses**: `lib/models/`, `lib/data/seed_data.dart`, `lib/state/`, `lib/ui/widgets/`, `go_router`, `flutter_riverpod`
- **Used by**: `lib/routing/app_router.dart`, `test/`