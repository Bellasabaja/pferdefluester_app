import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pferdefluester_app/services/chat_service.dart';

/// 💬 Zeigt an wenn jemand schreibt
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({
    super.key,
    required this.chatService,
  });

  final ChatService chatService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: chatService.getTypingUsers(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final currentUid = FirebaseAuth.instance.currentUser?.uid;

        final users = snapshot.data!.docs.where((doc) {
          return doc.id != currentUid;
        }).toList();

        if (users.isEmpty) return const SizedBox.shrink();

        return Container(
          height: 30,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            users.length == 1
                ? "Jemand schreibt..."
                : "${users.length} Nutzer schreiben...",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        );
      },
    );
  }
}

