import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_fundi/features/chat/models/chat_model.dart';
import 'package:flutter/foundation.dart'; // For debugPrint

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Start or Get existing chat
  Future<String> startChat(String currentUserId, String otherUserId) async {
    try {
      // Check for existing chat (simple implementation: checking both combinations or using a composite key)
      // For scalability, we usually query where array-contains 'currentUserId', then filter client-side or use composite keys.
      // Better approach for 1-on-1: deterministic ID using sorted UIDs.
      final List<String> ids = [currentUserId, otherUserId]..sort();
      final String chatId = ids.join('_');

      final chatDoc = await _firestore.collection('chats').doc(chatId).get();

      if (!chatDoc.exists) {
        await _firestore.collection('chats').doc(chatId).set({
          'chatId': chatId,
          'participants': [currentUserId, otherUserId],
          'lastMessage': '',
          'lastMessageTime': FieldValue.serverTimestamp(),
        });
      }
      return chatId;
    } catch (e) {
      debugPrint('Error starting chat: $e');
      rethrow;
    }
  }

  Stream<List<Chat>> getUserChats(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Chat.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<Message>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Message.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> sendMessage(String chatId, String senderId, String text) async {
    if (text.trim().isEmpty) return;

    final messageData = {
      'senderId': senderId,
      'text': text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
      'type': 'text',
    };

    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add(messageData);

    // Update last message
    await _firestore.collection('chats').doc(chatId).update({
      'lastMessage': text.trim(),
      'lastMessageTime': FieldValue.serverTimestamp(),
    });
  }
}
