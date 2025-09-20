import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../presentation/providers.dart';
import '../../../../core/domain/entities/chat.dart';
import '../../../../core/presentation/widgets/chat_message_list.dart';
import '../../../../core/presentation/widgets/message_input_widget.dart';
import '../../../../core/presentation/widgets/chat_app_bar.dart';
import '../../../../core/presentation/widgets/empty_chat_state.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatsAsync = ref.watch(chatNotifierProvider);
    final currentChatId = ref.watch(currentChatNotifierProvider);
    final isLoading = ref.watch(loadingNotifierProvider);
    final error = ref.watch(errorNotifierProvider);

    return Scaffold(
      appBar: ChatAppBar(
        onNewChat: () async {
          await ref.read(chatNotifierProvider.notifier).createNewChat();
          final newChats = ref.read(chatNotifierProvider).value;
          if (newChats?.isNotEmpty == true) {
            ref
                .read(currentChatNotifierProvider.notifier)
                .selectChat(newChats!.last.id);
          }
        },
        chats: chatsAsync.value ?? [],
        currentChat: currentChatId != null
            ? (chatsAsync.value ?? [])
                .where((c) => c.id == currentChatId)
                .firstOrNull
            : null,
        onChatSelected: (chat) {
          ref.read(currentChatNotifierProvider.notifier).selectChat(chat.id);
        },
        onChatDeleted: (chat) {
          ref.read(chatNotifierProvider.notifier).deleteChat(chat.id);
          if (currentChatId == chat.id) {
            ref.read(currentChatNotifierProvider.notifier).clearSelection();
          }
        },
      ),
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
                final currentChat = chats.firstWhere(
                  (chat) => chat.id == currentChatId,
                  orElse: () => Chat(
                    id: '',
                    title: 'New Chat',
                    messages: [],
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ),
                );

                if (currentChatId == null || currentChat.messages.isEmpty) {
                  return const EmptyChatState();
                }

                return ChatMessageList(
                  chat: currentChat,
                  isLoading: isLoading,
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
            controller: _messageController,
            isLoading: isLoading,
            onSend: (message) async {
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
            },
          ),
        ],
      ),
    );
  }
}
