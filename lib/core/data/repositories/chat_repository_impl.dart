import 'package:dartz/dartz.dart';
import '../../domain/entities/chat.dart';
import '../../domain/entities/message.dart';
import '../../domain/failures/failures.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_local_datasource.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatLocalDataSource _localDataSource;
  final ChatRemoteDataSource _remoteDataSource;

  ChatRepositoryImpl({
    required ChatLocalDataSource localDataSource,
    required ChatRemoteDataSource remoteDataSource,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, List<Chat>>> getAllChats() async {
    // Try to get chats from local storage first
    final localResult = await _localDataSource.getAllChats();
    return localResult.fold(
      (failure) => Left(failure),
      (localChats) => Right(localChats),
    );
  }

  @override
  Future<Either<Failure, Chat?>> getChatById(String chatId) async {
    // Try to get chat from local storage first
    final localResult = await _localDataSource.getChat(chatId);
    return localResult.fold(
      (failure) => Left(failure),
      (chat) => Right(chat),
    );
  }

  @override
  Future<Either<Failure, Chat>> createChat(Chat chat) async {
    // Save to local storage
    final localResult = await _localDataSource.saveChat(chat);
    return localResult.fold(
      (failure) => Left(failure),
      (savedChat) {
        // Optionally sync to remote in the background
        _remoteDataSource.saveChat(savedChat);
        return Right(savedChat);
      },
    );
  }

  @override
  Future<Either<Failure, Chat>> updateChat(Chat chat) async {
    // Update in local storage
    final localResult = await _localDataSource.saveChat(chat);
    return localResult.fold(
      (failure) => Left(failure),
      (updatedChat) {
        // Optionally sync to remote in the background
        _remoteDataSource.saveChat(updatedChat);
        return Right(updatedChat);
      },
    );
  }

  @override
  Future<Either<Failure, void>> deleteChat(String chatId) async {
    // Delete from local storage
    final localResult = await _localDataSource.deleteChat(chatId);
    return localResult.fold(
      (failure) => Left(failure),
      (_) {
        // Optionally sync to remote in the background
        _remoteDataSource.deleteChat(chatId);
        return const Right(null);
      },
    );
  }

  @override
  Future<Either<Failure, Chat>> addMessageToChat(
      String chatId, Message message) async {
    // Add to local storage
    final localResult = await _localDataSource.addMessage(chatId, message);
    return localResult.fold(
      (failure) => Left(failure),
      (updatedChat) {
        // Optionally sync to remote in the background
        _remoteDataSource.addMessage(chatId, message);
        return Right(updatedChat);
      },
    );
  }

  @override
  Future<Either<Failure, Chat>> updateMessageInChat(
      String chatId, Message message) async {
    // Update in local storage
    final localResult = await _localDataSource.updateMessage(chatId, message);
    return localResult.fold(
      (failure) => Left(failure),
      (updatedChat) {
        // Optionally sync to remote in the background
        _remoteDataSource.updateMessage(chatId, message);
        return Right(updatedChat);
      },
    );
  }

  @override
  Future<Either<Failure, Chat>> deleteMessageFromChat(
      String chatId, String messageId) async {
    // Delete from local storage
    final localResult = await _localDataSource.deleteMessage(chatId, messageId);
    return localResult.fold(
      (failure) => Left(failure),
      (updatedChat) {
        // Optionally sync to remote in the background
        _remoteDataSource.deleteMessage(chatId, messageId);
        return Right(updatedChat);
      },
    );
  }

  @override
  Future<Either<Failure, List<Chat>>> searchChats(String query) async {
    // Get all chats and filter by query
    final allChatsResult = await getAllChats();
    return allChatsResult.fold(
      (failure) => Left(failure),
      (chats) {
        final filteredChats = chats.where((chat) {
          final titleMatch =
              chat.title.toLowerCase().contains(query.toLowerCase());
          final messageMatch = chat.messages.any((message) =>
              message.content.toLowerCase().contains(query.toLowerCase()));
          return titleMatch || messageMatch;
        }).toList();
        return Right(filteredChats);
      },
    );
  }

  @override
  Stream<Either<Failure, List<Chat>>> watchChats() async* {
    // For now, just emit the current chats
    // In a real app, this would watch for changes and emit updates
    final result = await getAllChats();
    yield result;
  }

  @override
  Stream<Either<Failure, Chat?>> watchChat(String chatId) async* {
    // For now, just emit the current chat
    // In a real app, this would watch for changes and emit updates
    final result = await getChatById(chatId);
    yield result;
  }
}
