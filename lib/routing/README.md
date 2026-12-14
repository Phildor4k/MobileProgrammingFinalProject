# `lib/routing/`

## Responsibility
Defines the declarative `GoRouter` navigation graph, named routes, parameterized paths, and dual-mode `ShellRoute`.

## Contents
- `app_router.dart` — `appRouterProvider` mapping 36 distinct routes including argument-passing routes (`/customer/category/:categoryId`, `/customer/provider/:providerId`, `/customer/district/:districtName`, `/order/:orderId`, `/chat/:orderId`, `/customer/review/:orderId`).

## Main Logic / Flow
Routes start at `/` (`SplashScreen`), redirect based on persisted auth/onboarding state, and wrap main tabs inside `AppShell` while pushing detail/tool screens onto the root navigator.

## Dependencies
- **Uses**: `lib/state/`, `lib/ui/screens/`, `lib/ui/widgets/`, `go_router`, `flutter_riverpod`
- **Used by**: `lib/main.dart`