import 'package:flutter/material.dart';
import '../models/chat.dart';
import '../services/api_service.dart';

class ChatProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Conversation> _conversations = [];
  Map<int, List<Message>> _messages = {};
  bool _isLoading = false;

  List<Conversation> get conversations => _conversations;
  bool get isLoading => _isLoading;

  List<Message> getMessages(int conversationId) => _messages[conversationId] ?? [];

  Future<void> fetchConversations() async {
    _isLoading = true;
    notifyListeners();

    try {
      final List data = await _apiService.getConversations();
      _conversations = data.map((e) => Conversation.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error fetching conversations: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchMessages(int conversationId) async {
    try {
      final List data = await _apiService.getMessages(conversationId);
      _messages[conversationId] = data.map((e) => Message.fromJson(e)).toList();
      notifyListeners();
      
      // Optionally mark as read
      await _apiService.markMessagesRead(conversationId);
    } catch (e) {
      debugPrint('Error fetching messages: $e');
    }
  }

  Future<bool> sendMessage(int conversationId, String text) async {
    try {
      final success = await _apiService.sendMessage(conversationId, text);
      if (success) {
        await fetchMessages(conversationId);
        return true;
      }
    } catch (e) {
      debugPrint('Error sending message: $e');
    }
    return false;
  }
}
