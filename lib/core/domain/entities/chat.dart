import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import 'message.dart';

class Chat extends Equatable {
  final String id;
  final String title;
  final List<Message> messages;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  const Chat({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  factory Chat.create({
    String? title,
    Map<String, dynamic>? metadata,
  }) =>
      Chat(
        id: const Uuid().v4(),
        title: title ?? 'New Chat',
        messages: [],
        createdAt: DateTime.now(),
        metadata: metadata,
      );

  Chat copyWith({
    String? id,
    String? title,
    List<Message>? messages,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return Chat(
      id: id ?? this.id,
      title: title ?? this.title,
      messages: messages ?? this.messages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  Chat addMessage(Message message) {
    return copyWith(
      messages: [...messages, message],
      updatedAt: DateTime.now(),
    );
  }

  Chat updateMessage(String messageId, Message updatedMessage) {
    final updatedMessages = messages.map((message) {
      return message.id == messageId ? updatedMessage : message;
    }).toList();

    return copyWith(
      messages: updatedMessages,
      updatedAt: DateTime.now(),
    );
  }

  Chat removeMessage(String messageId) {
    final filteredMessages =
        messages.where((message) => message.id != messageId).toList();

    return copyWith(
      messages: filteredMessages,
      updatedAt: DateTime.now(),
    );
  }

  Message? getMessageById(String messageId) {
    try {
      return messages.firstWhere((message) => message.id == messageId);
    } catch (e) {
      return null;
    }
  }

  List<Message> get userMessages =>
      messages.where((m) => m.type == MessageType.user).toList();

  List<Message> get aiMessages =>
      messages.where((m) => m.type == MessageType.ai).toList();

  bool get isEmpty => messages.isEmpty;

  bool get isNotEmpty => messages.isNotEmpty;

  int get messageCount => messages.length;

  Message? get lastMessage => messages.isNotEmpty ? messages.last : null;

  @override
  List<Object?> get props =>
      [id, title, messages, createdAt, updatedAt, metadata];
}
