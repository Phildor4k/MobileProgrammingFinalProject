import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/seed_data.dart';
import '../../models/review.dart';
import '../../models/service_category.dart';
import '../../state/app_state_providers.dart';
import '../widgets/async_state_view.dart';
import '../widgets/order_card.dart';
import '../widgets/provider_card.dart';

IconData iconForCategory(String iconName) {
  switch (iconName) {
    case 'bolt':
      return Icons.bolt;
    case 'plumbing':
      return Icons.plumbing;
    case 'kitchen':
      return Icons.kitchen;
    case 'cleaning_services':
      return Icons.cleaning_services;
    case 'lock_open':
      return Icons.lock_open;
    case 'volunteer_activism':
      return Icons.volunteer_activism;
    case 'construction':
      return Icons.construction;
    case 'yard':
      return Icons.yard;
    default:
      return Icons.handyman;
  }
}

/// 7. CustomerHomeScreen: Dashboard with quick actions, weather/currency widgets, and featured masters.
class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final providersAsync = ref.watch(providersDirectoryProvider);
    final weatherAsync = ref.watch(tashkentWeatherProvider);
    final favorites = ref.watch(settingsProvider).favoriteProviderIds;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Salom, ${user?.fullName ?? 'Guest'}!'),
            Text(
              '${user?.district ?? 'Tashkent'} • Household Mode',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'AI Estimator',
            onPressed: () => context.push('/customer/ai-estimate'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // Quick Action Banner
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need an Usta right now?',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    const Text('Submit your district and offered price — local masters respond in minutes.'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => context.push('/customer/create-order'),
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('New Request'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.push('/customer/ai-estimate'),
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('AI Price Check'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Live Tashkent Weather & Maintenance Advisory (REST API)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: weatherAsync.when(
              loading: () => const Card(
                child: ListTile(
                  leading: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                  title: Text('Loading Tashkent weather advisory...'),
                ),
              ),
              error: (_, _) => Card(
                child: ListTile(
                  leading: const Icon(Icons.cloud_off),
                  title: const Text('Weather unavailable'),
                  trailing: TextButton(
                    onPressed: () => ref.invalidate(tashkentWeatherProvider),
                    child: const Text('Retry'),
                  ),
                ),
              ),
              data: (w) => Card(
                child: ListTile(
                  leading: const Icon(Icons.wb_sunny_outlined),
                  title: Text('Tashkent: ${w.temperatureC.toStringAsFixed(1)}°C • ${w.conditionLabel}'),
                  subtitle: Text(w.maintenanceTip, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/tools/weather'),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
          // Quick Tool Chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ActionChip(
                  avatar: const Icon(Icons.people_outline, size: 18),
                  label: const Text('All Masters'),
                  onPressed: () => context.push('/customer/providers'),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.location_city, size: 18),
                  label: const Text('Districts'),
                  onPressed: () => context.push('/customer/districts'),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.currency_exchange, size: 18),
                  label: const Text('UZS Rates'),
                  onPressed: () => context.push('/tools/currency'),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.favorite_outline, size: 18),
                  label: const Text('Saved'),
                  onPressed: () => context.push('/customer/favorites'),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Verified Masters & Companies', style: Theme.of(context).textTheme.titleMedium),
                TextButton(
                  onPressed: () => context.push('/customer/providers'),
                  child: const Text('See all'),
                ),
              ],
            ),
          ),

          AsyncStateView(
            value: providersAsync,
            onRetry: () => ref.read(providersDirectoryProvider.notifier).reload(),
            builder: (providers) => Column(
              children: providers
                  .take(4)
                  .map((p) => ProviderCard(
                        provider: p,
                        isFavorite: favorites.contains(p.id),
                        onToggleFavorite: () => ref.read(settingsProvider.notifier).toggleFavorite(p.id),
                        onTap: () => context.push('/customer/provider/${p.id}'),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// 8. CategoriesGridScreen: GridView.count + search TextEditingController.
class CategoriesGridScreen extends StatefulWidget {
  const CategoriesGridScreen({super.key});

  @override
  State<CategoriesGridScreen> createState() => _CategoriesGridScreenState();
}

class _CategoriesGridScreenState extends State<CategoriesGridScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = SeedData.categories.where((c) {
      final q = _query.toLowerCase();
      return c.name.toLowerCase().contains(q) || c.localName.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Service Categories')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search Elektrik, Santexnik, Remont...',
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No matching service categories found.'))
                : GridView.count(
                    crossAxisCount: 2,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.05,
                    children: filtered.map((cat) {
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => context.push('/customer/category/${cat.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(iconForCategory(cat.iconName), size: 36, color: Theme.of(context).colorScheme.primary),
                                const SizedBox(height: 10),
                                Text(
                                  cat.name,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  cat.localName,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '~${formatUzs(cat.avgPriceUzs)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

/// 9. CategoryDetailScreen: Route with categoryId argument showing info & matching masters.
class CategoryDetailScreen extends ConsumerWidget {
  final String categoryId;

  const CategoryDetailScreen({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ServiceCategory category = SeedData.categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => SeedData.categories.first,
    );
    final providersAsync = ref.watch(providersDirectoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(iconForCategory(category.iconName), size: 36, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(category.name, style: Theme.of(context).textTheme.titleLarge),
                              Text('${category.localName} • Avg ${formatUzs(category.avgPriceUzs)}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(category.description),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context.push('/customer/create-order', extra: category.name),
                        icon: const Icon(Icons.send),
                        label: Text('Request ${category.name}'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text('Available Masters', style: Theme.of(context).textTheme.titleMedium),
          ),
          AsyncStateView(
            value: providersAsync,
            onRetry: () => ref.read(providersDirectoryProvider.notifier).reload(),
            builder: (providers) {
              final matching = providers.where((p) => p.services.contains(category.name)).toList();
              if (matching.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No masters registered in this category yet.')),
                );
              }
              return Column(
                children: matching
                    .map((p) => ProviderCard(
                          provider: p,
                          onTap: () => context.push('/customer/provider/${p.id}'),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// 10. ProviderListScreen: Search & filter all registered masters and companies.
class ProviderListScreen extends ConsumerStatefulWidget {
  const ProviderListScreen({super.key});

  @override
  ConsumerState<ProviderListScreen> createState() => _ProviderListScreenState();
}

class _ProviderListScreenState extends ConsumerState<ProviderListScreen> {
  String _search = '';
  bool _onlineOnly = false;

  @override
  Widget build(BuildContext context) {
    final providersAsync = ref.watch(providersDirectoryProvider);
    final favorites = ref.watch(settingsProvider).favoriteProviderIds;

    return Scaffold(
      appBar: AppBar(title: const Text('Masters & Companies')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name, service, or district...',
              ),
              onChanged: (v) => setState(() => _search = v.toLowerCase()),
            ),
          ),
          SwitchListTile(
            title: const Text('Online & available now only'),
            value: _onlineOnly,
            onChanged: (v) => setState(() => _onlineOnly = v),
          ),
          Expanded(
            child: AsyncStateView(
              value: providersAsync,
              onRetry: () => ref.read(providersDirectoryProvider.notifier).reload(),
              builder: (providers) {
                final filtered = providers.where((p) {
                  if (_onlineOnly && !p.isOnline) return false;
                  if (_search.isEmpty) return true;
                  return p.brandName.toLowerCase().contains(_search) ||
                      p.district.toLowerCase().contains(_search) ||
                      p.services.any((s) => s.toLowerCase().contains(_search));
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No masters match your filter.'));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final p = filtered[index];
                    return ProviderCard(
                      provider: p,
                      isFavorite: favorites.contains(p.id),
                      onToggleFavorite: () => ref.read(settingsProvider.notifier).toggleFavorite(p.id),
                      onTap: () => context.push('/customer/provider/${p.id}'),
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

/// 11. ProviderDetailScreen: Route with providerId argument showing full bio, reviews, and direct booking.
class ProviderDetailScreen extends ConsumerWidget {
  final String providerId;

  const ProviderDetailScreen({super.key, required this.providerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providersAsync = ref.watch(providersDirectoryProvider);
    final reviewsAsync = ref.watch(reviewsProvider);
    final favorites = ref.watch(settingsProvider).favoriteProviderIds;

    return Scaffold(
      appBar: AppBar(title: const Text('Master Profile')),
      body: AsyncStateView(
        value: providersAsync,
        onRetry: () => ref.read(providersDirectoryProvider.notifier).reload(),
        builder: (providers) {
          final provider = providers.firstWhere(
            (p) => p.id == providerId,
            orElse: () => providers.first,
          );
          final isFav = favorites.contains(provider.id);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            child: Text(provider.brandName[0], style: const TextStyle(fontSize: 22)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(provider.brandName, style: Theme.of(context).textTheme.titleLarge),
                                Text('${provider.district} • ★ ${provider.rating} (${provider.reviewCount} reviews)'),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : null),
                            onPressed: () => ref.read(settingsProvider.notifier).toggleFavorite(provider.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(provider.description),
                      const SizedBox(height: 12),
                      Text('Working Hours: ${provider.workingHours}'),
                      Text('Phone: ${provider.phone}'),
                      Text('Starting Price: ${formatUzs(provider.basePrice)}'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        children: provider.services.map((s) => Chip(label: Text(s))).toList(),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => context.push(
                            '/customer/create-order',
                            extra: provider.services.isNotEmpty ? provider.services.first : null,
                          ),
                          icon: const Icon(Icons.calendar_today),
                          label: const Text('Book This Master'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Customer Reviews', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              reviewsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Failed to load reviews: $e'),
                data: (reviews) {
                  final list = reviews.where((r) => r.providerId == provider.id).toList();
                  if (list.isEmpty) return const Text('No reviews yet.');
                  return Column(
                    children: list
                        .map((r) => Card(
                              child: ListTile(
                                leading: const Icon(Icons.star, color: Colors.amber),
                                title: Text('${r.authorName} • ${r.rating}/5'),
                                subtitle: Text(r.comment),
                              ),
                            ))
                        .toList(),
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

/// 12. CreateOrderScreen: Validated service request submission form.
class CreateOrderScreen extends ConsumerStatefulWidget {
  final String? initialCategory;

  const CreateOrderScreen({super.key, this.initialCategory});

  @override
  ConsumerState<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends ConsumerState<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedCategory;
  late String _selectedDistrict;
  String _urgency = 'Standard';
  final _priceCtrl = TextEditingController(text: '160000');
  final _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? SeedData.categories.first.name;
    final user = ref.read(authProvider);
    _selectedDistrict = user?.district ?? SeedData.tashkentDistricts.first;
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authProvider);
    final order = await ref.read(ordersProvider.notifier).createOrder(
          serviceType: _selectedCategory,
          clientName: user?.fullName ?? 'Guest Resident',
          clientPhone: user?.phone ?? '+998 90 000 00 00',
          district: _selectedDistrict,
          price: double.parse(_priceCtrl.text.trim()),
          description: _descCtrl.text.trim(),
          urgency: _urgency,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service request submitted!')),
      );
      context.go('/order/${order.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Service Request')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Service Category'),
              items: SeedData.categories
                  .map((c) => DropdownMenuItem(value: c.name, child: Text('${c.name} (${c.localName})')))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedCategory = v);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedDistrict,
              decoration: const InputDecoration(labelText: 'Tashkent District'),
              items: SeedData.tashkentDistricts
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedDistrict = v);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _urgency,
              decoration: const InputDecoration(labelText: 'Urgency'),
              items: const ['Standard', 'Urgent', 'Emergency']
                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _urgency = v);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Offered Price (UZS)', suffixText: 'UZS'),
              validator: (v) {
                final parsed = double.tryParse((v ?? '').trim());
                if (parsed == null || parsed < 30000) {
                  return 'Enter a fair price (minimum 30,000 UZS)';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Problem Description',
                hintText: 'Describe the issue, floor/apartment, or preferred time...',
              ),
              validator: (v) => (v == null || v.trim().length < 8) ? 'Please describe the issue (min 8 chars)' : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_circle_outline),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Post Request to Local Masters'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 13. SavedProvidersScreen: Shows favorited masters persisted in SharedPreferences.
class SavedProvidersScreen extends ConsumerWidget {
  const SavedProvidersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providersAsync = ref.watch(providersDirectoryProvider);
    final favorites = ref.watch(settingsProvider).favoriteProviderIds;

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Masters')),
      body: AsyncStateView(
        value: providersAsync,
        onRetry: () => ref.read(providersDirectoryProvider.notifier).reload(),
        builder: (providers) {
          final saved = providers.where((p) => favorites.contains(p.id)).toList();
          if (saved.isEmpty) {
            return const Center(child: Text('Tap the heart icon on any master to save them here.'));
          }
          return ListView.builder(
            itemCount: saved.length,
            itemBuilder: (context, i) => ProviderCard(
              provider: saved[i],
              isFavorite: true,
              onToggleFavorite: () => ref.read(settingsProvider.notifier).toggleFavorite(saved[i].id),
              onTap: () => context.push('/customer/provider/${saved[i].id}'),
            ),
          );
        },
      ),
    );
  }
}

/// 14. DistrictExploreScreen: Lists all 12 Tashkent districts.
class DistrictExploreScreen extends StatelessWidget {
  const DistrictExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tashkent Districts (Tumanlar)')),
      body: ListView.separated(
        itemCount: SeedData.tashkentDistricts.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final district = SeedData.tashkentDistricts[index];
          return ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(district),
            subtitle: const Text('View local masters & active requests'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/customer/district/$district'),
          );
        },
      ),
    );
  }
}

/// 15. DistrictDetailScreen: Route with districtName argument.
class DistrictDetailScreen extends ConsumerWidget {
  final String districtName;

  const DistrictDetailScreen({super.key, required this.districtName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providersAsync = ref.watch(providersDirectoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text('$districtName District')),
      body: AsyncStateView(
        value: providersAsync,
        onRetry: () => ref.read(providersDirectoryProvider.notifier).reload(),
        builder: (providers) {
          final local = providers.where((p) => p.district == districtName).toList();
          if (local.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('No masters based directly in $districtName yet.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.push('/customer/create-order'),
                    child: const Text('Post Request Anyway'),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: local.length,
            itemBuilder: (context, i) => ProviderCard(
              provider: local[i],
              onTap: () => context.push('/customer/provider/${local[i].id}'),
            ),
          );
        },
      ),
    );
  }
}

/// 16. CustomerOrdersScreen: Active vs Finished orders with category filter.
class CustomerOrdersScreen extends ConsumerStatefulWidget {
  const CustomerOrdersScreen({super.key});

  @override
  ConsumerState<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends ConsumerState<CustomerOrdersScreen> {
  bool _activeOnly = true;

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Service Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/customer/create-order'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Active & Pending')),
                ButtonSegment(value: false, label: Text('All History')),
              ],
              selected: {_activeOnly},
              onSelectionChanged: (v) => setState(() => _activeOnly = v.first),
            ),
          ),
          Expanded(
            child: AsyncStateView(
              value: ordersAsync,
              onRetry: () => ref.read(ordersProvider.notifier).reload(),
              builder: (orders) {
                final filtered = _activeOnly ? orders.where((o) => o.status != 'Finished').toList() : orders;
                if (filtered.isEmpty) {
                  return const Center(child: Text('No orders in this view.'));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final o = filtered[i];
                    return OrderCard(
                      order: o,
                      onTap: () => context.push('/order/${o.id}'),
                      trailingAction: TextButton.icon(
                        onPressed: () => context.push('/chat/${o.id}'),
                        icon: const Icon(Icons.chat_bubble_outline, size: 18),
                        label: const Text('Chat'),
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

/// 17. OrderReviewScreen: Route with orderId argument for rating completed service.
class OrderReviewScreen extends ConsumerStatefulWidget {
  final String orderId;

  const OrderReviewScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderReviewScreen> createState() => _OrderReviewScreenState();
}

class _OrderReviewScreenState extends ConsumerState<OrderReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentCtrl = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final orders = ref.read(ordersProvider).value ?? [];
    final order = orders.firstWhere((o) => o.id == widget.orderId, orElse: () => orders.first);
    final user = ref.read(authProvider);

    await ref.read(reviewsProvider.notifier).addReview(
          ProviderReview(
            id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
            providerId: order.providerId.isEmpty ? 'prov_1' : order.providerId,
            orderId: order.id,
            authorName: user?.fullName ?? order.clientName,
            rating: _rating,
            comment: _commentCtrl.text.trim(),
            createdAt: DateTime.now(),
          ),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thank you for your review!')));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rate Service')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('How was the master\'s work?', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final star = i + 1;
                return IconButton(
                  icon: Icon(star <= _rating ? Icons.star : Icons.star_border, color: Colors.amber, size: 36),
                  onPressed: () => setState(() => _rating = star),
                );
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _commentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Your Review', hintText: 'Punctuality, quality, pricing...'),
              validator: (v) => (v == null || v.trim().length < 5) ? 'Please write a brief review' : null,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _submit, child: const Text('Submit Review')),
          ],
        ),
      ),
    );
  }
}
