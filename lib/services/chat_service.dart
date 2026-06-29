import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<QuerySnapshot> getMessages() {
    return _firestore.collection('messages').snapshots();
  }

  Future<String?> sendMessage(String text) async {
    if (text.trim().isEmpty) return null;

    final user = _auth.currentUser;
    if (user == null) return 'Nicht eingeloggt.';

    try {
      await _firestore.collection('messages').add({
        'text': text.trim(),
        'senderUid': user.uid,
        'senderName': user.displayName ?? 'Unbekannt',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null;
    } catch (e) {
      return 'Nachricht konnte nicht gesendet werden.';
    }
  }

  // Typing-Status setzen
  Future<void> setTyping(bool isTyping) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('typing').doc(user.uid).set({
      'isTyping': isTyping,
      'userName': user.displayName ?? 'Unbekannt',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Typing-User beobachten
  Stream<QuerySnapshot> getTypingUsers() {
    return _firestore
        .collection('typing')
        .where('isTyping', isEqualTo: true)
        .snapshots();
  }
}
