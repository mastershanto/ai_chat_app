import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/domain/entities/chat.dart';
import '../core/domain/entities/message.dart';

// Simple state providers without complex dependencies
final chatNotifierProvider =
    AsyncNotifierProvider<ChatNotifier, List<Chat>>(() => ChatNotifier());

final currentChatNotifierProvider =
    NotifierProvider<CurrentChatNotifier, String?>(() => CurrentChatNotifier());

final loadingNotifierProvider =
    NotifierProvider<LoadingNotifier, bool>(() => LoadingNotifier());

final errorNotifierProvider =
    NotifierProvider<ErrorNotifier, String?>(() => ErrorNotifier());

// Messages provider for current chat
final currentChatMessagesProvider = Provider<List<Message>>((ref) {
  final currentChatId = ref.watch(currentChatNotifierProvider);
  final chats = ref.watch(chatNotifierProvider);

  if (currentChatId == null) return [];

  return chats.when(
    data: (chatList) {
      final chat = chatList.where((c) => c.id == currentChatId).firstOrNull;
      return chat?.messages ?? [];
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Chat State Management
class ChatNotifier extends AsyncNotifier<List<Chat>> {
  @override
  Future<List<Chat>> build() async {
    // Return empty list for now - can be implemented with actual repository later
    return [];
  }

  Future<void> createNewChat({String? title}) async {
    try {
      final newChat = Chat.create(title: title ?? 'New Chat');
      final currentChats = state.value ?? [];
      state = AsyncValue.data([...currentChats, newChat]);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> sendMessage(String chatId, String content) async {
    try {
      final currentChats = state.value ?? [];
      final chatIndex = currentChats.indexWhere((chat) => chat.id == chatId);

      if (chatIndex == -1) return;

      // Create user message
      final userMessage = Message.user(content: content);

      // Add user message to chat
      final updatedChat = currentChats[chatIndex].copyWith(
        messages: [...currentChats[chatIndex].messages, userMessage],
        updatedAt: DateTime.now(),
      );

      final updatedChats = [...currentChats];
      updatedChats[chatIndex] = updatedChat;
      state = AsyncValue.data(updatedChats);

      // Simulate AI response after a delay
      await Future.delayed(const Duration(seconds: 1));

      final aiMessage =
          Message.ai(content: "This is a simulated AI response to: $content");

      final finalChat = updatedChat.copyWith(
        messages: [...updatedChat.messages, aiMessage],
        updatedAt: DateTime.now(),
      );

      updatedChats[chatIndex] = finalChat;
      state = AsyncValue.data(updatedChats);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deleteChat(String chatId) async {
    try {
      final currentChats = state.value ?? [];
      final updatedChats =
          currentChats.where((chat) => chat.id != chatId).toList();
      state = AsyncValue.data(updatedChats);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      // Simulate loading
      await Future.delayed(const Duration(milliseconds: 500));
      state = AsyncValue.data(state.value ?? []);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

// Current Chat Provider
class CurrentChatNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void selectChat(String chatId) {
    state = chatId;
  }

  void clearSelection() {
    state = null;
  }
}

// Loading states
class LoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setLoading(bool isLoading) {
    state = isLoading;
  }
}

// Error handling
class ErrorNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setError(String? error) {
    state = error;
  }

  void clearError() {
    state = null;
  }
}
