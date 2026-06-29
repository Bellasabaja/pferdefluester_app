import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pferdefluester_app/services/chat_service.dart';
import 'package:pferdefluester_app/widgets/paw_animation.dart';

/// 🐾 Zeigt Pfotenabdrücke wenn jemand schreibt
class PawOverlay extends StatelessWidget {
  const PawOverlay({
    super.key,
    required this.chatService,
    required this.pawController,
  });

  final ChatService chatService;
  final AnimationController pawController;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: chatService.getTypingUsers(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        final currentUid = FirebaseAuth.instance.currentUser?.uid;

        final typingUsers = snapshot.data!.docs.where((doc) {
          return doc.id != currentUid;
        }).toList();

        if (typingUsers.isEmpty) return const SizedBox.shrink();

        return Positioned.fill(
          child: IgnorePointer(
            child: Padding(
              padding: const EdgeInsets.only(top: 80),
              child: Row(
                children: List.generate(
                  4,
                  (i) => PawAnimation(
                    pawController: pawController,
                    index: i,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
