import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class AIService {
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';

  // Replace with your actual API key or implement secure storage
  static const String _apiKey = 'your-api-key-here';

  static Future<String> sendMessage(String message) async {
    if (_apiKey == 'your-api-key-here') {
      // Simulate AI response for demo purposes
      await Future.delayed(const Duration(seconds: 1));
      return _generateDemoResponse(message);
    }

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'user',
              'content': message,
            }
          ],
          'max_tokens': 150,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].trim();
      } else {
        throw Exception('Failed to get AI response: ${response.statusCode}');
      }
    } catch (e) {
      if (e is SocketException) {
        throw Exception('No internet connection. Please check your network.');
      } else {
        throw Exception('Error communicating with AI service: $e');
      }
    }
  }

  static String _generateDemoResponse(String message) {
    final responses = [
      "That's an interesting question! Let me think about that...",
      "I understand what you're asking. Here's my perspective on that:",
      "Thanks for sharing that with me. I'd be happy to help!",
      "That's a great point. Let me provide some insights:",
      "I appreciate you bringing this up. Here's what I think:",
      "That's something worth exploring. From my understanding:",
      "I can definitely help with that. Here's my response:",
    ];

    final randomResponse =
        responses[DateTime.now().millisecond % responses.length];

    if (message.toLowerCase().contains('hello') ||
        message.toLowerCase().contains('hi')) {
      return "Hello! It's great to meet you. How can I assist you today?";
    } else if (message.toLowerCase().contains('how are you')) {
      return "I'm doing well, thank you for asking! I'm here and ready to help with whatever you need.";
    } else if (message.toLowerCase().contains('weather')) {
      return "I don't have access to real-time weather data, but I'd recommend checking a reliable weather app or website for the most current conditions in your area.";
    } else if (message.toLowerCase().contains('time')) {
      return "I don't have access to the current time, but you can check your device's clock or ask your device's built-in assistant.";
    } else {
      return "$randomResponse This is a demo response since no API key is configured. In a real implementation, this would be powered by a proper AI service.";
    }
  }
}
