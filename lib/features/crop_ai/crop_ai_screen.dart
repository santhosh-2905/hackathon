import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/openai_service.dart';
import '../../core/services/weather_service.dart';
import '../../widgets/chat_message.dart';
import '../../widgets/typing_indicator.dart';

class CropAIScreen extends StatefulWidget {
  const CropAIScreen({super.key});

  @override
  State<CropAIScreen> createState() => _CropAIScreenState();
}

class _CropAIScreenState extends State<CropAIScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  bool _isConnected = true;
  String? _connectionStatus;

  // Quick suggestion chips
  final List<String> _quickSuggestions = [
    'What crops should I plant this season?',
    'How to improve soil health?',
    'Best irrigation practices',
    'Organic fertilizer recommendations',
    'Pest prevention tips',
    'Weather impact on farming',
    'Crop rotation advice',
    'Harvest timing tips',
  ];

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
    _testConnection();
  }

  void _addWelcomeMessage() {
    _messages.add(
      ChatMessage(
        text: '🌾 Welcome to your AI Farming Assistant! 🌱\n\n'
            'I\'m here to help you with all your agricultural needs:\n\n'
            '🌾 Crop selection and management\n'
            '🌧️ Weather-based farming advice\n'
            '🚜 Best farming practices\n'
            '🐛 Pest and disease management\n'
            '🌱 Soil health and fertilization\n'
            '💡 General agricultural guidance\n\n'
            'You can ask me questions or tap one of the suggestions below. What would you like to know today?',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  Future<void> _testConnection() async {
    try {
      final openAIService = Provider.of<OpenAIService>(context, listen: false);
      final isConnected = await openAIService.testConnection();
      
      setState(() {
        _isConnected = isConnected;
        _connectionStatus = isConnected 
            ? 'AI service connected' 
            : 'AI service unavailable - limited functionality';
      });
    } catch (e) {
      setState(() {
        _isConnected = false;
        _connectionStatus = 'Connection test failed';
      });
    }
  }

  Future<void> _sendMessage({String? predefinedMessage}) async {
    final message = predefinedMessage ?? _messageController.text.trim();
    if (message.isEmpty || _isTyping) return;

    // Add user message
    setState(() {
      _messages.add(
        ChatMessage(
          text: message,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      _isTyping = true;
      _connectionStatus = null;
    });

    // Clear input if it's from text field
    if (predefinedMessage == null) {
      _messageController.clear();
    }
    
    _scrollToBottom();

    try {
      print('=== Sending Message ===');
      print('Message: $message');
      
      final openAIService = Provider.of<OpenAIService>(context, listen: false);
      
      String response;
      
      // Check if it's a crop-specific query that needs weather context
      if (_isCropSpecificQuery(message)) {
        response = await _getCropAdviceWithWeather(message, openAIService);
      } else {
        // Simple chat for general queries
        response = await openAIService.chatWithAI(message);
      }

      print('Received response: $response');

      setState(() {
        _messages.add(
          ChatMessage(
            text: response,
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
        _isTyping = false;
        _isConnected = true;
        _connectionStatus = 'Response received successfully';
      });
    } catch (e) {
      print('Error in _sendMessage: $e');
      
      setState(() {
        String errorMessage;
        
        if (e.toString().contains('SocketException') || 
            e.toString().contains('No internet connection')) {
          errorMessage = '🌐 No internet connection detected.\n\nPlease check your network settings and try again.';
          _connectionStatus = 'No internet connection';
          _isConnected = false;
        } else if (e.toString().contains('TimeoutException') || 
                   e.toString().contains('timeout')) {
          errorMessage = '⏱️ Request timed out.\n\nThe AI service is taking too long to respond. Please try again.';
          _connectionStatus = 'Request timeout';
        } else if (e.toString().contains('Rate limit') || 
                   e.toString().contains('429')) {
          errorMessage = '🚦 Too many requests.\n\nI\'m receiving a lot of requests right now. Please wait a few minutes and try again.';
          _connectionStatus = 'Rate limit exceeded';
        } else if (e.toString().contains('Authentication') || 
                   e.toString().contains('401')) {
          errorMessage = '🔑 Authentication issue.\n\nThere\'s a problem with the AI service configuration. Please contact support.';
          _connectionStatus = 'Authentication failed';
          _isConnected = false;
        } else if (e.toString().contains('503') || 
                   e.toString().contains('Service unavailable')) {
          errorMessage = '🔧 Service temporarily unavailable.\n\nThe AI service is currently overloaded. Please try again in a few minutes.';
          _connectionStatus = 'Service overloaded';
        } else {
          errorMessage = '❌ I\'m having trouble processing your request.\n\nThis might be a temporary issue. Please try again in a moment.';
          _connectionStatus = 'Processing error';
        }

        _messages.add(
          ChatMessage(
            text: errorMessage,
            isUser: false,
            timestamp: DateTime.now(),
            isError: true,
          ),
        );
        _isTyping = false;
      });
    }

    _scrollToBottom();
  }

  Future<String> _getCropAdviceWithWeather(String message, OpenAIService openAIService) async {
    try {
      // Try to get current weather for context
      final weatherService = Provider.of<WeatherService>(context, listen: false);
      final weather = await weatherService.getWeatherByLocation();
      
      final weatherData = {
        'temperature': weather.temperature,
        'humidity': weather.humidity,
        'condition': weather.mainCondition,
        'windSpeed': weather.windSpeed,
      };
      
      return await openAIService.getCropAdvice(
        cropType: _extractCropType(message),
        soilData: {
          'type': 'loamy',
          'ph': 6.5,
          'moisture': 'moderate'
        },
        weatherData: weatherData,
        location: '${weather.cityName}, ${weather.countryCode}',
      );
    } catch (e) {
      print('Weather data unavailable, using simple chat: $e');
      // Fallback to simple chat if weather data is unavailable
      return await openAIService.chatWithAI(message);
    }
  }

  bool _isCropSpecificQuery(String message) {
    final cropKeywords = [
      'crop', 'plant', 'grow', 'cultivation', 'farming', 'harvest',
      'rice', 'wheat', 'corn', 'maize', 'tomato', 'potato', 'cotton',
      'sugarcane', 'soybean', 'vegetables', 'fruits'
    ];
    
    final messageLower = message.toLowerCase();
    return cropKeywords.any((keyword) => messageLower.contains(keyword));
  }

  String _extractCropType(String message) {
    const crops = [
      'rice', 'wheat', 'corn', 'maize', 'tomato', 'potato', 'cotton',
      'sugarcane', 'soybean', 'sunflower', 'mustard', 'barley',
      'onion', 'garlic', 'carrot', 'cabbage', 'cauliflower',
      'brinjal', 'okra', 'chilli', 'pepper', 'cucumber'
    ];
    
    final messageLower = message.toLowerCase();
    for (final crop in crops) {
      if (messageLower.contains(crop)) {
        return crop;
      }
    }
    return 'general crops';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat History'),
        content: const Text('Are you sure you want to clear all messages? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _messages.clear();
                _addWelcomeMessage();
              });
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showDebugInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Debug Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Connection Status: ${_isConnected ? "Connected" : "Disconnected"}'),
            const SizedBox(height: 8),
            Text('Status: ${_connectionStatus ?? "Unknown"}'),
            const SizedBox(height: 8),
            Text('Messages: ${_messages.length}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _testConnection();
              },
              child: const Text('Test Connection'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How to Use AI Assistant'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ask me anything about farming and agriculture:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              
              Text('🌾 Crop Questions:'),
              Text('• "What crops should I plant in winter?"'),
              Text('• "How to grow tomatoes in sandy soil?"'),
              Text('• "Best fertilizer for wheat cultivation?"'),
              SizedBox(height: 8),
              
              Text('🐛 Problem Solving:'),
              Text('• "My tomato leaves are turning yellow"'),
              Text('• "How to treat fungal infection in crops?"'),
              Text('• "Pest control for vegetable garden"'),
              SizedBox(height: 8),
              
              Text('🌧️ Weather & Farming:'),
              Text('• "Should I irrigate during monsoon?"'),
              Text('• "Farming activities for hot weather"'),
              Text('• "Preparing crops for winter"'),
              SizedBox(height: 12),
              
              Text(
                'Tips for better responses:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Be specific about your crop and location'),
              Text('• Describe problems clearly with details'),
              Text('• Ask follow-up questions for clarification'),
              Text('• Use simple, clear language'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Farming Assistant'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Debug button (remove in production)
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: _showDebugInfo,
            tooltip: 'Debug Info',
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelpDialog,
            tooltip: 'Help',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'clear':
                  _clearChat();
                  break;
                case 'test':
                  _testConnection();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.clear_all),
                    SizedBox(width: 8),
                    Text('Clear Chat'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'test',
                child: Row(
                  children: [
                    Icon(Icons.wifi_protected_setup),
                    SizedBox(width: 8),
                    Text('Test Connection'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Status Bar
          if (!_isConnected || _connectionStatus != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: _isConnected 
                  ? (_connectionStatus?.contains('success') == true
                      ? Colors.green.withOpacity(0.1) 
                      : Colors.orange.withOpacity(0.1))
                  : Colors.red.withOpacity(0.1),
              child: Row(
                children: [
                  Icon(
                    _isConnected 
                        ? (_connectionStatus?.contains('success') == true 
                            ? Icons.check_circle : Icons.warning)
                        : Icons.error,
                    size: 16,
                    color: _isConnected 
                        ? (_connectionStatus?.contains('success') == true 
                            ? Colors.green : Colors.orange)
                        : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _connectionStatus ?? (_isConnected ? 'Service active' : 'Service unavailable'),
                      style: TextStyle(
                        fontSize: 12,
                        color: _isConnected 
                            ? (_connectionStatus?.contains('success') == true 
                                ? Colors.green : Colors.orange)
                            : Colors.red,
                      ),
                    ),
                  ),
                  if (!_isConnected)
                    TextButton(
                      onPressed: _testConnection,
                      child: const Text(
                        'Retry',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),

          // Chat Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return const TypingIndicator();
                }
                return _messages[index];
              },
            ),
          ),

          // Quick Suggestions (show when chat is empty or just welcome message)
          if (_messages.length <= 1)
            Container(
              height: 50,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _quickSuggestions.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        _quickSuggestions[index],
                        style: const TextStyle(fontSize: 11),
                      ),
                      onPressed: _isTyping 
                          ? null 
                          : () => _sendMessage(predefinedMessage: _quickSuggestions[index]),
                      backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                      side: BorderSide(
                        color: AppColors.primaryColor.withOpacity(0.3),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 8),

          // Input Area
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: TextField(
                        controller: _messageController,
                        decoration: const InputDecoration(
                          hintText: 'Ask about crops, weather, farming tips...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: _isTyping ? null : (_) => _sendMessage(),
                        maxLines: 3,
                        minLines: 1,
                        enabled: !_isTyping,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: _isTyping 
                          ? Colors.grey 
                          : AppColors.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: _isTyping
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send, color: Colors.white),
                      onPressed: _isTyping ? null : () => _sendMessage(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
