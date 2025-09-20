import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_chat_app/models/chat_message.dart';
import 'package:ai_chat_app/services/ai_service.dart';

class ChatProvider with ChangeNotifier {
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ChatProvider() {
    _loadMessages();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );

    _messages.add(userMessage);
    _error = null;
    notifyListeners();

    // Save messages after adding user message
    await _saveMessages();

    // Show loading state
    _isLoading = true;
    notifyListeners();

    try {
      final aiResponse = await AIService.sendMessage(text);

      final aiMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: aiResponse,
        isUser: false,
        timestamp: DateTime.now(),
      );

      _messages.add(aiMessage);
      await _saveMessages();
    } catch (e) {
      _error = e.toString();

      // Add error message
      final errorMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: "Sorry, I couldn't process your message. Please try again.",
        isUser: false,
        timestamp: DateTime.now(),
        status: MessageStatus.error,
      );

      _messages.add(errorMessage);
      await _saveMessages();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearChat() async {
    _messages.clear();
    _error = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('chat_messages');
  }

  Future<void> deleteMessage(String messageId) async {
    _messages.removeWhere((message) => message.id == messageId);
    notifyListeners();
    await _saveMessages();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> _saveMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesJson =
          _messages.map((message) => message.toJson()).toList();
      await prefs.setString('chat_messages', jsonEncode(messagesJson));
    } catch (e) {
      if (kDebugMode) {
        print('Error saving messages: $e');
      }
    }
  }

  Future<void> _loadMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesString = prefs.getString('chat_messages');

      if (messagesString != null) {
        final messagesJson = jsonDecode(messagesString) as List;
        _messages =
            messagesJson.map((json) => ChatMessage.fromJson(json)).toList();
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading messages: $e');
      }
    }
  }
}
