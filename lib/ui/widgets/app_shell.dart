import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../state/app_state_providers.dart';

/// Shared navigation shell with BottomNavigationBar for Customer and Business modes.
class AppShell extends ConsumerWidget {
  final Widget child;
  final int currentIndex;
  final bool isBusiness;

  const AppShell({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.isBusiness,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(notificationsProvider).maybeWhen(
          data: (list) => list.where((n) => !n.isRead).length,
          orElse: () => 0,
        );

    return Scaffold(
      body: child,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.home_repair_service, size: 36, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    'HomeServe Uzbekistan',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(isBusiness ? 'Master / Company Mode' : 'Household Customer Mode'),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome),
              title: const Text('AI Problem Estimator'),
              onTap: () {
                Navigator.pop(context);
                context.push('/customer/ai-estimate');
              },
            ),
            ListTile(
              leading: const Icon(Icons.smart_toy_outlined),
              title: const Text('AI Repair Assistant'),
              onTap: () {
                Navigator.pop(context);
                context.push('/customer/ai-chat');
              },
            ),
            ListTile(
              leading: const Icon(Icons.currency_exchange),
              title: const Text('CBU.uz Currency Rates'),
              onTap: () {
                Navigator.pop(context);
                context.push('/tools/currency');
              },
            ),
            ListTile(
              leading: const Icon(Icons.wb_sunny_outlined),
              title: const Text('Tashkent Weather & Tips'),
              onTap: () {
                Navigator.pop(context);
                context.push('/tools/weather');
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_city),
              title: const Text('Tashkent Districts'),
              onTap: () {
                Navigator.pop(context);
                context.push('/customer/districts');
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite_outline),
              title: const Text('Saved Masters'),
              onTap: () {
                Navigator.pop(context);
                context.push('/customer/favorites');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Notifications'),
              trailing: unreadCount > 0 ? Badge(label: Text('$unreadCount')) : null,
              onTap: () {
                Navigator.pop(context);
                context.push('/notifications');
              },
            ),
            ListTile(
              leading: const Icon(Icons.emergency_outlined, color: Colors.red),
              title: const Text('Emergency Hotlines (101–1050)'),
              onTap: () {
                Navigator.pop(context);
                context.push('/emergency');
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings & Gemini Key'),
              onTap: () {
                Navigator.pop(context);
                context.push('/settings');
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & FAQ'),
              onTap: () {
                Navigator.pop(context);
                context.push('/help');
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About Team Flutter101'),
              onTap: () {
                Navigator.pop(context);
                context.push('/about');
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          if (isBusiness) {
            switch (index) {
              case 0:
                context.go('/business/home');
              case 1:
                context.go('/business/orders');
              case 2:
                context.go('/business/analytics');
              case 3:
                context.go('/profile');
            }
          } else {
            switch (index) {
              case 0:
                context.go('/customer/home');
              case 1:
                context.go('/customer/categories');
              case 2:
                context.go('/customer/orders');
              case 3:
                context.go('/profile');
            }
          }
        },
        destinations: isBusiness
            ? const [
                NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Workspace'),
                NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'Orders'),
                NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Profit'),
                NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
              ]
            : const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Categories'),
                NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
                NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
              ],
      ),
    );
  }
}