import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/external_data.dart';

/// User-friendly exception thrown by [RestApiService] on network, timeout, or parsing errors.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Public REST API client for Central Bank of Uzbekistan (CBU.uz) and Tashkent weather (Open-Meteo).
class RestApiService {
  final http.Client _client;

  RestApiService({http.Client? client}) : _client = client ?? http.Client();

  static const _cbuUrl = 'https://cbu.uz/uz/arkhiv-kursov-valyut/json/';
  static const _weatherUrl =
      'https://api.open-meteo.com/v1/forecast?latitude=41.2995&longitude=69.2401&current=temperature_2m,wind_speed_10m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=Asia%2FTashkent';

  Future<dynamic> _getJson(String url) async {
    try {
      final response = await _client.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw ApiException('Server answered with status ${response.statusCode}');
      }
      return jsonDecode(response.body);
    } on TimeoutException {
      throw const ApiException('Request timed out. Please check your internet connection.');
    } on http.ClientException {
      throw const ApiException('Could not reach the server. Check your network connection.');
    } on FormatException {
      throw const ApiException('Received invalid data format from server.');
    }
  }

  /// Fetches live currency exchange rates from CBU.uz.
  Future<List<CurrencyRate>> fetchCurrencyRates({List<String> filterCodes = const ['USD', 'EUR', 'RUB', 'GBP']}) async {
    final decoded = await _getJson(_cbuUrl);
    if (decoded is! List) {
      throw const ApiException('Unexpected currency response format.');
    }

    return decoded
        .map((e) => CurrencyRate.fromCbuJson(e as Map<String, dynamic>))
        .where((r) => filterCodes.isEmpty || filterCodes.contains(r.code))
        .toList();
  }

  /// Fetches live Tashkent weather & 7-day forecast from Open-Meteo.
  Future<TashkentWeather> fetchTashkentWeather() async {
    final decoded = await _getJson(_weatherUrl);
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Unexpected weather response format.');
    }

    final current = decoded['current'] as Map<String, dynamic>;
    final daily = decoded['daily'] as Map<String, dynamic>;

    final times = List<String>.from(daily['time'] as List);
    final maxTemps = List<num>.from(daily['temperature_2m_max'] as List);
    final minTemps = List<num>.from(daily['temperature_2m_min'] as List);
    final codes = List<num>.from(daily['weather_code'] as List);

    final dailyList = <DailyForecast>[];
    for (int i = 0; i < times.length; i++) {
      dailyList.add(DailyForecast(
        date: times[i],
        maxTemp: maxTemps[i].toDouble(),
        minTemp: minTemps[i].toDouble(),
        weatherCode: codes[i].toInt(),
      ));
    }

    return TashkentWeather(
      temperatureC: (current['temperature_2m'] as num).toDouble(),
      windSpeedKmh: (current['wind_speed_10m'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      daily: dailyList,
    );
  }
}
