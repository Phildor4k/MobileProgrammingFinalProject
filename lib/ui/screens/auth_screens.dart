clearimport 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/seed_data.dart';
import '../../models/app_user.dart';
import '../../models/service_provider.dart';
import '../../state/app_state_providers.dart';

/// 1. SplashScreen: checks persisted user & onboarding state and navigates accordingly.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirect());
  }

  Future<void> _redirect() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    final user = ref.read(authProvider);
    final onboardingDone = ref.read(settingsProvider).onboardingDone;
    if (user != null) {
      context.go(user.isBusiness ? '/business/home' : '/customer/home');
    } else if (!onboardingDone) {
      context.go('/onboarding');
    } else {
      context.go('/role-select');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.home_repair_service, size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'HomeServe Uzbekistan',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Trusted local masters & household services'),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

/// 2. OnboardingScreen: 3-page introduction to HomeServe Uzbekistan.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const _slides = [
    (
      icon: Icons.verified_user_outlined,
      title: 'Verified Local Masters (Usta)',
      body: 'Skip scattered Telegram groups. Browse trusted electricians, plumbers, and companies across Tashkent.',
    ),
    (
      icon: Icons.payments_outlined,
      title: 'Transparent UZS Pricing',
      body: 'See average rates, use our AI estimator, and agree on your price upfront before the visit.',
    ),
    (
      icon: Icons.chat_bubble_outline,
      title: 'Direct Order Chat & Tracking',
      body: 'Chat directly with your master, track active orders, and monitor business profit in real time.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(settingsProvider.notifier).completeOnboarding();
    if (mounted) context.go('/role-select');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(onPressed: _finish, child: const Text('Skip')),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, index) {
                final slide = _slides[index];
                return Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(slide.icon, size: 96, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 28),
                      Text(
                        slide.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        slide.body,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(
                    _slides.length,
                    (i) => Container(
                      margin: const EdgeInsets.only(right: 6),
                      width: _page == i ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _page == i
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: () {
                    if (_page < _slides.length - 1) {
                      _controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                    } else {
                      _finish();
                    }
                  },
                  child: Text(_page < _slides.length - 1 ? 'Next' : 'Get Started'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 3. RoleSelectionScreen: Welcome & role choice ("I'm a customer" vs "I'm a master / company").
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HomeServe Uzbekistan')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home_work_outlined, size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'How will you use HomeServe?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose your workspace to continue in Tashkent.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () => context.push('/register/customer'),
              icon: const Icon(Icons.person_search),
              label: const Text('I\'m a Customer (Need Home Help)'),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () => context.push('/register/provider'),
              icon: const Icon(Icons.handyman),
              label: const Text('I\'m a Master / Company (Offer Services)'),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => context.push('/login'),
              child: const Text('Already registered? Quick Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 4. CustomerRegisterScreen: Validated form for household customers.
class CustomerRegisterScreen extends ConsumerStatefulWidget {
  const CustomerRegisterScreen({super.key});

  @override
  ConsumerState<CustomerRegisterScreen> createState() => _CustomerRegisterScreenState();
}

class _CustomerRegisterScreenState extends ConsumerState<CustomerRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+998 ');
  String _district = SeedData.tashkentDistricts.first;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = AppUser(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      district: _district,
      isBusiness: false,
    );
    await ref.read(authProvider.notifier).registerOrLogin(user);
    if (mounted) context.go('/customer/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customer Registration')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name', hintText: 'e.g. Dilnoza Karimova'),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Enter your full name (min 2 chars)' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Uzbekistan Phone', hintText: '+998 90 123 45 67'),
              validator: (v) => (v == null || v.trim().length < 9) ? 'Enter a valid phone number' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _district,
              decoration: const InputDecoration(labelText: 'Tashkent District (Tuman)'),
              items: SeedData.tashkentDistricts
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _district = v);
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Continue as Customer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 5. ProviderRegisterScreen: Validated form + multi-service setup for Masters/Companies.
class ProviderRegisterScreen extends ConsumerStatefulWidget {
  const ProviderRegisterScreen({super.key});

  @override
  ConsumerState<ProviderRegisterScreen> createState() => _ProviderRegisterScreenState();
}

class _ProviderRegisterScreenState extends ConsumerState<ProviderRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brandCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+998 ');
  String _district = SeedData.tashkentDistricts.first;
  final Set<String> _selectedServices = {'Electricity Repair'};

  @override
  void dispose() {
    _brandCtrl.dispose();
    _descCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one service category')),
      );
      return;
    }

    final id = 'prov_${DateTime.now().millisecondsSinceEpoch}';
    final provider = ServiceProvider(
      id: id,
      brandName: _brandCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      services: _selectedServices.toList(),
      district: _district,
      phone: _phoneCtrl.text.trim(),
    );
    await ref.read(providersDirectoryProvider.notifier).registerProvider(provider);

    final user = AppUser(
      id: id,
      fullName: _brandCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      district: _district,
      isBusiness: true,
    );
    await ref.read(authProvider.notifier).registerOrLogin(user);
    if (mounted) context.go('/business/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Master / Company Setup')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _brandCtrl,
              decoration: const InputDecoration(labelText: 'Master or Company Name', hintText: 'e.g. Toshkent Usta Pro'),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Enter a brand or master name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Business Phone'),
              validator: (v) => (v == null || v.trim().length < 9) ? 'Enter a valid phone number' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Experience & Bio'),
              validator: (v) => (v == null || v.trim().length < 10) ? 'Add a short bio (min 10 chars)' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _district,
              decoration: const InputDecoration(labelText: 'Primary District'),
              items: SeedData.tashkentDistricts
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _district = v);
              },
            ),
            const SizedBox(height: 18),
            Text('Select Services Offered', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: SeedData.categories.map((cat) {
                final selected = _selectedServices.contains(cat.name);
                return FilterChip(
                  label: Text(cat.name),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedServices.add(cat.name);
                      } else {
                        _selectedServices.remove(cat.name);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Launch Business Workspace'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 6. LoginScreen: Quick demo sign-in for existing customer or provider accounts.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController(text: '+998 90 123 45 67');
  bool _isBusiness = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    final user = AppUser(
      id: _isBusiness ? 'prov_1' : 'user_demo',
      fullName: _isBusiness ? 'Toshkent Usta Pro' : 'Azizbek Rahimov',
      phone: _phoneCtrl.text.trim(),
      district: 'Yunusobod',
      isBusiness: _isBusiness,
    );
    await ref.read(authProvider.notifier).registerOrLogin(user);
    if (mounted) context.go(_isBusiness ? '/business/home' : '/customer/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quick Sign In')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              validator: (v) => (v == null || v.trim().length < 9) ? 'Enter a valid phone number' : null,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Sign in as Business / Master'),
              subtitle: const Text('Logs into Toshkent Usta Pro workspace'),
              value: _isBusiness,
              onChanged: (v) => setState(() => _isBusiness = v),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _signIn,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Sign In'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
