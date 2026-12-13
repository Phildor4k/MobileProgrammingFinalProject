import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/seed_data.dart';
import '../../models/service_provider.dart';
import '../../state/app_state_providers.dart';
import '../widgets/async_state_view.dart';
import '../widgets/order_card.dart';

ServiceProvider _resolveCurrentProvider(List<ServiceProvider> list, String? userId) {
  return list.firstWhere(
    (p) => p.id == userId,
    orElse: () => list.first,
  );
}

/// 24. BusinessHomeScreen: Online toggle, Total Profit card, and incoming requests with Accept/Chat.
class BusinessHomeScreen extends ConsumerWidget {
  const BusinessHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final providersAsync = ref.watch(providersDirectoryProvider);
    final ordersAsync = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Workspace'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Manage Services',
            onPressed: () => context.push('/business/services'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: AsyncStateView(
        value: providersAsync,
        onRetry: () => ref.read(providersDirectoryProvider.notifier).reload(),
        builder: (providers) {
          final currentProvider = _resolveCurrentProvider(providers, user?.id);

          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              // Online Toggle & Profit Card
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Card(
                      child: SwitchListTile(
                        title: Text(
                          currentProvider.brandName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          currentProvider.isOnline
                              ? 'Online — receiving Tashkent household requests'
                              : 'Offline — hidden from new requests',
                        ),
                        value: currentProvider.isOnline,
                        onChanged: (_) =>
                            ref.read(providersDirectoryProvider.notifier).toggleOnline(currentProvider.id),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Profit'),
                                const SizedBox(height: 4),
                                Text(
                                  formatUzs(currentProvider.totalProfit),
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                            FilledButton.tonal(
                              onPressed: () => context.go('/business/analytics'),
                              child: const Text('Analytics'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Quick Business Shortcuts
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.build_outlined, size: 18),
                      label: const Text('Services'),
                      onPressed: () => context.push('/business/services'),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.schedule, size: 18),
                      label: const Text('Schedule'),
                      onPressed: () => context.push('/business/schedule'),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.star_outline, size: 18),
                      label: const Text('Reviews'),
                      onPressed: () => context.push('/business/reviews'),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                child: Text('Incoming & Active Requests', style: Theme.of(context).textTheme.titleMedium),
              ),

              AsyncStateView(
                value: ordersAsync,
                onRetry: () => ref.read(ordersProvider.notifier).reload(),
                builder: (orders) {
                  final relevant = orders.where((o) => o.status != 'Finished').toList();
                  if (relevant.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('No pending or active requests right now.')),
                    );
                  }
                  return Column(
                    children: relevant.map((o) {
                      return OrderCard(
                        order: o,
                        onTap: () => context.push('/order/${o.id}'),
                        trailingAction: o.status == 'Pending'
                            ? FilledButton(
                                onPressed: () =>
                                    ref.read(ordersProvider.notifier).acceptOrder(o.id, currentProvider),
                                child: const Text('Accept'),
                              )
                            : TextButton.icon(
                                onPressed: () => context.push('/chat/${o.id}'),
                                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                                label: const Text('Chat'),
                              ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 25. BusinessOrdersScreen: Active/All toggle + service category DropdownButton + Complete & Close Order.
class BusinessOrdersScreen extends ConsumerStatefulWidget {
  const BusinessOrdersScreen({super.key});

  @override
  ConsumerState<BusinessOrdersScreen> createState() => _BusinessOrdersScreenState();
}

class _BusinessOrdersScreenState extends ConsumerState<BusinessOrdersScreen> {
  bool _activeOnly = true;
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersProvider);
    final categoryItems = ['All', ...SeedData.categories.map((c) => c.name)];

    return Scaffold(
      appBar: AppBar(title: const Text('Service Orders')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Active')),
                      ButtonSegment(value: false, label: Text('All')),
                    ],
                    selected: {_activeOnly},
                    onSelectionChanged: (v) => setState(() => _activeOnly = v.first),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _selectedCategory,
                  items: categoryItems
                      .map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedCategory = v);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncStateView(
              value: ordersAsync,
              onRetry: () => ref.read(ordersProvider.notifier).reload(),
              builder: (orders) {
                final filtered = orders.where((o) {
                  if (_activeOnly && o.status != 'Active') return false;
                  if (_selectedCategory != 'All' && o.serviceType != _selectedCategory) return false;
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No orders match the selected filter.'));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final o = filtered[i];
                    return OrderCard(
                      order: o,
                      onTap: () => context.push('/order/${o.id}'),
                      trailingAction: o.status == 'Active'
                          ? FilledButton.tonal(
                              onPressed: () => ref.read(ordersProvider.notifier).completeOrder(o.id),
                              child: const Text('Complete & Close'),
                            )
                          : TextButton(
                              onPressed: () => context.push('/chat/${o.id}'),
                              child: const Text('Chat'),
                            ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 26. BusinessAnalyticsScreen: Profit & completed jobs breakdown by service category.
class BusinessAnalyticsScreen extends ConsumerWidget {
  const BusinessAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);
    final providersAsync = ref.watch(providersDirectoryProvider);
    final user = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profit & Analytics')),
      body: AsyncStateView(
        value: ordersAsync,
        onRetry: () => ref.read(ordersProvider.notifier).reload(),
        builder: (orders) {
          final finished = orders.where((o) => o.status == 'Finished').toList();
          final active = orders.where((o) => o.status == 'Active').toList();
          final currentProvider = providersAsync.value != null && providersAsync.value!.isNotEmpty
              ? _resolveCurrentProvider(providersAsync.value!, user?.id)
              : null;

          final Map<String, double> byCategory = {};
          for (final o in finished) {
            byCategory[o.serviceType] = (byCategory[o.serviceType] ?? 0) + o.price;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Cumulative Profit'),
                      const SizedBox(height: 6),
                      Text(
                        formatUzs(currentProvider?.totalProfit ?? 0),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text('${finished.length} completed • ${active.length} active orders'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Revenue by Service Category', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (byCategory.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Complete an active order to see category revenue.'),
                  ),
                )
              else
                ...byCategory.entries.map((e) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.monetization_on_outlined),
                        title: Text(e.key),
                        trailing: Text(formatUzs(e.value), style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    )),
            ],
          );
        },
      ),
    );
  }
}

/// 27. BusinessServicesManageScreen: Toggle offered services & base pricing.
class BusinessServicesManageScreen extends ConsumerStatefulWidget {
  const BusinessServicesManageScreen({super.key});

  @override
  ConsumerState<BusinessServicesManageScreen> createState() => _BusinessServicesManageScreenState();
}

class _BusinessServicesManageScreenState extends ConsumerState<BusinessServicesManageScreen> {
  final _priceCtrl = TextEditingController();
  bool _initialized = false;
  late Set<String> _services;

  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final providersAsync = ref.watch(providersDirectoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Offered Services')),
      body: AsyncStateView(
        value: providersAsync,
        onRetry: () => ref.read(providersDirectoryProvider.notifier).reload(),
        builder: (providers) {
          final current = _resolveCurrentProvider(providers, user?.id);
          if (!_initialized) {
            _services = Set<String>.from(current.services);
            _priceCtrl.text = current.basePrice.round().toString();
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Base Callout Price (UZS)', suffixText: 'UZS'),
              ),
              const SizedBox(height: 16),
              Text('Active Categories', style: Theme.of(context).textTheme.titleMedium),
              ...SeedData.categories.map((cat) {
                return CheckboxListTile(
                  title: Text(cat.name),
                  subtitle: Text(cat.localName),
                  value: _services.contains(cat.name),
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        _services.add(cat.name);
                      } else {
                        _services.remove(cat.name);
                      }
                    });
                  },
                );
              }),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final price = double.tryParse(_priceCtrl.text.trim()) ?? current.basePrice;
                  await ref.read(providersDirectoryProvider.notifier).updateProviderDetails(
                        current.copyWith(services: _services.toList(), basePrice: price),
                      );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Services & pricing updated!')),
                    );
                    context.pop();
                  }
                },
                child: const Text('Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 28. BusinessScheduleScreen: Edit working hours and district coverage.
class BusinessScheduleScreen extends ConsumerStatefulWidget {
  const BusinessScheduleScreen({super.key});

  @override
  ConsumerState<BusinessScheduleScreen> createState() => _BusinessScheduleScreenState();
}

class _BusinessScheduleScreenState extends ConsumerState<BusinessScheduleScreen> {
  final _hoursCtrl = TextEditingController();
  String? _district;
  bool _initialized = false;

  @override
  void dispose() {
    _hoursCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final providersAsync = ref.watch(providersDirectoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Working Hours & District')),
      body: AsyncStateView(
        value: providersAsync,
        onRetry: () => ref.read(providersDirectoryProvider.notifier).reload(),
        builder: (providers) {
          final current = _resolveCurrentProvider(providers, user?.id);
          if (!_initialized) {
            _hoursCtrl.text = current.workingHours;
            _district = current.district;
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _hoursCtrl,
                decoration: const InputDecoration(
                  labelText: 'Working Hours',
                  hintText: 'e.g. 08:00 - 21:00 or 24/7',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _district,
                decoration: const InputDecoration(labelText: 'Primary District'),
                items: SeedData.tashkentDistricts
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) => setState(() => _district = v),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  await ref.read(providersDirectoryProvider.notifier).updateProviderDetails(
                        current.copyWith(
                          workingHours: _hoursCtrl.text.trim(),
                          district: _district ?? current.district,
                        ),
                      );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Schedule saved!')),
                    );
                    context.pop();
                  }
                },
                child: const Text('Save Schedule'),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 29. BusinessReviewsScreen: Displays customer ratings & reviews received.
class BusinessReviewsScreen extends ConsumerWidget {
  const BusinessReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(reviewsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Customer Reviews')),
      body: AsyncStateView(
        value: reviewsAsync,
        onRetry: () => ref.invalidate(reviewsProvider),
        builder: (reviews) => ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: reviews.length,
          itemBuilder: (context, i) {
            final r = reviews[i];
            return Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${r.rating}★')),
                title: Text('${r.authorName} • Order #${r.orderId}'),
                subtitle: Text(r.comment),
              ),
            );
          },
        ),
      ),
    );
  }
}