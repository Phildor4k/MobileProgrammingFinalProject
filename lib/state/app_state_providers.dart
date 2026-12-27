import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';
import '../models/chat_message.dart';
import '../models/external_data.dart';
import '../models/notification_item.dart';
import '../models/review.dart';
import '../models/service_order.dart';
import '../models/service_provider.dart';
import 'service_providers.dart';

/// Holds app-wide user settings persisted in SharedPreferences.
class AppSettings {
  final bool isDarkMode;
  final bool onboardingDone;
  final String geminiApiKey;
  final List<String> favoriteProviderIds;

  const AppSettings({
    required this.isDarkMode,
    required this.onboardingDone,
    required this.geminiApiKey,
    required this.favoriteProviderIds,
  });

  AppSettings copyWith({
    bool? isDarkMode,
    bool? onboardingDone,
    String? geminiApiKey,
    List<String>? favoriteProviderIds,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
      favoriteProviderIds: favoriteProviderIds ?? this.favoriteProviderIds,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      isDarkMode == other.isDarkMode &&
      onboardingDone == other.onboardingDone &&
      geminiApiKey == other.geminiApiKey &&
      listEquals(favoriteProviderIds, other.favoriteProviderIds);

  @override
  int get hashCode => Object.hash(
        isDarkMode,
        onboardingDone,
        geminiApiKey,
        Object.hashAll(favoriteProviderIds),
      );
}

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final prefs = ref.watch(preferencesServiceProvider);
    return AppSettings(
      isDarkMode: prefs.isDarkMode(),
      onboardingDone: prefs.isOnboardingDone(),
      geminiApiKey: prefs.getGeminiApiKey(),
      favoriteProviderIds: prefs.getFavoriteProviderIds(),
    );
  }

  Future<void> toggleDarkMode() async {
    final prefs = ref.read(preferencesServiceProvider);
    final next = !state.isDarkMode;
    await prefs.setDarkMode(next);
    state = state.copyWith(isDarkMode: next);
  }

  Future<void> completeOnboarding() async {
    final prefs = ref.read(preferencesServiceProvider);
    await prefs.setOnboardingDone(true);
    state = state.copyWith(onboardingDone: true);
  }

  Future<void> saveGeminiApiKey(String key) async {
    final prefs = ref.read(preferencesServiceProvider);
    await prefs.setGeminiApiKey(key);
    state = state.copyWith(geminiApiKey: key.trim());
  }

  Future<void> toggleFavorite(String providerId) async {
    final prefs = ref.read(preferencesServiceProvider);
    await prefs.toggleFavoriteProvider(providerId);
    state = state.copyWith(favoriteProviderIds: prefs.getFavoriteProviderIds());
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

/// Manages the currently signed-in AppUser (persisted across restarts).
class AuthNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() {
    final prefs = ref.watch(preferencesServiceProvider);
    return prefs.getCurrentUser();
  }

  Future<void> registerOrLogin(AppUser user) async {
    final prefs = ref.read(preferencesServiceProvider);
    await prefs.saveCurrentUser(user);
    state = user;
  }

  Future<void> updateProfile({
    required String fullName,
    required String phone,
    required String district,
  }) async {
    final current = state;
    if (current == null) return;
    final updated = current.copyWith(
      fullName: fullName,
      phone: phone,
      district: district,
    );
    await registerOrLogin(updated);
  }

  Future<void> logout() async {
    final prefs = ref.read(preferencesServiceProvider);
    await prefs.clearCurrentUser();
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);

/// Manages all ServiceProviders persisted in SQLite.
class ProvidersDirectoryNotifier extends AsyncNotifier<List<ServiceProvider>> {
  @override
  Future<List<ServiceProvider>> build() async {
    final db = ref.watch(localDatabaseServiceProvider);
    return db.getProviders();
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(localDatabaseServiceProvider).getProviders());
  }

  Future<void> registerProvider(ServiceProvider provider) async {
    final db = ref.read(localDatabaseServiceProvider);
    await db.upsertProvider(provider);
    await reload();
  }

  Future<void> toggleOnline(String providerId) async {
    final currentList = state.value ?? [];
    final idx = currentList.indexWhere((p) => p.id == providerId);
    if (idx == -1) return;
    final updated = currentList[idx].copyWith(isOnline: !currentList[idx].isOnline);
    await ref.read(localDatabaseServiceProvider).upsertProvider(updated);
    await reload();
  }

  Future<void> updateProviderDetails(ServiceProvider updated) async {
    await ref.read(localDatabaseServiceProvider).upsertProvider(updated);
    await reload();
  }

  Future<void> addProfit(String providerId, double amount) async {
    final currentList = state.value ?? [];
    final idx = currentList.indexWhere((p) => p.id == providerId);
    if (idx == -1) return;
    final updated = currentList[idx].copyWith(
      totalProfit: currentList[idx].totalProfit + amount,
    );
    await ref.read(localDatabaseServiceProvider).upsertProvider(updated);
    await reload();
  }
}

final providersDirectoryProvider =
    AsyncNotifierProvider<ProvidersDirectoryNotifier, List<ServiceProvider>>(
  ProvidersDirectoryNotifier.new,
);

/// Manages ServiceOrders persisted in SQLite.
class OrdersNotifier extends AsyncNotifier<List<ServiceOrder>> {
  @override
  Future<List<ServiceOrder>> build() async {
    final db = ref.watch(localDatabaseServiceProvider);
    return db.getOrders();
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(localDatabaseServiceProvider).getOrders());
  }

  Future<ServiceOrder> createOrder({
    required String serviceType,
    required String clientName,
    required String clientPhone,
    required String district,
    required double price,
    required String description,
    required String urgency,
    String providerId = '',
    String providerName = 'Unassigned',
  }) async {
    final order = ServiceOrder(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      serviceType: serviceType,
      clientName: clientName,
      clientPhone: clientPhone,
      providerId: providerId,
      providerName: providerName,
      district: district,
      price: price,
      description: description,
      urgency: urgency,
      status: providerId.isNotEmpty ? 'Active' : 'Pending',
      createdAt: DateTime.now(),
    );
    final db = ref.read(localDatabaseServiceProvider);
    await db.upsertOrder(order);
    await db.upsertNotification(AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: 'New $serviceType Request',
      body: 'Submitted in $district for ${price.toStringAsFixed(0)} UZS.',
      type: 'order',
      createdAt: DateTime.now(),
      routePath: '/order/${order.id}',
    ));
    await reload();
    ref.invalidate(notificationsProvider);
    return order;
  }

  Future<void> acceptOrder(String orderId, ServiceProvider provider) async {
    final list = state.value ?? [];
    final idx = list.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final updated = list[idx].copyWith(
      status: 'Active',
      providerId: provider.id,
      providerName: provider.brandName,
    );
    final db = ref.read(localDatabaseServiceProvider);
    await db.upsertOrder(updated);
    await db.upsertNotification(AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Order Accepted',
      body: '${provider.brandName} accepted your ${updated.serviceType} order.',
      type: 'order',
      createdAt: DateTime.now(),
      routePath: '/order/$orderId',
    ));
    await reload();
    ref.invalidate(notificationsProvider);
  }

  Future<void> completeOrder(String orderId) async {
    final list = state.value ?? [];
    final idx = list.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final order = list[idx];
    if (order.status == 'Finished') return;

    final updated = order.copyWith(status: 'Finished');
    final db = ref.read(localDatabaseServiceProvider);
    await db.upsertOrder(updated);

    if (order.providerId.isNotEmpty) {
      await ref.read(providersDirectoryProvider.notifier).addProfit(
            order.providerId,
            order.price,
          );
    }

    await db.upsertNotification(AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Order Completed',
      body: '${order.serviceType} (${order.price.toStringAsFixed(0)} UZS) closed.',
      type: 'order',
      createdAt: DateTime.now(),
      routePath: '/order/$orderId',
    ));

    await reload();
    ref.invalidate(notificationsProvider);
  }
}

final ordersProvider = AsyncNotifierProvider<OrdersNotifier, List<ServiceOrder>>(OrdersNotifier.new);

/// Manages chat messages for a specific orderId.
final orderChatProvider = FutureProvider.family<List<ChatMessage>, String>((ref, orderId) async {
  final db = ref.watch(localDatabaseServiceProvider);
  return db.getMessagesForOrder(orderId);
});

/// Manages reviews persisted in SQLite.
class ReviewsNotifier extends AsyncNotifier<List<ProviderReview>> {
  @override
  Future<List<ProviderReview>> build() async {
    return ref.watch(localDatabaseServiceProvider).getReviews();
  }

  Future<void> addReview(ProviderReview review) async {
    await ref.read(localDatabaseServiceProvider).insertReview(review);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(localDatabaseServiceProvider).getReviews());
  }
}

final reviewsProvider = AsyncNotifierProvider<ReviewsNotifier, List<ProviderReview>>(ReviewsNotifier.new);

/// Manages notifications persisted in SQLite.
class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() async {
    return ref.watch(localDatabaseServiceProvider).getNotifications();
  }

  Future<void> markAllRead() async {
    final db = ref.read(localDatabaseServiceProvider);
    final items = state.value ?? [];
    for (final item in items) {
      if (!item.isRead) {
        await db.upsertNotification(item.copyWith(isRead: true));
      }
    }
    state = await AsyncValue.guard(() => db.getNotifications());
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(NotificationsNotifier.new);

/// Live CBU.uz Currency Rates REST API provider.
final currencyRatesProvider = FutureProvider<List<CurrencyRate>>((ref) async {
  final api = ref.watch(restApiServiceProvider);
  return api.fetchCurrencyRates();
});

/// Live Open-Meteo Tashkent Weather REST API provider.
final tashkentWeatherProvider = FutureProvider<TashkentWeather>((ref) async {
  final api = ref.watch(restApiServiceProvider);
  return api.fetchTashkentWeather();
});

/// AI Diagnosis state for the Gemini AI Estimator screen.
class AiDiagnosisNotifier extends AsyncNotifier<AiDiagnosisResult?> {
  @override
  Future<AiDiagnosisResult?> build() async => null;

  Future<void> runDiagnosis({
    required String problemDescription,
    required String district,
  }) async {
    state = const AsyncLoading();
    final ai = ref.read(geminiAiServiceProvider);
    final apiKey = ref.read(settingsProvider).geminiApiKey;
    state = await AsyncValue.guard(
      () => ai.diagnoseProblem(
        problemDescription: problemDescription,
        district: district,
        userApiKey: apiKey,
      ),
    );
  }
}

final aiDiagnosisProvider =
    AsyncNotifierProvider<AiDiagnosisNotifier, AiDiagnosisResult?>(AiDiagnosisNotifier.new);
