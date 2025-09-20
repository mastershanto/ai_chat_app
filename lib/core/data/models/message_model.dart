import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/message.dart';

part 'message_model.g.dart';

@JsonSerializable()
class MessageModel {
  final String id;
  final String content;
  final String type;
  final String status;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  const MessageModel({
    required this.id,
    required this.content,
    required this.type,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);
  Map<String, dynamic> toJson() => _$MessageModelToJson(this);

  factory MessageModel.fromEntity(Message message) {
    return MessageModel(
      id: message.id,
      content: message.content,
      type: message.type.when(
        user: () => 'user',
        ai: () => 'ai',
        system: () => 'system',
      ),
      status: message.status.when(
        sending: () => 'sending',
        sent: () => 'sent',
        delivered: () => 'delivered',
        failed: () => 'failed',
      ),
      createdAt: message.createdAt,
      updatedAt: message.updatedAt,
      metadata: message.metadata,
    );
  }

  Message toEntity() {
    MessageType messageType;
    switch (type) {
      case 'user':
        messageType = const MessageType.user();
        break;
      case 'ai':
        messageType = const MessageType.ai();
        break;
      case 'system':
        messageType = const MessageType.system();
        break;
      default:
        messageType = const MessageType.user();
    }

    MessageStatus messageStatus;
    switch (status) {
      case 'sending':
        messageStatus = const MessageStatus.sending();
        break;
      case 'sent':
        messageStatus = const MessageStatus.sent();
        break;
      case 'delivered':
        messageStatus = const MessageStatus.delivered();
        break;
      case 'failed':
        messageStatus = const MessageStatus.failed();
        break;
      default:
        messageStatus = const MessageStatus.sent();
    }

    return Message(
      id: id,
      content: content,
      type: messageType,
      status: messageStatus,
      createdAt: createdAt,
      updatedAt: updatedAt,
      metadata: metadata,
    );
  }
}
