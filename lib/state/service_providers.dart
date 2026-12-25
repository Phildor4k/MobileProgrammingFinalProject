import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/gemini_ai_service.dart';
import '../data/local_database_service.dart';
import '../data/preferences_service.dart';
import '../data/rest_api_service.dart';

/// Must be overridden in ProviderScope in main.dart after SharedPreferences.getInstance().
final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  throw UnimplementedError('preferencesServiceProvider must be overridden');
});

final localDatabaseServiceProvider = Provider<LocalDatabaseService>((ref) {
  return LocalDatabaseService();
});

final restApiServiceProvider = Provider<RestApiService>((ref) {
  return RestApiService();
});

final geminiAiServiceProvider = Provider<GeminiAiService>((ref) {
  return GeminiAiService();
});
