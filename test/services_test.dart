import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:homeserve_uzbekistan/data/gemini_ai_service.dart';
import 'package:homeserve_uzbekistan/data/preferences_service.dart';
import 'package:homeserve_uzbekistan/data/rest_api_service.dart';
import 'package:homeserve_uzbekistan/models/app_user.dart';
import 'package:homeserve_uzbekistan/state/app_state_providers.dart';
import 'package:homeserve_uzbekistan/state/service_providers.dart';
import 'package:homeserve_uzbekistan/ui/widgets/order_card.dart';

void main() {
  group('Services & Persistence', () {
    test('PreferencesService persists user session and favorites', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.create();

      const user = AppUser(
        id: 'u1',
        fullName: 'Abdujabborov Shaxriyor',
        phone: '+998 90 111 22 33',
        district: 'Yunusobod',
        isBusiness: false,
      );
      await prefs.saveCurrentUser(user);
      await prefs.toggleFavoriteProvider('prov_1');

      expect(prefs.getCurrentUser()?.fullName, 'Abdujabborov Shaxriyor');
      expect(prefs.getFavoriteProviderIds(), ['prov_1']);
    });

    test('RestApiService parses CBU.uz currency rates and throws ApiException on error', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode([
            {'Ccy': 'USD', 'CcyNm_EN': 'US Dollar', 'Rate': '12800.00', 'Diff': '5.0', 'Date': '02.12.2026'},
            {'Ccy': 'JPY', 'CcyNm_EN': 'Yen', 'Rate': '85.00', 'Diff': '0.1', 'Date': '02.12.2026'},
          ]),
          200,
        );
      });

      final api = RestApiService(client: mockClient);
      final rates = await api.fetchCurrencyRates();
      expect(rates.length, 1);
      expect(rates.first.code, 'USD');

      final failingApi = RestApiService(client: MockClient((_) async => http.Response('Error', 500)));
      expect(() => failingApi.fetchCurrencyRates(), throwsA(isA<ApiException>()));
    });

    test('ProviderContainer updates settings and auth state without widgets', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.create();
      final container = ProviderContainer(
        overrides: [preferencesServiceProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(settingsProvider).isDarkMode, isFalse);
      await container.read(settingsProvider.notifier).toggleDarkMode();
      expect(container.read(settingsProvider).isDarkMode, isTrue);

      const user = AppUser(
        id: 'u2',
        fullName: 'Malika',
        phone: '+998 90 999 88 77',
        district: 'Chilonzor',
        isBusiness: false,
      );
      await container.read(authProvider.notifier).registerOrLogin(user);
      expect(container.read(authProvider)?.fullName, 'Malika');
    });

    test('GeminiAiService provides local fallback when API key is empty', () async {
      final ai = GeminiAiService();
      final result = await ai.diagnoseProblem(
        problemDescription: 'Water pipe leaking under bathroom sink',
        district: 'Chilonzor',
        userApiKey: '',
      );
      expect(result.recommendedCategory, 'Plumbing');
      expect(result.isFromCloudAi, isFalse);
      expect(result.safetySteps, isNotEmpty);
    });

    test('formatUzs formats numbers with space grouping', () {
      expect(formatUzs(150000), '150 000 UZS');
      expect(formatUzs(2500000), '2 500 000 UZS');
    });
  });
}
