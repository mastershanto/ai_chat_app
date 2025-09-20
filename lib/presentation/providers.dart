import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../core/domain/entities/chat.dart';
import '../core/domain/entities/message.dart';
import '../core/domain/usecases/chat_usecases.dart';
import '../core/domain/usecases/send_message_to_ai.dart';
import '../injection.dart';

part 'providers.g.dart';

// Use Cases Providers
@riverpod
GetAllChats getAllChats(GetAllChatsRef ref) => getIt<GetAllChats>();

@riverpod
CreateChat createChat(CreateChatRef ref) => getIt<CreateChat>();

@riverpod
AddMessageToChat addMessageToChat(AddMessageToChatRef ref) =>
    getIt<AddMessageToChat>();

@riverpod
SendMessageToAI sendMessageToAI(SendMessageToAIRef ref) =>
    getIt<SendMessageToAI>();

@riverpod
WatchChats watchChats(WatchChatsRef ref) => getIt<WatchChats>();

// Chat State Management
@riverpod
class ChatNotifier extends _$ChatNotifier {
  @override
  Future<List<Chat>> build() async {
    final getAllChatsUseCase = ref.read(getAllChatsProvider);
    final result = await getAllChatsUseCase.call();

    return result.fold(
      (failure) => throw Exception(failure.displayMessage),
      (chats) => chats,
    );
  }

  Future<void> createNewChat({String? title}) async {
    final createChatUseCase = ref.read(createChatProvider);
    final result = await createChatUseCase.call(CreateChatParams(title: title));

    result.fold(
      (failure) => throw Exception(failure.displayMessage),
      (chat) {
        state = AsyncValue.data([...state.value ?? [], chat]);
      },
    );
  }

  Future<void> sendMessage(String chatId, String content) async {
    final addMessageUseCase = ref.read(addMessageToChatProvider);
    final sendMessageUseCase = ref.read(sendMessageToAIProvider);

    // Create user message
    final userMessage = Message.user(content: content);

    // Add user message to chat
    final addResult = await addMessageUseCase.call(
      AddMessageToChatParams(chatId: chatId, message: userMessage),
    );

    await addResult.fold(
      (failure) async => throw Exception(failure.displayMessage),
      (updatedChat) async {
        // Update state with user message
        final currentChats = state.value ?? [];
        final updatedChats = currentChats.map((chat) {
          return chat.id == chatId ? updatedChat : chat;
        }).toList();
        state = AsyncValue.data(updatedChats);

        // Send to AI
        final aiResult = await sendMessageUseCase.call(
          SendMessageParams(
            message: userMessage,
            context: updatedChat.messages,
          ),
        );

        aiResult.fold(
          (failure) => throw Exception(failure.displayMessage),
          (aiMessage) async {
            // Add AI response to chat
            final aiAddResult = await addMessageUseCase.call(
              AddMessageToChatParams(chatId: chatId, message: aiMessage),
            );

            aiAddResult.fold(
              (failure) => throw Exception(failure.displayMessage),
              (finalChat) {
                final finalChats = updatedChats.map((chat) {
                  return chat.id == chatId ? finalChat : chat;
                }).toList();
                state = AsyncValue.data(finalChats);
              },
            );
          },
        );
      },
    );
  }

  Future<void> deleteChat(String chatId) async {
    final currentChats = state.value ?? [];
    final updatedChats =
        currentChats.where((chat) => chat.id != chatId).toList();
    state = AsyncValue.data(updatedChats);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final getAllChatsUseCase = ref.read(getAllChatsProvider);
    final result = await getAllChatsUseCase.call();

    state = result.fold(
      (failure) => AsyncValue.error(failure.displayMessage, StackTrace.current),
      (chats) => AsyncValue.data(chats),
    );
  }
}

// Current Chat Provider
@riverpod
class CurrentChatNotifier extends _$CurrentChatNotifier {
  @override
  String? build() => null;

  void selectChat(String chatId) {
    state = chatId;
  }

  void clearSelection() {
    state = null;
  }
}

// Messages Provider for current chat
@riverpod
List<Message> currentChatMessages(CurrentChatMessagesRef ref) {
  final currentChatId = ref.watch(currentChatNotifierProvider);
  final chats = ref.watch(chatNotifierProvider);

  if (currentChatId == null) return [];

  return chats.when(
    data: (chatList) {
      final chat = chatList.firstWhere(
        (c) => c.id == currentChatId,
        orElse: () => Chat.create(),
      );
      return chat.messages;
    },
    loading: () => [],
    error: (_, __) => [],
  );
}

// Loading states
@riverpod
class LoadingNotifier extends _$LoadingNotifier {
  @override
  bool build() => false;

  void setLoading(bool isLoading) {
    state = isLoading;
  }
}

// Error handling
@riverpod
class ErrorNotifier extends _$ErrorNotifier {
  @override
  String? build() => null;

  void setError(String? error) {
    state = error;
  }

  void clearError() {
    state = null;
  }
}
