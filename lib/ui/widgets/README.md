# `lib/ui/widgets/`

## Responsibility
Houses reusable UI components shared across multiple screens to avoid widget duplication.

## Contents
- `app_shell.dart` — `AppShell` providing the dual-mode `NavigationBar` and navigation `Drawer`.
- `async_state_view.dart` — `AsyncStateView` rendering loading, error (with Retry), empty, and data states for `AsyncValue`.
- `order_card.dart` — `OrderCard` and `formatUzs` helper for displaying service orders.
- `provider_card.dart` — `ProviderCard` for displaying masters/companies with favorite toggle and online badge.
- `status_badge.dart` — `StatusBadge` pill for order and availability statuses.

## Main Logic / Flow
Components accept typed models or `AsyncValue`s and callbacks, keeping presentation decoupled from state mutations.

## Dependencies
- **Uses**: `lib/models/`, `lib/state/`, `go_router`, `flutter_riverpod`
- **Used by**: `lib/routing/`, `lib/ui/screens/`, `test/`