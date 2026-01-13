import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:my_fundi/features/auth/providers/auth_provider.dart';
import 'package:my_fundi/features/chat/models/chat_model.dart';
import 'package:my_fundi/features/chat/services/chat_service.dart';
import 'package:my_fundi/shared/widgets/empty_state_widget.dart';
import 'package:intl/intl.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const Center(child: Text('Please login'));

    final chatService = ChatService();

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: StreamBuilder<List<Chat>>(
        stream: chatService.getUserChats(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return Center(child: Text('Error: ${snapshot.error}'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final chats = snapshot.data ?? [];

          if (chats.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.chat_bubble_outline,
              title: 'No Chats Yet',
              subtitle:
                  'Start a conversation with a Fundi to ask questions or book a job.',
            );
          }

          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              final otherId = chat.participants.firstWhere(
                (id) => id != user.uid,
                orElse: () => 'Unknown',
              );

              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text('Chat with $otherId'),
                subtitle: Text(
                  chat.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  DateFormat.jm().format(chat.lastMessageTime),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                onTap: () {
                  context.push('/chat/${chat.chatId}');
                },
              );
            },
          );
        },
      ),
    );
  }
}
