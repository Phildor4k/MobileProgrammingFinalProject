/// Currency exchange rate from Central Bank of Uzbekistan (CBU.uz) REST API.
class CurrencyRate {
  final String code;
  final String name;
  final double rateUzs;
  final double diff;
  final String date;

  const CurrencyRate({
    required this.code,
    required this.name,
    required this.rateUzs,
    required this.diff,
    required this.date,
  });

  factory CurrencyRate.fromCbuJson(Map<String, dynamic> json) {
    return CurrencyRate(
      code: (json['Ccy'] as String?) ?? '',
      name: (json['CcyNm_EN'] as String?) ?? (json['CcyNm_UZ'] as String?) ?? '',
      rateUzs: double.tryParse((json['Rate'] ?? '0').toString()) ?? 0.0,
      diff: double.tryParse((json['Diff'] ?? '0').toString()) ?? 0.0,
      date: (json['Date'] as String?) ?? '',
    );
  }
}

/// Weather forecast & maintenance advisory from Open-Meteo REST API for Tashkent.
class TashkentWeather {
  final double temperatureC;
  final double windSpeedKmh;
  final int weatherCode;
  final List<DailyForecast> daily;

  const TashkentWeather({
    required this.temperatureC,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.daily,
  });

  String get conditionLabel {
    if (weatherCode == 0) return 'Clear Sky';
    if (weatherCode <= 3) return 'Partly Cloudy';
    if (weatherCode <= 48) return 'Fog / Haze';
    if (weatherCode <= 67) return 'Rainy';
    if (weatherCode <= 77) return 'Snowy';
    return 'Stormy / Wind';
  }

  String get maintenanceTip {
    if (temperatureC <= 2) {
      return 'Cold snap alert: Check outdoor pipes & heating boilers (Kotol) for frost protection.';
    }
    if (temperatureC >= 33) {
      return 'Heatwave alert: Book AC (Konditsioner) cleaning and electrical load inspection.';
    }
    if (weatherCode >= 51) {
      return 'Precipitation expected: Inspect roof waterproofing, gutters, and window seals.';
    }
    return 'Ideal weather for outdoor gardening, painting, and facade remont.';
  }
}

/// Single day forecast item.
class DailyForecast {
  final String date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;

  const DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
  });
}

/// Result returned by the Gemini AI Home Diagnosis & Price Estimator.
class AiDiagnosisResult {
  final String recommendedCategory;
  final String summary;
  final double estimatedMinUzs;
  final double estimatedMaxUzs;
  final String urgencyLevel;
  final List<String> safetySteps;
  final bool isFromCloudAi;

  const AiDiagnosisResult({
    required this.recommendedCategory,
    required this.summary,
    required this.estimatedMinUzs,
    required this.estimatedMaxUzs,
    required this.urgencyLevel,
    required this.safetySteps,
    required this.isFromCloudAi,
  });
}
