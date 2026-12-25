import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/external_data.dart';

/// Integrates Google Gemini Cloud AI API for household issue diagnosis,
/// fair UZS price estimation, and repair chat assistance.
class GeminiAiService {
  static const String _envApiKey = String.fromEnvironment('GEMINI_API_KEY');
  final http.Client _client;

  GeminiAiService({http.Client? client}) : _client = client ?? http.Client();

  String _resolveKey(String userConfiguredKey) {
    if (userConfiguredKey.trim().isNotEmpty) return userConfiguredKey.trim();
    return _envApiKey.trim();
  }

  /// Diagnoses a household problem and estimates fair Tashkent UZS pricing.
  Future<AiDiagnosisResult> diagnoseProblem({
    required String problemDescription,
    required String district,
    required String userApiKey,
  }) async {
    final key = _resolveKey(userApiKey);
    if (key.isEmpty) {
      // Deterministic local fallback when no cloud API key is configured.
      return _localFallbackDiagnosis(problemDescription, district);
    }

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$key',
    );

    final prompt = '''
You are an expert home maintenance advisor in Tashkent, Uzbekistan.
Analyze this household issue in $district: "$problemDescription".
Respond ONLY with valid JSON (no markdown fences) matching:
{
  "recommendedCategory": "one of: Electricity Repair, Plumbing, Appliance Repair, Disinfection, Legal Door Opening, Family & Elderly Care, Renovation, Gardening & Yard",
  "summary": "2-sentence practical diagnosis",
  "estimatedMinUzs": 120000,
  "estimatedMaxUzs": 250000,
  "urgencyLevel": "Low | Medium | High | Emergency",
  "safetySteps": ["step 1", "step 2", "step 3"]
}
''';

    final response = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt}
                ]
              }
            ],
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Gemini API error (${response.statusCode}): ${response.body}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = body['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Gemini API returned no candidates');
    }

    final text = ((candidates.first['content']['parts'] as List).first['text'] as String)
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    final parsed = jsonDecode(text) as Map<String, dynamic>;
    return AiDiagnosisResult(
      recommendedCategory: (parsed['recommendedCategory'] as String?) ?? 'Electricity Repair',
      summary: (parsed['summary'] as String?) ?? 'Inspection by a verified local Usta is recommended.',
      estimatedMinUzs: (parsed['estimatedMinUzs'] as num?)?.toDouble() ?? 120000,
      estimatedMaxUzs: (parsed['estimatedMaxUzs'] as num?)?.toDouble() ?? 240000,
      urgencyLevel: (parsed['urgencyLevel'] as String?) ?? 'Medium',
      safetySteps: List<String>.from((parsed['safetySteps'] as List?) ?? const []),
      isFromCloudAi: true,
    );
  }

  /// Sends a conversational repair question to Gemini AI.
  Future<String> askRepairAssistant({
    required String question,
    required String userApiKey,
  }) async {
    final key = _resolveKey(userApiKey);
    if (key.isEmpty) {
      return _localChatReply(question);
    }

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$key',
    );

    final response = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {
                    'text':
                        'You are HomeServe Uzbekistan AI Assistant. Give concise, safe, practical advice for households in Tashkent. Question: $question'
                  }
                ]
              }
            ],
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Gemini AI error (${response.statusCode})');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = body['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Empty response from Gemini AI');
    }
    return (candidates.first['content']['parts'] as List).first['text'] as String;
  }

  AiDiagnosisResult _localFallbackDiagnosis(String text, String district) {
    final lower = text.toLowerCase();
    if (lower.contains('leak') || lower.contains('pipe') || lower.contains('water') || lower.contains('sink') || lower.contains('suv')) {
      return AiDiagnosisResult(
        recommendedCategory: 'Plumbing',
        summary: 'Likely a worn gasket, valve seal, or pipe joint issue in $district. Shut off the local water valve before the Santexnik Usta arrives.',
        estimatedMinUzs: 140000,
        estimatedMaxUzs: 260000,
        urgencyLevel: 'High',
        safetySteps: const [
          'Close the main cold/hot water shutoff valve.',
          'Place a towel or bucket under the drip.',
          'Take a photo of the pipe fitting to share in Order Chat.',
        ],
        isFromCloudAi: false,
      );
    }
    if (lower.contains('lock') || lower.contains('door') || lower.contains('key') || lower.contains('qulf')) {
      return const AiDiagnosisResult(
        recommendedCategory: 'Legal Door Opening',
        summary: 'Emergency lock cylinder or latch issue detected. A certified locksmith will verify your ID/mahalla residency before opening.',
        estimatedMinUzs: 180000,
        estimatedMaxUzs: 300000,
        urgencyLevel: 'Emergency',
        safetySteps: [
          'Keep your passport or residency document ready.',
          'Avoid forcing the lock to prevent frame damage.',
          'Confirm the agreed price in chat before dispatch.',
        ],
        isFromCloudAi: false,
      );
    }
    if (lower.contains('fridge') || lower.contains('washer') || lower.contains('ac') || lower.contains('konditsioner')) {
      return const AiDiagnosisResult(
        recommendedCategory: 'Appliance Repair',
        summary: 'Household appliance fault detected. Diagnostics usually take 20-30 minutes with spare parts quoted upfront.',
        estimatedMinUzs: 180000,
        estimatedMaxUzs: 350000,
        urgencyLevel: 'Medium',
        safetySteps: [
          'Unplug the appliance from the wall outlet.',
          'Note any error code shown on the display.',
          'Clear space around the unit for the technician.',
        ],
        isFromCloudAi: false,
      );
    }
    return AiDiagnosisResult(
      recommendedCategory: 'Electricity Repair',
      summary: 'Based on your description in $district, a licensed Elektrik Usta should inspect the circuit, breaker, and outlet load.',
      estimatedMinUzs: 130000,
      estimatedMaxUzs: 240000,
      urgencyLevel: 'High',
      safetySteps: const [
        'Switch off the affected circuit breaker on the panel.',
        'Do not touch exposed wires or warm outlets.',
        'Unplug high-wattage appliances until inspected.',
      ],
      isFromCloudAi: false,
    );
  }

  String _localChatReply(String question) {
    final lower = question.toLowerCase();
    if (lower.contains('price') || lower.contains('how much') || lower.contains('narx')) {
      return 'In Tashkent, standard diagnostics start around 120,000–180,000 UZS. You can also check live USD equivalents in the Currency tool or submit a custom offered price in Create Order.';
    }
    if (lower.contains('water') || lower.contains('pipe') || lower.contains('leak')) {
      return 'First, locate your apartment\'s main water valve (usually near the bathroom riser) and turn it clockwise. Then create a Plumbing request so a nearby Santexnik Usta can respond.';
    }
    return 'For safety, turn off power or water to the affected area first. Add your Gemini API key in Settings for live cloud AI responses, or create a service request to chat directly with a verified local Usta.';
  }
}
