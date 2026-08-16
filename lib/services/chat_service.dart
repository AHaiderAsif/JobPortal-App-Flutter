import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String getChatRoomId(String user1, String user2) {
    List<String> ids = [user1, user2];
    ids.sort();
    return ids.join('_');
  }

  // Send Message - Har message par receiver ka unreadCount +1 increment hoga
  Future<void> sendMessage({
    required String currentUserId,
    required String currentUserName,
    required String receiverId,
    required String receiverName,
    required String message,
  }) async {
    if (message.trim().isEmpty) return;

    final String chatRoomId = getChatRoomId(currentUserId, receiverId);
    final DocumentReference chatRoomRef = _firestore.collection('chat_rooms').doc(chatRoomId);

    // 1. Save Message Document
    await chatRoomRef.collection('messages').add({
      'senderId': currentUserId,
      'receiverId': receiverId,
      'message': message.trim(),
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    // 2. Update Chat Room - Increment Receiver's Unread Count
    await chatRoomRef.set({
      'participants': [currentUserId, receiverId],
      'lastMessage': message.trim(),
      'lastMessageTime': FieldValue.serverTimestamp(),
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
      'participantNames': {
        currentUserId: currentUserName,
        receiverId: receiverName,
      },
      'unreadCount_$receiverId': FieldValue.increment(1), // 👈 Increment by 1 for every message
    }, SetOptions(merge: true));
  }

  // Mark Chat as Read - Chat open hone par count 0 ho jayega
  Future<void> markChatAsRead(String currentUserId, String receiverId) async {
    final String chatRoomId = getChatRoomId(currentUserId, receiverId);
    await _firestore.collection('chat_rooms').doc(chatRoomId).set({
      'unreadCount_$currentUserId': 0, // 👈 Reset count to 0
    }, SetOptions(merge: true));
  }

  // Stream Total Unread Messages Count across ALL chats for Bottom Navigation Bar
  Stream<int> getTotalUnreadMessagesCount(String userId) {
    return _firestore
        .collection('chat_rooms')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
          int totalUnread = 0;
          for (var doc in snapshot.docs) {
            final data = doc.data();
            final count = (data['unreadCount_$userId'] as num?)?.toInt() ?? 0;
            totalUnread += count;
          }
          return totalUnread;
        });
  }

  Stream<QuerySnapshot> getMessages(String currentUserId, String receiverId) {
    final String chatRoomId = getChatRoomId(currentUserId, receiverId);
    return _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot> getUserChatRooms(String userId) {
    return _firestore
        .collection('chat_rooms')
        .where('participants', arrayContains: userId)
        .snapshots();
  }
}