import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

class Message extends Equatable {
  final String id;
  final String content;
  final MessageType type;
  final MessageStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  const Message({
    required this.id,
    required this.content,
    required this.type,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  factory Message.user({
    required String content,
    Map<String, dynamic>? metadata,
  }) =>
      Message(
        id: const Uuid().v4(),
        content: content,
        type: MessageType.user,
        status: MessageStatus.sent,
        createdAt: DateTime.now(),
        metadata: metadata,
      );

  factory Message.ai({
    required String content,
    Map<String, dynamic>? metadata,
  }) =>
      Message(
        id: const Uuid().v4(),
        content: content,
        type: MessageType.ai,
        status: MessageStatus.sent,
        createdAt: DateTime.now(),
        metadata: metadata,
      );

  factory Message.system({
    required String content,
    Map<String, dynamic>? metadata,
  }) =>
      Message(
        id: const Uuid().v4(),
        content: content,
        type: MessageType.system,
        status: MessageStatus.sent,
        createdAt: DateTime.now(),
        metadata: metadata,
      );

  Message copyWith({
    String? id,
    String? content,
    MessageType? type,
    MessageStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return Message(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props =>
      [id, content, type, status, createdAt, updatedAt, metadata];
}

enum MessageType {
  user,
  ai,
  system,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  failed,
}
