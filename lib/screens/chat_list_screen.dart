import 'package:flutter/material.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _chatTile("Rajesh Patil", "Tomatoes", "When can I pick up?"),
        _chatTile("Sunita Devi", "Wheat", "Price negotiable?"),
        _chatTile("Amit Sharma", "Capsicum", "Available tomorrow?"),
      ],
    );
  }

  Widget _chatTile(String name, String crop, String lastMsg) {
    return ListTile(
      leading: CircleAvatar(backgroundColor: Colors.green, child: Text(name[0], style: const TextStyle(color: Colors.white))),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text("$crop • $lastMsg"),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {},
    );
  }
}