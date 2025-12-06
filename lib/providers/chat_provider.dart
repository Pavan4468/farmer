import 'package:flutter/material.dart';

class ChatMessage {
  final String senderId;
  final String text;
  final DateTime time;

  ChatMessage({required this.senderId, required this.text, required this.time});
}

class ChatProvider with ChangeNotifier {
  final Map<String, List<ChatMessage>> _chats = {};

  List<ChatMessage> getMessages(String chatId) => _chats[chatId] ?? [];

  void sendMessage(String chatId, String senderId, String text) {
    final msg = ChatMessage(senderId: senderId, text: text, time: DateTime.now());
    _chats.putIfAbsent(chatId, () => []).add(msg);
    notifyListeners();
  }
}