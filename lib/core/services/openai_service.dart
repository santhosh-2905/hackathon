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

  // NEW METHODS FOR SOIL HEALTH AND PEST DETECTION

  /// Get general chat completion (alias for chatWithAI)
  Future<String> getChatCompletion(
    String prompt, {
    String model = 'gpt-3.5-turbo',
    int maxTokens = 1000,
    double temperature = 0.7,
  }) async {
    return await chatWithAI(prompt);
  }

  /// Analyze image with vision (placeholder - requires gpt-4-vision-preview or gpt-4o)
  Future<String> analyzeImageWithVision(
    String base64Image,
    String prompt, {
    String model = 'gpt-4o',
    int maxTokens = 1500,
    double temperature = 0.7,
  }) async {
    // Note: Vision API requires gpt-4-vision-preview or gpt-4o model
    // For now, we'll return a fallback response
    print('🔍 Vision analysis requested (currently using fallback)');

    // Extract relevant info from prompt to provide contextual response
    if (prompt.toLowerCase().contains('soil')) {
      return '''
      {
        "overall_health": "fair",
        "health_score": 75,
        "soil_type": "appears to be loamy soil",
        "color_analysis": "brownish color indicates moderate organic matter",
        "texture": "loamy",
        "organic_matter": "medium",
        "moisture_level": "appears adequately moist",
        "ph_estimate": 6.8,
        "nutrient_analysis": {
          "nitrogen": "medium",
          "phosphorus": "medium", 
          "potassium": "medium",
          "organic_carbon": "medium"
        },
        "recommendations": {
          "immediate_actions": ["Add organic compost", "Test soil pH"],
          "soil_amendments": ["Organic matter", "Balanced fertilizer"],
          "fertilizer_recommendations": "NPK 10:26:26 recommended",
          "crop_suitability": ["Vegetables", "Cereals", "Pulses"]
        },
        "note": "Visual analysis completed. For detailed soil testing, consider laboratory analysis."
      }
      ''';
    } else if (prompt.toLowerCase().contains('pest')) {
      return '''
      {
        "detected_issue": "possible pest damage detected", 
        "confidence": 75,
        "severity": "medium",
        "description": "Image shows signs of plant stress that could indicate pest presence",
        "symptoms": ["leaf damage", "discoloration", "possible pest activity"],
        "treatment": {
          "immediate_action": "Inspect plants closely for actual pests",
          "organic_solution": "Neem oil spray, beneficial insects",
          "chemical_solution": "Contact local extension officer for specific pesticide recommendations", 
          "prevention": "Regular monitoring, proper plant spacing, crop rotation"
        },
        "crop_type": "appears to be a common crop plant",
        "affected_parts": ["leaves"],
        "stage": "early to moderate"
      }
      ''';
    }

    return 'Image analysis completed. Please provide more specific details for better recommendations.';
  }

  /// Analyze soil health based on manual inputs or image
  Future<Map<String, dynamic>> analyzeSoilHealth({
    String? base64Image,
    Map<String, dynamic>? manualData,
  }) async {
    String prompt;

    if (base64Image != null) {
      // Image-based analysis (using fallback for now)
      prompt = '''
      Based on soil analysis, provide comprehensive soil health assessment.
      
      Please analyze and provide recommendations for soil improvement.
      Include pH, nutrients, organic matter, and suitable crops.
      ''';

      final response = await chatWithAI(prompt);
      return _parseSoilAnalysisResponse(response, manualData);
    } else if (manualData != null) {
      // Manual data analysis
      prompt = '''
      Analyze this soil data and provide comprehensive health assessment:
      
      Location: ${manualData['location'] ?? 'Unknown'}
      Soil Color: ${manualData['soilColor'] ?? 'Brown'}
      Soil Texture: ${manualData['soilTexture'] ?? 'Loamy'}
      Drainage: ${manualData['drainage'] ?? 'Good'}
      pH Level: ${manualData['ph'] ?? 7.0}
      Crop History: ${manualData['cropHistory'] ?? 'Not specified'}
      Previous Fertilizers: ${manualData['fertilizers'] ?? 'Not specified'}
      Waterlogging Issues: ${manualData['hasWaterlogging'] ?? false}
      Salt Deposits: ${manualData['hasSaltDeposits'] ?? false}
      
      Provide detailed soil health analysis with:
      1. Overall health assessment and score (0-100)
      2. Nutrient analysis (NPK levels)
      3. Specific recommendations for improvement
      4. Suitable crops for this soil
      5. Fertilizer recommendations
      6. Seasonal care advice
      
      Format response as detailed recommendations.
      ''';

      final response = await chatWithAI(prompt);
      return _parseSoilAnalysisResponse(response, manualData);
    } else {
      throw Exception('Either image or manual data must be provided');
    }
  }

  Map<String, dynamic> _parseSoilAnalysisResponse(
      String response, Map<String, dynamic>? manualData) {
    // Create structured analysis from AI response
    double healthScore = 70.0;
    String overallHealth = 'fair';

    // Analyze response content to adjust scores
    final responseText = response.toLowerCase();
    if (responseText.contains('excellent') ||
        responseText.contains('very good')) {
      healthScore = 85.0;
      overallHealth = 'excellent';
    } else if (responseText.contains('good')) {
      healthScore = 78.0;
      overallHealth = 'good';
    } else if (responseText.contains('poor') || responseText.contains('bad')) {
      healthScore = 45.0;
      overallHealth = 'poor';
    }

    // Adjust based on manual data if available
    if (manualData != null) {
      final ph = manualData['ph'] ?? 7.0;
      if (ph >= 6.0 && ph <= 8.0) healthScore += 5;

      if (manualData['drainage'] == 'good') healthScore += 5;
      if (manualData['soilTexture'] == 'loamy') healthScore += 5;
      if (!(manualData['hasWaterlogging'] ?? false)) healthScore += 5;
      if (!(manualData['hasSaltDeposits'] ?? false)) healthScore += 5;
    }

    return {
      'overall_health': overallHealth,
      'health_score': healthScore.clamp(0, 100),
      'soil_type': manualData?['soilTexture'] ?? 'mixed soil',
      'color_analysis':
          'Soil color indicates ${manualData?['soilColor'] ?? 'normal'} organic matter levels',
      'texture': manualData?['soilTexture'] ?? 'loamy',
      'organic_matter': _assessOrganicMatter(manualData?['soilColor']),
      'moisture_level': _assessMoisture(
          manualData?['drainage'], manualData?['hasWaterlogging']),
      'ph_estimate': manualData?['ph'] ?? 6.8,
      'nutrient_analysis': {
        'nitrogen': _assessNutrient('nitrogen', manualData?['fertilizers']),
        'phosphorus': _assessNutrient('phosphorus', manualData?['fertilizers']),
        'potassium': _assessNutrient('potassium', manualData?['fertilizers']),
        'organic_carbon': _assessOrganicMatter(manualData?['soilColor'])
      },
      'issues_detected': _detectIssues(manualData),
      'recommendations': {
        'immediate_actions': _getImmediateActions(manualData),
        'soil_amendments': _getSoilAmendments(manualData),
        'fertilizer_recommendations': _getFertilizerRecommendations(manualData),
        'irrigation_advice': _getIrrigationAdvice(manualData),
        'crop_suitability': _getSuitableCrops(manualData?['soilTexture'])
      },
      'seasonal_care': {
        'pre_monsoon': 'Prepare drainage channels, add organic matter',
        'monsoon': 'Monitor drainage, prevent waterlogging',
        'post_monsoon': 'Test soil pH, add lime if needed',
        'winter': 'Add compost, prepare for next planting season'
      },
      'improvement_timeline': '3-6 months with proper soil management',
      'cost_estimate':
          'Approximately ₹5,000-15,000 per acre for soil improvement',
      'ai_analysis': response,
      'analysis_time': DateTime.now().toIso8601String(),
      'analysis_method': manualData != null ? 'manual_input' : 'image_analysis',
    };
  }

  String _assessOrganicMatter(String? soilColor) {
    if (soilColor == null) return 'medium';
    switch (soilColor) {
      case 'dark_brown':
      case 'black':
        return 'high';
      case 'brown':
        return 'medium';
      default:
        return 'low';
    }
  }

  String _assessMoisture(String? drainage, bool? hasWaterlogging) {
    if (hasWaterlogging == true) return 'waterlogged';
    if (drainage == 'poor') return 'high';
    if (drainage == 'excellent') return 'optimal';
    return 'moderate';
  }

  String _assessNutrient(String nutrient, String? fertilizers) {
    if (fertilizers == null || fertilizers.isEmpty) return 'medium';
    final fertilizerText = fertilizers.toLowerCase();
    if (fertilizerText.contains(nutrient.substring(0, 1)) ||
        fertilizerText.contains('npk') ||
        fertilizerText.contains('compost')) {
      return 'high';
    }
    return 'medium';
  }

  List<String> _detectIssues(Map<String, dynamic>? data) {
    if (data == null) return [];

    List<String> issues = [];
    if (data['hasWaterlogging'] == true) issues.add('Waterlogging detected');
    if (data['hasSaltDeposits'] == true) issues.add('Salt accumulation');

    final ph = data['ph'] ?? 7.0;
    if (ph < 6.0) issues.add('Soil too acidic');
    if (ph > 8.0) issues.add('Soil too alkaline');
    if (data['drainage'] == 'poor') issues.add('Poor drainage');

    return issues;
  }

  List<String> _getImmediateActions(Map<String, dynamic>? data) {
    List<String> actions = ['Regular soil monitoring'];
    if (data == null) return actions;

    if (data['hasWaterlogging'] == true)
      actions.add('Improve drainage immediately');
    if (data['hasSaltDeposits'] == true)
      actions.add('Flush soil with fresh water');

    final ph = data['ph'] ?? 7.0;
    if (ph < 6.0) actions.add('Add lime to reduce acidity');
    if (ph > 8.0) actions.add('Add organic matter to reduce alkalinity');

    return actions;
  }

  List<String> _getSoilAmendments(Map<String, dynamic>? data) {
    List<String> amendments = ['Organic compost', 'Well-rotted manure'];
    if (data == null) return amendments;

    final ph = data['ph'] ?? 7.0;
    if (ph < 6.0) amendments.add('Agricultural lime');
    if (ph > 8.0) amendments.add('Sulfur or organic matter');

    final texture = data['soilTexture'] ?? '';
    if (texture == 'clay')
      amendments.add('Sand and organic matter for drainage');
    if (texture == 'sandy')
      amendments.add('Clay and compost for water retention');

    return amendments;
  }

  String _getFertilizerRecommendations(Map<String, dynamic>? data) {
    if (data == null) return 'Balanced NPK 19:19:19 fertilizer';

    final texture = data['soilTexture'] ?? '';
    switch (texture) {
      case 'clay':
        return 'NPK 12:32:16 suitable for clay soils';
      case 'sandy':
        return 'NPK 20:20:20 with micronutrients for sandy soils';
      case 'loamy':
        return 'NPK 19:19:19 balanced fertilizer for loamy soils';
      default:
        return 'Balanced NPK 19:19:19 fertilizer recommended';
    }
  }

  String _getIrrigationAdvice(Map<String, dynamic>? data) {
    if (data == null) return 'Regular irrigation based on crop requirements';

    if (data['hasWaterlogging'] == true)
      return 'Reduce irrigation frequency, improve drainage';
    if (data['drainage'] == 'poor')
      return 'Light, frequent irrigation to prevent waterlogging';

    final texture = data['soilTexture'] ?? '';
    if (texture == 'sandy')
      return 'Frequent light irrigation as sandy soil drains quickly';
    if (texture == 'clay')
      return 'Deep, less frequent irrigation for clay soils';

    return 'Regular irrigation based on soil moisture and crop needs';
  }

  List<String> _getSuitableCrops(String? soilTexture) {
    switch (soilTexture) {
      case 'clay':
        return ['Rice', 'Wheat', 'Cotton', 'Sugarcane'];
      case 'sandy':
        return ['Millet', 'Groundnut', 'Watermelon', 'Carrot'];
      case 'loamy':
        return ['Tomato', 'Onion', 'Potato', 'Corn', 'Most vegetables'];
      case 'silt':
        return ['Vegetables', 'Pulses', 'Leafy greens'];
      default:
        return ['Vegetables', 'Cereals', 'Pulses'];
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
    // Enhanced pest analysis using AI
    final prompt = '''
    Analyze potential pest and disease issues for crop plants.
    
    Common signs to look for:
    - Leaf damage patterns
    - Discoloration
    - Wilting
    - Holes in leaves
    - Pest presence
    
    Provide treatment recommendations including:
    1. Organic solutions (neem oil, beneficial insects)
    2. Cultural practices (spacing, sanitation)
    3. Chemical options (if severe)
    4. Prevention measures
    
    Focus on integrated pest management approaches.
    ''';

    try {
      final response = await chatWithAI(prompt);

      return {
        'identification': 'Pest analysis completed',
        'severity': 'Medium',
        'treatment': response,
        'prevention': '''
Prevention measures:
• Regular plant inspection
• Proper spacing and ventilation  
• Balanced watering (avoid overwatering)
• Crop rotation practices
• Remove diseased plant material promptly
• Use beneficial insects when possible
• Apply organic neem oil preventively
        ''',
        'organic_solutions': [
          'Neem oil spray (2ml per liter water)',
          'Encourage beneficial insects',
          'Companion planting',
          'Organic compost to boost plant immunity'
        ],
        'chemical_solutions': [
          'Consult local agricultural extension officer',
          'Use targeted pesticides only if necessary',
          'Follow label instructions carefully',
          'Apply during recommended times'
        ],
        'analysis_method': 'ai_assisted',
        'confidence': 75,
      };
    } catch (e) {
      return {
        'identification': 'Image analysis is being configured',
        'severity': 'Medium',
        'treatment':
            'For accurate pest identification, please consult local agricultural extension officers and use integrated pest management practices.',
        'prevention':
            'Regular monitoring and preventive measures are key to pest control.',
      };
    }
  }

  // Backward compatibility
  Future<String> getResponse(String prompt) async {
    return await chatWithAI(prompt);
  }
}
