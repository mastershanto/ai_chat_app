import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_app_bar.dart';
import '../widgets/chat_message_list.dart';
import '../widgets/message_input_widget.dart';
import '../widgets/empty_chat_state.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load chats on app start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatNotifierProvider.notifier).loadChats();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatNotifierProvider);
    final chatNotifier = ref.read(chatNotifierProvider.notifier);

    return Scaffold(
      appBar: ChatAppBar(
        onNewChat: () => chatNotifier.createNewChat(),
        chats: chatState.chats,
        currentChat: chatState.currentChat,
        onChatSelected: (chat) => chatNotifier.selectChat(chat.id),
        onChatDeleted: (chat) => chatNotifier.deleteChat(chat.id),
      ),
      body: Column(
        children: [
          // Chat messages area
          Expanded(
            child: chatState.currentChat == null
                ? const EmptyChatState()
                : ChatMessageList(
                    chat: chatState.currentChat!,
                    isLoading: chatState.isSendingMessage,
                  ),
          ),

          // Message input
          MessageInputWidget(
            controller: _messageController,
            onSend: (message) {
              chatNotifier.sendMessage(message);
              _messageController.clear();
            },
            isLoading: chatState.isSendingMessage,
          ),
        ],
      ),
    );
  }
}
