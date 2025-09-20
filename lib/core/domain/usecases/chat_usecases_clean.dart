import 'package:dartz/dartz.dart';
import '../entities/chat.dart';
import '../entities/message.dart';
import '../failures/failures.dart';
import '../repositories/chat_repository.dart';
import 'base_usecase.dart';

class GetAllChats implements UseCase<List<Chat>, NoParams> {
  final ChatRepository repository;

  GetAllChats(this.repository);

  @override
  Future<Either<Failure, List<Chat>>> call(NoParams params) async {
    return await repository.getAllChats();
  }
}

class GetChat implements UseCase<Chat?, GetChatParams> {
  final ChatRepository repository;

  GetChat(this.repository);

  @override
  Future<Either<Failure, Chat?>> call(GetChatParams params) async {
    return await repository.getChatById(params.chatId);
  }
}

class GetChatParams {
  final String chatId;

  GetChatParams({required this.chatId});
}

class CreateChat implements UseCase<Chat, CreateChatParams> {
  final ChatRepository repository;

  CreateChat(this.repository);

  @override
  Future<Either<Failure, Chat>> call(CreateChatParams params) async {
    final chat = Chat.create(
      title: params.title ?? 'New Chat',
      metadata: params.metadata,
    );
    return await repository.createChat(chat);
  }
}

class CreateChatParams {
  final String? title;
  final Map<String, dynamic>? metadata;

  CreateChatParams({
    this.title,
    this.metadata,
  });
}

class DeleteChat implements UseCase<void, DeleteChatParams> {
  final ChatRepository repository;

  DeleteChat(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteChatParams params) async {
    return await repository.deleteChat(params.chatId);
  }
}

class DeleteChatParams {
  final String chatId;

  DeleteChatParams({required this.chatId});
}

class AddMessage implements UseCase<Chat, AddMessageParams> {
  final ChatRepository repository;

  AddMessage(this.repository);

  @override
  Future<Either<Failure, Chat>> call(AddMessageParams params) async {
    return await repository.addMessageToChat(params.chatId, params.message);
  }
}

class AddMessageParams {
  final String chatId;
  final Message message;

  AddMessageParams({
    required this.chatId,
    required this.message,
  });
}

class UpdateMessage implements UseCase<Chat, UpdateMessageParams> {
  final ChatRepository repository;

  UpdateMessage(this.repository);

  @override
  Future<Either<Failure, Chat>> call(UpdateMessageParams params) async {
    return await repository.updateMessageInChat(params.chatId, params.message);
  }
}

class UpdateMessageParams {
  final String chatId;
  final Message message;

  UpdateMessageParams({
    required this.chatId,
    required this.message,
  });
}

class DeleteMessage implements UseCase<Chat, DeleteMessageParams> {
  final ChatRepository repository;

  DeleteMessage(this.repository);

  @override
  Future<Either<Failure, Chat>> call(DeleteMessageParams params) async {
    return await repository.deleteMessageFromChat(
        params.chatId, params.messageId);
  }
}

class DeleteMessageParams {
  final String chatId;
  final String messageId;

  DeleteMessageParams({
    required this.chatId,
    required this.messageId,
  });
}
