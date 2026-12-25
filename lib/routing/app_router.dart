import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../state/app_state_providers.dart';
import '../ui/screens/auth_screens.dart';
import '../ui/screens/business_screens.dart';
import '../ui/screens/customer_screens.dart';
import '../ui/screens/order_and_ai_screens.dart';
import '../ui/screens/profile_and_utility_screens.dart';
import '../ui/widgets/app_shell.dart';

/// Declarative GoRouter configuration with 36 distinct reachable screens
/// and parameterized routes passing arguments.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', name: 'splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', name: 'onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/role-select', name: 'roleSelect', builder: (_, _) => const RoleSelectionScreen()),
      GoRoute(path: '/register/customer', name: 'registerCustomer', builder: (_, _) => const CustomerRegisterScreen()),
      GoRoute(path: '/register/provider', name: 'registerProvider', builder: (_, _) => const ProviderRegisterScreen()),
      GoRoute(path: '/login', name: 'login', builder: (_, _) => const LoginScreen()),

      // Dual-mode Bottom Navigation Shell
      ShellRoute(
        builder: (context, state, child) {
          final loc = state.uri.path;
          final user = ref.watch(authProvider);
          final isBusiness = loc.startsWith('/business') || (loc == '/profile' && (user?.isBusiness ?? false));
          int index = 0;
          if (loc.startsWith('/customer/categories') || loc.startsWith('/business/orders')) {
            index = 1;
          } else if (loc.startsWith('/customer/orders') || loc.startsWith('/business/analytics')) {
            index = 2;
          } else if (loc == '/profile') {
            index = 3;
          }
          return AppShell(currentIndex: index, isBusiness: isBusiness, child: child);
        },
        routes: [
          GoRoute(path: '/customer/home', name: 'customerHome', builder: (_, _) => const CustomerHomeScreen()),
          GoRoute(path: '/customer/categories', name: 'categories', builder: (_, _) => const CategoriesGridScreen()),
          GoRoute(path: '/customer/orders', name: 'customerOrders', builder: (_, _) => const CustomerOrdersScreen()),
          GoRoute(path: '/business/home', name: 'businessHome', builder: (_, _) => const BusinessHomeScreen()),
          GoRoute(path: '/business/orders', name: 'businessOrders', builder: (_, _) => const BusinessOrdersScreen()),
          GoRoute(path: '/business/analytics', name: 'businessAnalytics', builder: (_, _) => const BusinessAnalyticsScreen()),
          GoRoute(path: '/profile', name: 'profile', builder: (_, _) => const UnifiedProfileScreen()),
        ],
      ),

      // Customer detail & parameterized routes
      GoRoute(
        path: '/customer/category/:categoryId',
        name: 'categoryDetail',
        builder: (_, state) => CategoryDetailScreen(categoryId: state.pathParameters['categoryId']!),
      ),
      GoRoute(path: '/customer/providers', name: 'providersList', builder: (_, _) => const ProviderListScreen()),
      GoRoute(
        path: '/customer/provider/:providerId',
        name: 'providerDetail',
        builder: (_, state) => ProviderDetailScreen(providerId: state.pathParameters['providerId']!),
      ),
      GoRoute(
        path: '/customer/create-order',
        name: 'createOrder',
        builder: (_, state) => CreateOrderScreen(initialCategory: state.extra as String?),
      ),
      GoRoute(path: '/customer/favorites', name: 'savedProviders', builder: (_, _) => const SavedProvidersScreen()),
      GoRoute(path: '/customer/districts', name: 'districts', builder: (_, _) => const DistrictExploreScreen()),
      GoRoute(
        path: '/customer/district/:districtName',
        name: 'districtDetail',
        builder: (_, state) => DistrictDetailScreen(districtName: state.pathParameters['districtName']!),
      ),
      GoRoute(
        path: '/customer/review/:orderId',
        name: 'orderReview',
        builder: (_, state) => OrderReviewScreen(orderId: state.pathParameters['orderId']!),
      ),

      // Order, Chat, AI & REST API Tools
      GoRoute(
        path: '/order/:orderId',
        name: 'orderDetail',
        builder: (_, state) => OrderDetailScreen(orderId: state.pathParameters['orderId']!),
      ),
      GoRoute(
        path: '/chat/:orderId',
        name: 'orderChat',
        builder: (_, state) => OrderChatScreen(orderId: state.pathParameters['orderId']!),
      ),
      GoRoute(path: '/customer/ai-estimate', name: 'aiEstimate', builder: (_, _) => const QuickEstimateScreen()),
      GoRoute(path: '/customer/ai-chat', name: 'aiChat', builder: (_, _) => const AiChatAssistantScreen()),
      GoRoute(path: '/tools/currency', name: 'currencyConverter', builder: (_, _) => const CurrencyConverterScreen()),
      GoRoute(path: '/tools/weather', name: 'weatherAlerts', builder: (_, _) => const WeatherAlertsScreen()),

      // Business management routes
      GoRoute(path: '/business/services', name: 'businessServices', builder: (_, _) => const BusinessServicesManageScreen()),
      GoRoute(path: '/business/schedule', name: 'businessSchedule', builder: (_, _) => const BusinessScheduleScreen()),
      GoRoute(path: '/business/reviews', name: 'businessReviews', builder: (_, _) => const BusinessReviewsScreen()),

      // Profile & utility routes
      GoRoute(path: '/profile/edit', name: 'editProfile', builder: (_, _) => const EditProfileScreen()),
      GoRoute(path: '/settings', name: 'settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/notifications', name: 'notifications', builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: '/help', name: 'helpFaq', builder: (_, _) => const HelpFaqScreen()),
      GoRoute(path: '/about', name: 'aboutTeam', builder: (_, _) => const AboutTeamScreen()),
      GoRoute(path: '/emergency', name: 'emergencyHotlines', builder: (_, _) => const EmergencyHotlinesScreen()),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Route Not Found')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No screen found for ${state.uri.path}'),
            const SizedBox(height: 12),
            FilledButton(onPressed: () => context.go('/'), child: const Text('Go Home')),
          ],
        ),
      ),
    ),
  );
});