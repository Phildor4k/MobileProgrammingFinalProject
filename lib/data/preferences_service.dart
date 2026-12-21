import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';

/// Persists lightweight user session, settings, and favorites across app restarts.
class PreferencesService {
  static const _keyUser = 'current_user_json';
  static const _keyOnboardingDone = 'onboarding_done';
  static const _keyDarkMode = 'dark_mode';
  static const _keyGeminiKey = 'gemini_api_key';
  static const _keyFavorites = 'favorite_provider_ids';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  AppUser? getCurrentUser() {
    final raw = _prefs.getString(_keyUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppUser.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCurrentUser(AppUser user) async {
    await _prefs.setString(_keyUser, jsonEncode(user.toMap()));
  }

  Future<void> clearCurrentUser() async {
    await _prefs.remove(_keyUser);
  }

  bool isOnboardingDone() => _prefs.getBool(_keyOnboardingDone) ?? false;

  Future<void> setOnboardingDone(bool value) async {
    await _prefs.setBool(_keyOnboardingDone, value);
  }

  bool isDarkMode() => _prefs.getBool(_keyDarkMode) ?? false;

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(_keyDarkMode, value);
  }

  String getGeminiApiKey() => _prefs.getString(_keyGeminiKey) ?? '';

  Future<void> setGeminiApiKey(String key) async {
    await _prefs.setString(_keyGeminiKey, key.trim());
  }

  List<String> getFavoriteProviderIds() {
    return _prefs.getStringList(_keyFavorites) ?? <String>[];
  }

  Future<void> toggleFavoriteProvider(String providerId) async {
    final list = List<String>.from(getFavoriteProviderIds());
    if (list.contains(providerId)) {
      list.remove(providerId);
    } else {
      list.add(providerId);
    }
    await _prefs.setStringList(_keyFavorites, list);
  }
}
