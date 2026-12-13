import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/seed_data.dart';
import '../../models/chat_message.dart';
import '../../state/app_state_providers.dart';
import '../../state/service_providers.dart';
import '../widgets/async_state_view.dart';
import '../widgets/order_card.dart';
import '../widgets/status_badge.dart';

/// 18. OrderDetailScreen: Route with orderId argument showing full details & actions.
class OrderDetailScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);
    final user = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: Text('Order #$orderId')),
      body: AsyncStateView(
        value: ordersAsync,
        onRetry: () => ref.read(ordersProvider.notifier).reload(),
        builder: (orders) {
          final order = orders.firstWhere(
            (o) => o.id == orderId,
            orElse: () => orders.first,
          );
          final isBusiness = user?.isBusiness ?? false;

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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(order.serviceType, style: Theme.of(context).textTheme.titleLarge),
                          ),
                          StatusBadge(label: order.status),
                        ],
                      ),
                      const Divider(height: 24),
                      _detailRow('Client', order.clientName),
                      _detailRow('Phone', order.clientPhone),
                      _detailRow('District', order.district),
                      _detailRow('Master / Company', order.providerName),
                      _detailRow('Urgency', order.urgency),
                      _detailRow('Agreed Price', formatUzs(order.price)),
                      const SizedBox(height: 10),
                      Text('Description', style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(order.description.isEmpty ? 'No extra notes provided.' : order.description),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.push('/chat/${order.id}'),
                icon: const Icon(Icons.chat),
                label: const Text('Open Order Chat'),
              ),
              const SizedBox(height: 10),
              if (isBusiness && order.status == 'Active')
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(ordersProvider.notifier).completeOrder(order.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Order completed & profit updated!')),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Complete & Close Order'),
                ),
              if (!isBusiness && order.status == 'Finished')
                OutlinedButton.icon(
                  onPressed: () => context.push('/customer/review/${order.id}'),
                  icon: const Icon(Icons.star_outline),
                  label: const Text('Leave a Review'),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }
}

/// 19. OrderChatScreen: Route with orderId argument for direct customer-master messaging.
class OrderChatScreen extends ConsumerStatefulWidget {
  final String orderId;

  const OrderChatScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderChatScreen> createState() => _OrderChatScreenState();
}

class _OrderChatScreenState extends ConsumerState<OrderChatScreen> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    final user = ref.read(authProvider);
    final msg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      orderId: widget.orderId,
      senderName: user?.fullName ?? 'Resident',
      isProvider: user?.isBusiness ?? false,
      text: text,
      timestamp: DateTime.now(),
    );
    _msgCtrl.clear();
    await ref.read(localDatabaseServiceProvider).insertMessage(msg);
    ref.invalidate(orderChatProvider(widget.orderId));
  }

  @override
  Widget build(BuildContext context) {
    final chatAsync = ref.watch(orderChatProvider(widget.orderId));
    final currentUserIsProvider = ref.watch(authProvider)?.isBusiness ?? false;

    return Scaffold(
      appBar: AppBar(title: Text('Order Chat • #${widget.orderId}')),
      body: Column(
        children: [
          Expanded(
            child: AsyncStateView(
              value: chatAsync,
              emptyTitle: 'No messages yet',
              emptySubtitle: 'Send a message to coordinate arrival time and details.',
              emptyIcon: Icons.chat_bubble_outline,
              onRetry: () => ref.invalidate(orderChatProvider(widget.orderId)),
              builder: (messages) => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, i) {
                  final m = messages[i];
                  final isMe = m.isProvider == currentUserIsProvider;
                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: const BoxConstraints(maxWidth: 280),
                      decoration: BoxDecoration(
                        color: isMe
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.senderName, style: Theme.of(context).textTheme.labelSmall),
                          const SizedBox(height: 2),
                          Text(m.text),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: const InputDecoration(hintText: 'Write a message...'),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 20. QuickEstimateScreen: Gemini AI Home Diagnosis & Fair Price Estimator.
class QuickEstimateScreen extends ConsumerStatefulWidget {
  const QuickEstimateScreen({super.key});

  @override
  ConsumerState<QuickEstimateScreen> createState() => _QuickEstimateScreenState();
}

class _QuickEstimateScreenState extends ConsumerState<QuickEstimateScreen> {
  final _descCtrl = TextEditingController();
  String _district = SeedData.tashkentDistricts.first;

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  void _analyze() {
    if (_descCtrl.text.trim().length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please describe the household problem first.')),
      );
      return;
    }
    ref.read(aiDiagnosisProvider.notifier).runDiagnosis(
          problemDescription: _descCtrl.text.trim(),
          district: _district,
        );
  }

  @override
  Widget build(BuildContext context) {
    final diagnosisAsync = ref.watch(aiDiagnosisProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Problem & Price Estimator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Describe your household issue and our Gemini AI model will recommend the right service category, safety steps, and fair Tashkent UZS price range.',
          ),
          const SizedBox(height: 14),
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
          const SizedBox(height: 12),
          TextField(
            controller: _descCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'What happened?',
              hintText: 'e.g. Water is leaking under the kitchen sink pipe...',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _analyze,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Analyze with AI'),
          ),
          const SizedBox(height: 20),
          diagnosisAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Running AI diagnosis...'),
                  ],
                ),
              ),
            ),
            error: (err, _) => Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('AI request failed: $err'),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: _analyze,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
            data: (result) {
              if (result == null) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Enter a problem above to get an AI diagnosis and price estimate.'),
                  ),
                );
              }
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              result.recommendedCategory,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          StatusBadge(label: result.urgencyLevel),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        result.isFromCloudAi ? 'Powered by Gemini Cloud AI' : 'Offline Smart Estimator (add Gemini key in Settings for Cloud AI)',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const Divider(height: 20),
                      Text(result.summary),
                      const SizedBox(height: 12),
                      Text(
                        'Fair Price Range: ${formatUzs(result.estimatedMinUzs)} – ${formatUzs(result.estimatedMaxUzs)}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text('Immediate Safety Steps:', style: Theme.of(context).textTheme.titleSmall),
                      ...result.safetySteps.map((s) => ListTile(
                            dense: true,
                            leading: const Icon(Icons.check, size: 18),
                            title: Text(s),
                          )),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => context.push('/customer/create-order', extra: result.recommendedCategory),
                          child: const Text('Book Recommended Service'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// 21. AiChatAssistantScreen: Conversational Gemini AI Home Repair Advisor.
class AiChatAssistantScreen extends ConsumerStatefulWidget {
  const AiChatAssistantScreen({super.key});

  @override
  ConsumerState<AiChatAssistantScreen> createState() => _AiChatAssistantScreenState();
}

class _AiChatAssistantScreenState extends ConsumerState<AiChatAssistantScreen> {
  final _ctrl = TextEditingController();
  final List<({bool isUser, String text})> _messages = [
    (
      isUser: false,
      text: 'Assalomu alaykum! Ask me anything about home repairs, safety checks, or typical Tashkent service prices.',
    ),
  ];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _ask([String? retryText]) async {
    final q = (retryText ?? _ctrl.text).trim();
    if (q.isEmpty) return;
    if (retryText == null) {
      _ctrl.clear();
      setState(() {
        _messages.add((isUser: true, text: q));
      });
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final apiKey = ref.read(settingsProvider).geminiApiKey;
      final reply = await ref.read(geminiAiServiceProvider).askRepairAssistant(
            question: q,
            userApiKey: apiKey,
          );
      if (mounted) {
        setState(() {
          _messages.add((isUser: false, text: reply));
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Repair Assistant')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final m = _messages[i];
                return Align(
                  alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      color: m.isUser
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(m.text),
                  ),
                );
              },
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(child: Text('Error: $_error', maxLines: 2, overflow: TextOverflow.ellipsis)),
                  TextButton(
                    onPressed: () {
                      final lastUser = _messages.lastWhere((m) => m.isUser).text;
                      _ask(lastUser);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(hintText: 'Ask about wiring, pipes, pricing...'),
                      onSubmitted: (_) => _ask(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: _loading ? null : () => _ask(), icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 22. CurrencyConverterScreen: Live CBU.uz REST API rates with loading/error(Retry)/empty states.
class CurrencyConverterScreen extends ConsumerStatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  ConsumerState<CurrencyConverterScreen> createState() => _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends ConsumerState<CurrencyConverterScreen> {
  final _uzsCtrl = TextEditingController(text: '200000');
  double _uzsAmount = 200000;

  @override
  void dispose() {
    _uzsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ratesAsync = ref.watch(currencyRatesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CBU.uz Exchange Rates'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(currencyRatesProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _uzsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Service Price in UZS',
                suffixText: 'UZS',
              ),
              onChanged: (v) => setState(() => _uzsAmount = double.tryParse(v) ?? 0),
            ),
          ),
          Expanded(
            child: AsyncStateView(
              value: ratesAsync,
              emptyTitle: 'No exchange rates available',
              onRetry: () => ref.invalidate(currencyRatesProvider),
              builder: (rates) => ListView.builder(
                itemCount: rates.length,
                itemBuilder: (context, i) {
                  final r = rates[i];
                  final converted = r.rateUzs > 0 ? (_uzsAmount / r.rateUzs) : 0.0;
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(child: Text(r.code)),
                      title: Text('${r.name} (1 ${r.code} = ${r.rateUzs.toStringAsFixed(2)} UZS)'),
                      subtitle: Text('Updated: ${r.date} • Change: ${r.diff >= 0 ? '+' : ''}${r.diff}'),
                      trailing: Text(
                        '${converted.toStringAsFixed(2)} ${r.code}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 23. WeatherAlertsScreen: Live Open-Meteo REST API forecast & seasonal home care tips.
class WeatherAlertsScreen extends ConsumerWidget {
  const WeatherAlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(tashkentWeatherProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tashkent Weather & Home Tips'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(tashkentWeatherProvider),
          ),
        ],
      ),
      body: AsyncStateView(
        value: weatherAsync,
        isEmpty: (w) => w.daily.isEmpty,
        emptyTitle: 'No forecast data returned',
        onRetry: () => ref.invalidate(tashkentWeatherProvider),
        builder: (weather) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${weather.temperatureC.toStringAsFixed(1)}°C • ${weather.conditionLabel}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text('Wind: ${weather.windSpeedKmh} km/h'),
                    const SizedBox(height: 10),
                    Text(weather.maintenanceTip),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('7-Day Tashkent Forecast', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...weather.daily.map((d) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: Text(d.date),
                    trailing: Text('${d.minTemp.round()}° / ${d.maxTemp.round()}°C'),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
