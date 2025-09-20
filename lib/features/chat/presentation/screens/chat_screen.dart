import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../presentation/providers.dart';
import '../widgets/chat_message_list.dart';
import '../widgets/message_input_widget.dart';
import '../widgets/chat_app_bar.dart';
import '../widgets/empty_chat_state.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatsAsync = ref.watch(chatNotifierProvider);
    final currentChatId = ref.watch(currentChatNotifierProvider);
    final messages = ref.watch(currentChatMessagesProvider);
    final isLoading = ref.watch(loadingNotifierProvider);
    final error = ref.watch(errorNotifierProvider);

    return Scaffold(
      appBar: const ChatAppBar(),
      body: Column(
        children: [
          // Error banner
          if (error != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Theme.of(context).colorScheme.error,
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.onError,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onError,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        ref.read(errorNotifierProvider.notifier).clearError(),
                    icon: Icon(
                      Icons.close,
                      color: Theme.of(context).colorScheme.onError,
                    ),
                  ),
                ],
              ),
            ),

          // Main content
          Expanded(
            child: chatsAsync.when(
              data: (chats) {
                if (currentChatId == null || messages.isEmpty) {
                  return EmptyChatState(
                    onCreateChat: () async {
                      await ref
                          .read(chatNotifierProvider.notifier)
                          .createNewChat();
                      final newChats = ref.read(chatNotifierProvider).value;
                      if (newChats?.isNotEmpty == true) {
                        ref
                            .read(currentChatNotifierProvider.notifier)
                            .selectChat(newChats!.last.id);
                      }
                    },
                    onSendMessage: (message) async {
                      if (currentChatId == null) {
                        // Create new chat first
                        await ref
                            .read(chatNotifierProvider.notifier)
                            .createNewChat();
                        final newChats = ref.read(chatNotifierProvider).value;
                        if (newChats?.isNotEmpty == true) {
                          final newChatId = newChats!.last.id;
                          ref
                              .read(currentChatNotifierProvider.notifier)
                              .selectChat(newChatId);
                          await ref
                              .read(chatNotifierProvider.notifier)
                              .sendMessage(newChatId, message);
                        }
                      } else {
                        await ref
                            .read(chatNotifierProvider.notifier)
                            .sendMessage(currentChatId, message);
                      }
                      _scrollToBottom();
                    },
                  );
                }

                return ChatMessageList(
                  messages: messages,
                  scrollController: _scrollController,
                  onDeleteMessage: (messageId) {
                    // TODO: Implement delete message
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Something went wrong',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          ref.read(chatNotifierProvider.notifier).refresh(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Message input
          MessageInputWidget(
            isLoading: isLoading,
            onSendMessage: (message) async {
              if (currentChatId == null) {
                // Create new chat first
                await ref.read(chatNotifierProvider.notifier).createNewChat();
                final newChats = ref.read(chatNotifierProvider).value;
                if (newChats?.isNotEmpty == true) {
                  final newChatId = newChats!.last.id;
                  ref
                      .read(currentChatNotifierProvider.notifier)
                      .selectChat(newChatId);
                  await ref
                      .read(chatNotifierProvider.notifier)
                      .sendMessage(newChatId, message);
                }
              } else {
                await ref
                    .read(chatNotifierProvider.notifier)
                    .sendMessage(currentChatId, message);
              }
              _scrollToBottom();
            },
          ),
        ],
      ),
    );
  }
}
