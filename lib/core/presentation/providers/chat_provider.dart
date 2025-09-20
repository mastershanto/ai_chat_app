import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

import '../../domain/entities/chat.dart';
import '../../domain/entities/message.dart';
import '../../domain/failures/failures.dart';
import '../../domain/usecases/chat_usecases.dart';
import '../../domain/usecases/ai_usecases.dart';
import '../../domain/usecases/base_usecase.dart';
import '../dependency_injection/dependency_injection.dart';

class ChatState {
  final List<Chat> chats;
  final Chat? currentChat;
  final bool isLoading;
  final bool isSendingMessage;
  final Failure? error;

  const ChatState({
    this.chats = const [],
    this.currentChat,
    this.isLoading = false,
    this.isSendingMessage = false,
    this.error,
  });

  ChatState copyWith({
    List<Chat>? chats,
    Chat? currentChat,
    bool? isLoading,
    bool? isSendingMessage,
    Failure? error,
    bool clearError = false,
    bool clearCurrentChat = false,
  }) {
    return ChatState(
      chats: chats ?? this.chats,
      currentChat: clearCurrentChat ? null : (currentChat ?? this.currentChat),
      isLoading: isLoading ?? this.isLoading,
      isSendingMessage: isSendingMessage ?? this.isSendingMessage,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final GetAllChats _getAllChats;
  final CreateChat _createChat;
  final DeleteChat _deleteChat;
  final GetChat _getChat;
  final SendMessage _sendMessage;

  late final BehaviorSubject<List<Chat>> _chatsSubject;
  late final BehaviorSubject<Chat?> _currentChatSubject;

  ChatNotifier({
    required GetAllChats getAllChats,
    required CreateChat createChat,
    required DeleteChat deleteChat,
    required GetChat getChat,
    required SendMessage sendMessage,
  })  : _getAllChats = getAllChats,
        _createChat = createChat,
        _deleteChat = deleteChat,
        _getChat = getChat,
        _sendMessage = sendMessage,
        super(const ChatState()) {
    _chatsSubject = BehaviorSubject<List<Chat>>.seeded([]);
    _currentChatSubject = BehaviorSubject<Chat?>.seeded(null);
    _initializeStreams();
    loadChats();
  }

  void _initializeStreams() {
    _chatsSubject.listen((chats) {
      state = state.copyWith(chats: chats);
    });

    _currentChatSubject.listen((chat) {
      state = state.copyWith(currentChat: chat);
    });
  }

  Stream<List<Chat>> get chatsStream => _chatsSubject.stream;
  Stream<Chat?> get currentChatStream => _currentChatSubject.stream;

  Future<void> loadChats() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _getAllChats(NoParams());
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure,
      ),
      (chats) {
        _chatsSubject.add(chats);
        state = state.copyWith(isLoading: false, clearError: true);
      },
    );
  }

  Future<void> createNewChat({String? title}) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _createChat(CreateChatParams(title: title));
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure,
      ),
      (chat) {
        final updatedChats = [chat, ...state.chats];
        _chatsSubject.add(updatedChats);
        _currentChatSubject.add(chat);
        state = state.copyWith(isLoading: false, clearError: true);
      },
    );
  }

  Future<void> selectChat(String chatId) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _getChat(GetChatParams(chatId: chatId));
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure,
      ),
      (chat) {
        _currentChatSubject.add(chat);
        state = state.copyWith(isLoading: false, clearError: true);
      },
    );
  }

  Future<void> deleteChat(String chatId) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _deleteChat(DeleteChatParams(chatId: chatId));
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure,
      ),
      (_) {
        final updatedChats =
            state.chats.where((chat) => chat.id != chatId).toList();
        _chatsSubject.add(updatedChats);

        if (state.currentChat?.id == chatId) {
          _currentChatSubject.add(null);
        }

        state = state.copyWith(isLoading: false, clearError: true);
      },
    );
  }

  Future<void> sendMessage(String content) async {
    if (state.currentChat == null) {
      await createNewChat();
    }

    final currentChat = state.currentChat;
    if (currentChat == null) return;

    state = state.copyWith(isSendingMessage: true, clearError: true);

    // Add user message
    final userMessage = Message.user(content: content);

    var updatedChat = currentChat.addMessage(userMessage);
    _currentChatSubject.add(updatedChat);

    // Send message to AI
    final result = await _sendMessage(SendMessageParams(
      chatId: currentChat.id,
      content: content,
      context: currentChat.messages,
    ));

    result.fold(
      (failure) {
        // Remove the user message on failure
        updatedChat = updatedChat.removeMessage(userMessage.id);
        _currentChatSubject.add(updatedChat);
        state = state.copyWith(
          isSendingMessage: false,
          error: failure,
        );
      },
      (aiMessage) {
        // Add AI response
        updatedChat = updatedChat.addMessage(aiMessage);
        _currentChatSubject.add(updatedChat);

        // Update chats list
        final updatedChats = state.chats
            .map((chat) => chat.id == updatedChat.id ? updatedChat : chat)
            .toList();
        _chatsSubject.add(updatedChats);

        state = state.copyWith(isSendingMessage: false, clearError: true);
      },
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  @override
  void dispose() {
    _chatsSubject.close();
    _currentChatSubject.close();
    super.dispose();
  }
}

// Providers
final chatNotifierProvider =
    StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(
    getAllChats: getIt<GetAllChats>(),
    createChat: getIt<CreateChat>(),
    deleteChat: getIt<DeleteChat>(),
    getChat: getIt<GetChat>(),
    sendMessage: getIt<SendMessage>(),
  );
});

final chatsStreamProvider = StreamProvider<List<Chat>>((ref) {
  final chatNotifier = ref.watch(chatNotifierProvider.notifier);
  return chatNotifier.chatsStream;
});

final currentChatStreamProvider = StreamProvider<Chat?>((ref) {
  final chatNotifier = ref.watch(chatNotifierProvider.notifier);
  return chatNotifier.currentChatStream;
});

final chatStateProvider = Provider<ChatState>((ref) {
  return ref.watch(chatNotifierProvider);
});

final isLoadingProvider = Provider<bool>((ref) {
  return ref.watch(chatNotifierProvider).isLoading;
});

final isSendingMessageProvider = Provider<bool>((ref) {
  return ref.watch(chatNotifierProvider).isSendingMessage;
});

final chatErrorProvider = Provider<Failure?>((ref) {
  return ref.watch(chatNotifierProvider).error;
});
