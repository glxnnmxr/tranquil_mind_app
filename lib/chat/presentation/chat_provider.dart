import 'package:flutter/material.dart';
import 'package:tranquil/models/message.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatProvider with ChangeNotifier {
  //messages
  final List<Message> _messages = [];
  bool _isLoading = false;

  //getters
  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;

  ChatProvider() {
    loadMessages();
  }

  //add a message to the chat
  void addMessage(Message message) {
    _messages.add(message);
    notifyListeners();
  }

  //clear all messages and saved chat messages
  Future<void> clearConversation() async {
    _messages.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('chat_messages');
  }

  //save all messages (user and AI)
  Future<void> saveMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final allMessages =
        _messages
            .map(
              (msg) => {
                'content': msg.content,
                'timestamp': msg.timestamp.toIso8601String(),
                'isUser': msg.isUser,
              },
            )
            .toList();
    prefs.setString('chat_messages', jsonEncode(allMessages));
  }

  //load all messages (user and AI)
  Future<void> loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('chat_messages');
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _messages.clear();
      for (var msg in decoded) {
        _messages.add(
          Message(
            content: msg['content'],
            isUser: msg['isUser'],
            timestamp: DateTime.parse(msg['timestamp']),
          ),
        );
      }
      notifyListeners();
    }
  }

  //openRouter API endpoint and key
  static const String openRouterApiUrl =
      'https://openrouter.ai/api/v1/chat/completions';
  static const String openRouterApiKey =
      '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';

  Future<String> getOpenRouterResponse(String userMessage) async {
    final response = await http.post(
      Uri.parse(openRouterApiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $openRouterApiKey',
      },
      body: jsonEncode({
        'model': 'openai/gpt-3.5-turbo',
        'messages': [
          {'role': 'user', 'content': userMessage},
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    } else {
      print('OpenRouter error: \\${response.statusCode} - \\${response.body}');
      throw Exception('OpenRouter error: \\${response.body}');
    }
  }

  //chatbot for student mental health using OpenRouter
  Future<void> sendMessage(String content) async {
    print('User sent: ' + content);
    if (content.trim().isEmpty) return;

    //add user message
    final userMessage = Message(
      content: content,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMessage);
    _isLoading = true;
    notifyListeners();
    await saveMessages();

    //typing animation message
    final typingMessage = Message(
      content: 'Bot is typing...',
      isUser: false,
      timestamp: DateTime.now(),
    );
    _messages.add(typingMessage);
    notifyListeners();

    //simulate thinking delay
    await Future.delayed(Duration(milliseconds: 1200));

    //remove typing message
    _messages.remove(typingMessage);

    //API response
    String response;
    try {
      response = await getOpenRouterResponse(content);
    } catch (e) {
      response = 'Sorry, I could not get a response. Please try again later.';
    }

    final responseMessage = Message(
      content: response,
      isUser: false,
      timestamp: DateTime.now(),
    );
    _messages.add(responseMessage);
    _isLoading = false;
    notifyListeners();
  }
}
