import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pferdefluester_app/services/auth_service.dart';
import 'package:pferdefluester_app/services/chat_service.dart';
import 'package:pferdefluester_app/theme/app_theme.dart';
import 'package:pferdefluester_app/widgets/message_bubble.dart';
import 'package:pferdefluester_app/widgets/paw_overlay.dart';
import 'package:pferdefluester_app/widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with SingleTickerProviderStateMixin {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _chatService = ChatService();
  final _authService = AuthService();

  Timer? _typingTimer;

  late AnimationController _pawController;

  @override
  void initState() {
    super.initState();

    _pawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _pawController.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  /// 🧲 FIREBASE TYPING HANDLER
  void _handleTyping(String text) {
    final typing = text.isNotEmpty;

    _chatService.setTyping(typing);

    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () {
      _chatService.setTyping(false);
    });
  }

  Future<void> setTyping(bool isTyping) async {
    // 🐾 FIREBASE TYPING STATUS UPDATEN
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('typing').doc(user.uid).set({
      'isTyping': isTyping,
      'name': user.email ?? 'Unbekannt',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _sendMessage() async {
    // ✉️ NACHRICHT SENDEN
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();
    _chatService.setTyping(false);

    await _chatService.sendMessage(text);
    // Sofort nach unten scrollen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      // Scroll nach unten
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/app_icon.png',
              width: 32,
              height: 32,
            ),
            const SizedBox(width: 8),
            const Text('Pferdegeflüster'),
          ],
        ),
        backgroundColor: AppTheme.primary,
        actions: [
          IconButton(
            onPressed: () => _authService.signOut(),
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          /// 💬 CHAT + 🧲 OVERLAY
          Expanded(
            child: Stack(
              children: [
                /// CHAT LISTE
                StreamBuilder<QuerySnapshot>(
                  stream: _chatService.getMessages(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return const Center(child: Text('Fehler beim Laden'));
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text('Noch keine Nachrichten'),
                      );
                    }
                    final messages = snapshot.data!.docs
                      ..sort((a, b) {
                        final aTime =
                            (a.data() as Map)['createdAt'] as Timestamp?;
                        final bTime =
                            (b.data() as Map)['createdAt'] as Timestamp?;
                        if (aTime == null) return 1;
                        if (bTime == null) return -1;
                        return aTime.compareTo(bTime);
                      });
                    // Nach dem Sortieren automatisch nach unten scrollen
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_scrollController.hasClients) {
                        _scrollController.jumpTo(
                          _scrollController.position.maxScrollExtent,
                        );
                      }
                    });
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final data =
                            messages[index].data() as Map<String, dynamic>;
                        final isMe = data['senderUid'] == currentUid;
                        final timestamp = data['createdAt'] as Timestamp?;
                        final time = timestamp != null
                            ? _formatTime(timestamp.toDate())
                            : '';
                        return MessageBubble(
                          text: data['text'] ?? '',
                          senderName: data['senderName'] ?? 'Unbekannt',
                          isMe: isMe,
                          time: time,
                        );
                      },
                    );
                  },
                ),

                /// 🧲 HUFEISEN ÜBER CHAT
                PawOverlay(
                  chatService: _chatService,
                  pawController: _pawController,
                ),
              ], // ← Ende Stack children
            ), // ← Ende Stack
          ), // ← Ende Expanded
          /// ✏️ "Jemand schreibt..."
          TypingIndicator(chatService: _chatService),

          /// INPUT
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  offset: const Offset(0, -2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    onChanged: _handleTyping,
                    decoration: InputDecoration(
                      hintText: 'Nachricht schreiben...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: AppTheme.primary,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
          // ← Ende Column children
          // ← Ende Column
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final hours = dateTime.hour.toString().padLeft(2, '0');
    final minutes = dateTime.minute.toString().padLeft(2, '0');
    return '$hours:$minutes';
  }
}
