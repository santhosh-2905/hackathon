import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class OpenAIService {
  static const String _apiKey =
      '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';
  static const String _baseUrl = 'https://api.openai.com/v1';

  Future<bool> testConnection() async {
    try {
      print('🧪 Testing OpenAI connection...');
      print('🔑 API Key: ${_apiKey.substring(0, 20)}...');

      final response = await http.get(
        Uri.parse('$_baseUrl/models'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      print('🔌 Connection Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ OpenAI connection successful');
        return true;
      } else {
        print('❌ Connection failed: ${response.body}');
        return false;
      }
    } catch (e) {
      print('🚨 Connection exception: $e');
      return false;
    }
  }

  Future<String> chatWithAI(String message) async {
    print('\n=== OPENAI CHAT REQUEST ===');
    print('📝 User Message: $message');
    print('🔑 API Key: ${_apiKey.substring(0, 20)}...');

    try {
      final requestBody = {
        'model': 'gpt-3.5-turbo',
        'messages': [
          {
            'role': 'system',
            'content':
                '''You are an expert agricultural advisor and farming assistant. 

Provide helpful, practical advice about:
- Crop cultivation and management
- Soil health and fertilization
- Pest and disease control
- Weather-based farming decisions
- Irrigation and water management
- Sustainable farming practices
- Harvest timing and techniques

Always give clear, actionable advice that farmers can implement. Keep responses concise but informative (under 300 words).'''
          },
          {'role': 'user', 'content': message}
        ],
        'max_tokens': 800,
        'temperature': 0.7,
        'top_p': 1.0,
        'frequency_penalty': 0.0,
        'presence_penalty': 0.0,
      };

      print('🌐 Making API request to: $_baseUrl/chat/completions');
      print('📊 Request body: ${jsonEncode(requestBody)}');

      final response = await http
          .post(
            Uri.parse('$_baseUrl/chat/completions'),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 45));

      print('📡 Response Status: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['choices'] != null && data['choices'].isNotEmpty) {
          final content = data['choices'][0]['message']['content'];
          final cleanResponse = content?.toString().trim() ?? '';

          if (cleanResponse.isNotEmpty) {
            print(
                '✅ AI Response received: ${cleanResponse.substring(0, 50)}...');
            return cleanResponse;
          } else {
            return 'I received your message but couldn\'t generate a proper response. Please try rephrasing your question.';
          }
        } else {
          print('⚠️ No choices in API response');
          return 'I couldn\'t generate a response. Please try asking your question differently.';
        }
      } else {
        print('❌ API Error: Status ${response.statusCode}');
        return _handleApiError(response.statusCode, response.body);
      }
    } on SocketException catch (e) {
      print('🌐 Network Error: $e');
      return 'No internet connection detected. Please check your network settings and try again.';
    } on HttpException catch (e) {
      print('🌐 HTTP Error: $e');
      return 'Network communication error. Please check your internet connection and try again.';
    } on FormatException catch (e) {
      print('📄 JSON Error: $e');
      return 'Received an invalid response from the AI service. Please try again.';
    } catch (e) {
      print('💥 Unexpected Error: $e');
      return 'An unexpected error occurred. Please try again in a moment.';
    }
  }

  String _handleApiError(int statusCode, String responseBody) {
    try {
      final errorData = jsonDecode(responseBody);
      final errorMessage = errorData['error']['message'] ?? 'Unknown error';

      switch (statusCode) {
        case 400:
          return 'Invalid request: $errorMessage';
        case 401:
          return 'Authentication failed. Please check the API key configuration.';
        case 403:
          return 'Access forbidden. The API key may not have sufficient permissions.';
        case 429:
          return 'Rate limit exceeded. I\'m receiving too many requests. Please wait a moment and try again.';
        case 500:
          return 'OpenAI server error. Please try again in a few minutes.';
        case 503:
          return 'OpenAI service is temporarily overloaded. Please try again later.';
        default:
          return 'Service error (Code: $statusCode). Please try again later.';
      }
    } catch (e) {
      return 'Service temporarily unavailable (Error $statusCode). Please try again later.';
    }
  }

  // Compatibility methods
  Future<String> getCropAdvice({
    required String cropType,
    required Map<String, dynamic> soilData,
    required Map<String, dynamic> weatherData,
    required String location,
  }) async {
    final prompt = '''I need farming advice for growing $cropType in $location.

Current conditions:
🌡️ Temperature: ${weatherData['temperature'] ?? 25}°C
💧 Humidity: ${weatherData['humidity'] ?? 60}%
🌤️ Weather: ${weatherData['condition'] ?? 'Clear'}
🌱 Soil: ${soilData['type'] ?? 'Loamy'} (pH: ${soilData['ph'] ?? 6.5})

Please provide:
1. Is this good weather for $cropType?
2. What farming activities should I do this week?
3. Any irrigation or fertilization recommendations?
4. Potential problems to watch for?

Keep it practical and actionable.''';

    return await chatWithAI(prompt);
  }

  Future<Map<String, dynamic>> analyzePestImage(File imageFile) async {
    // Simplified placeholder for now
    return {
      'identification': 'Image analysis is being configured',
      'severity': 'Medium',
      'treatment':
          'For accurate pest identification, please:\n\n1. Take clear photos in good lighting\n2. Consult local agricultural extension officers\n3. Use integrated pest management practices\n4. Consider organic treatment options first',
      'prevention':
          'Prevention measures:\n\n• Regular plant inspection\n• Proper spacing and ventilation\n• Balanced watering (avoid overwatering)\n• Crop rotation practices\n• Remove diseased plant material promptly',
    };
  }
}
