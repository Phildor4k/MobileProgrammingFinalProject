import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/seed_data.dart';
import '../../state/app_state_providers.dart';
import '../../state/service_providers.dart';
import '../widgets/async_state_view.dart';

/// 30. UnifiedProfileScreen: ListView, ListTile, CircleAvatar, Divider, Log out.
class UnifiedProfileScreen extends ConsumerWidget {
  const UnifiedProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  child: Text(
                    (user?.fullName.isNotEmpty == true) ? user!.fullName[0].toUpperCase() : 'H',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'Guest User',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text('${user?.phone ?? '+998'} • ${user?.district ?? 'Tashkent'}'),
                      Text(
                        user?.isBusiness == true ? 'Master / Company Account' : 'Household Customer',
                        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit Profile & District'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/profile/edit'),
          ),
          if (user?.isBusiness == true) ...[
            ListTile(
              leading: const Icon(Icons.build_outlined),
              title: const Text('Service Price & Categories'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/business/services'),
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Working Hours'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/business/schedule'),
            ),
          ],
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notifications'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/notifications'),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('App Settings & Gemini AI Key'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings'),
          ),
          ListTile(
            leading: const Icon(Icons.emergency_outlined, color: Colors.red),
            title: const Text('Emergency Hotlines'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/emergency'),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & FAQ'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/help'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About Team Flutter101'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/about'),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
            title: Text('Log Out', style: TextStyle(color: Theme.of(context).colorScheme.error)),
            onTap: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/role-select');
            },
          ),
        ],
      ),
    );
  }
}

/// 31. EditProfileScreen: Validated form to update name, phone, and Tashkent district.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late String _district;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider);
    _nameCtrl = TextEditingController(text: user?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '+998 ');
    _district = user?.district ?? SeedData.tashkentDistricts.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Enter a valid name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              validator: (v) => (v == null || v.trim().length < 9) ? 'Enter a valid phone' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _district,
              decoration: const InputDecoration(labelText: 'Tashkent District'),
              items: SeedData.tashkentDistricts
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _district = v);
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                await ref.read(authProvider.notifier).updateProfile(
                      fullName: _nameCtrl.text.trim(),
                      phone: _phoneCtrl.text.trim(),
                      district: _district,
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated!')),
                  );
                  context.pop();
                }
              },
              child: const Text('Save Profile'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 32. SettingsScreen: Dark mode toggle, Gemini API key configuration, and local DB reset.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _geminiCtrl;

  @override
  void initState() {
    super.initState();
    _geminiCtrl = TextEditingController(text: ref.read(settingsProvider).geminiApiKey);
  }

  @override
  void dispose() {
    _geminiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark Theme'),
            subtitle: const Text('Persisted across app restarts'),
            value: settings.isDarkMode,
            onChanged: (_) => ref.read(settingsProvider.notifier).toggleDarkMode(),
          ),
          const Divider(height: 24),
          Text('Gemini Cloud AI Configuration', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _geminiCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Gemini API Key (Optional)',
              hintText: 'AIza...',
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.tonal(
            onPressed: () async {
              await ref.read(settingsProvider.notifier).saveGeminiApiKey(_geminiCtrl.text);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gemini API key saved!')),
                );
              }
            },
            child: const Text('Save API Key'),
          ),
          const Divider(height: 32),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(localDatabaseServiceProvider).resetAllData();
              await ref.read(ordersProvider.notifier).reload();
              await ref.read(providersDirectoryProvider.notifier).reload();
              ref.invalidate(notificationsProvider);
              ref.invalidate(reviewsProvider);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Local SQLite data reset to initial demo state.')),
                );
              }
            },
            icon: const Icon(Icons.restore),
            label: const Text('Reset Demo Database'),
          ),
        ],
      ),
    );
  }
}

/// 33. NotificationsScreen: Persisted order & chat notifications.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => ref.read(notificationsProvider.notifier).markAllRead(),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: AsyncStateView(
        value: notifAsync,
        onRetry: () => ref.invalidate(notificationsProvider),
        builder: (items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, i) {
            final n = items[i];
            return ListTile(
              leading: Icon(
                n.type == 'chat' ? Icons.chat_bubble_outline : Icons.assignment_outlined,
                color: n.isRead ? Colors.grey : Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                n.title,
                style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold),
              ),
              subtitle: Text(n.body),
              onTap: () => context.push(n.routePath),
            );
          },
        ),
      ),
    );
  }
}

/// 34. HelpFaqScreen: Searchable FAQ about HomeServe Uzbekistan.
class HelpFaqScreen extends StatefulWidget {
  const HelpFaqScreen({super.key});

  @override
  State<HelpFaqScreen> createState() => _HelpFaqScreenState();
}

class _HelpFaqScreenState extends State<HelpFaqScreen> {
  String _query = '';

  static const _faqs = [
    (
      q: 'How are masters (Usta) verified?',
      a: 'Providers register with their business name, Tashkent district, and phone number. Legal Door Opening requires ID verification on arrival.',
    ),
    (
      q: 'How does pricing work?',
      a: 'Customers propose an upfront UZS price or check fair estimates using our Gemini AI estimator and CBU.uz currency tool.',
    ),
    (
      q: 'Do my orders survive an app restart?',
      a: 'Yes! Orders, chat messages, reviews, and providers are stored in SQLite, while your session and settings are stored in SharedPreferences.',
    ),
    (
      q: 'How does Total Profit update?',
      a: 'When a master taps Complete & Close Order on an active job, the order moves to Finished and its price is added to Total Profit.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _faqs
        .where((f) => f.q.toLowerCase().contains(_query) || f.a.toLowerCase().contains(_query))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Help & FAQ')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search FAQ...'),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: ListView(
              children: filtered
                  .map((f) => ExpansionTile(
                        title: Text(f.q, style: const TextStyle(fontWeight: FontWeight.w600)),
                        children: [Padding(padding: const EdgeInsets.all(16), child: Text(f.a))],
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// 35. AboutTeamScreen: Team Flutter101 details & architecture overview.
class AboutTeamScreen extends StatelessWidget {
  const AboutTeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About HomeServe Uzbekistan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text('HomeServe Uzbekistan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          Text('Team Flutter101 • Mobile Programming Final Project'),
          Divider(height: 28),
          ListTile(
            leading: Icon(Icons.person),
            title: Text('Abdujabborov Shaxriyor (Team Lead)'),
            subtitle: Text('Problem research, architecture & customer flow'),
          ),
          ListTile(
            leading: Icon(Icons.layers),
            title: Text('Tech Stack'),
            subtitle: Text('Flutter 3.x, Dart 3.x, Riverpod 3.x, GoRouter, SQLite, SharedPreferences, CBU.uz & Open-Meteo REST APIs, Gemini AI'),
          ),
        ],
      ),
    );
  }
}

/// 36. EmergencyHotlinesScreen: Uzbekistan emergency numbers & quick dispatch.
class EmergencyHotlinesScreen extends StatelessWidget {
  const EmergencyHotlinesScreen({super.key});

  static const _numbers = [
    (code: '101', title: 'Fire & Rescue (Yong\'in xavfsizligi)', desc: 'Immediate fire or smoke emergency'),
    (code: '102', title: 'Police (Ichki ishlar)', desc: 'Security or unlawful entry emergencies'),
    (code: '103', title: 'Ambulance (Tez yordam)', desc: 'Medical emergencies'),
    (code: '104', title: 'Gas Emergency (Gaz xizmati)', desc: 'Gas leak or heating boiler smell'),
    (code: '1050', title: 'Tashkent Rescue Service (FVV)', desc: 'Structural, elevator, or flood rescue'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Uzbekistan Emergency Hotlines')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._numbers.map((item) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.red.shade100,
                    child: Text(item.code, style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(item.title),
                  subtitle: Text(item.desc),
                ),
              )),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.push('/customer/create-order'),
            icon: const Icon(Icons.handyman),
            label: const Text('Non-life-threatening? Request an Urgent Usta'),
          ),
        ],
      ),
    );
  }
}
