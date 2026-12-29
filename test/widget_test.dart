import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:homeserve_uzbekistan/data/preferences_service.dart';
import 'package:homeserve_uzbekistan/models/service_order.dart';
import 'package:homeserve_uzbekistan/state/service_providers.dart';
import 'package:homeserve_uzbekistan/ui/screens/auth_screens.dart';
import 'package:homeserve_uzbekistan/ui/screens/customer_screens.dart';
import 'package:homeserve_uzbekistan/ui/widgets/async_state_view.dart';
import 'package:homeserve_uzbekistan/ui/widgets/order_card.dart';

void main() {
  testWidgets('RoleSelectionScreen displays Customer and Master buttons', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RoleSelectionScreen()));
    expect(find.text('How will you use HomeServe?'), findsOneWidget);
    expect(find.text("I'm a Customer (Need Home Help)"), findsOneWidget);
    expect(find.text("I'm a Master / Company (Offer Services)"), findsOneWidget);
  });

  testWidgets('CustomerRegisterScreen shows validation errors on empty submit', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.create();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [preferencesServiceProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: CustomerRegisterScreen()),
      ),
    );

    await tester.tap(find.text('Continue as Customer'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your full name (min 2 chars)'), findsOneWidget);
    expect(find.text('Enter a valid phone number'), findsOneWidget);
  });

  testWidgets('CategoriesGridScreen filters categories by search query', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CategoriesGridScreen()));
    expect(find.text('Electricity Repair'), findsOneWidget);
    expect(find.text('Plumbing'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Plumb');
    await tester.pumpAndSettle();

    expect(find.text('Plumbing'), findsOneWidget);
    expect(find.text('Electricity Repair'), findsNothing);
  });

  testWidgets('AsyncStateView shows error with Retry button and triggers callback', (tester) async {
    bool retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AsyncStateView<List<String>>(
            value: AsyncError(Exception('Network down'), StackTrace.empty),
            onRetry: () => retried = true,
            builder: (_) => const SizedBox(),
          ),
        ),
      ),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });

  testWidgets('OrderCard renders service type, district, and formatted UZS price', (tester) async {
    final order = ServiceOrder(
      id: 'ord_test',
      serviceType: 'Legal Door Opening',
      clientName: 'Azizbek',
      district: 'Yakkasaroy',
      price: 200000,
      status: 'Active',
      createdAt: DateTime(2026, 12, 2),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OrderCard(order: order, onTap: () {}),
        ),
      ),
    );

    expect(find.text('Legal Door Opening'), findsOneWidget);
    expect(find.text('200 000 UZS'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
  });
}
