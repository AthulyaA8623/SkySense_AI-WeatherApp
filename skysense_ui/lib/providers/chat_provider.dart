import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message.dart';

class ChatState {
  final String sessionId;
  final List<ChatMessage> messages;

  ChatState({
    required this.sessionId,
    required this.messages,
  });

  ChatState copyWith({
    String? sessionId,
    List<ChatMessage>? messages,
  }) {
    return ChatState(
      sessionId: sessionId ?? this.sessionId,
      messages: messages ?? this.messages,
    );
  }
}

class ChatNotifier extends Notifier<ChatState> {
  @override
  ChatState build() {
    return ChatState(
      sessionId: DateTime.now().millisecondsSinceEpoch.toString(),
      messages: [
        ChatMessage(
          text: 'Hi! I\'m your AI weather assistant. Ask me anything about the weather!',
          isUser: false,
          timestamp: DateTime.now(),
        ),
      ],
    );
  }

  void addMessage(ChatMessage message) {
    state = state.copyWith(
      messages: [...state.messages, message],
    );
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(() {
  return ChatNotifier();
});
