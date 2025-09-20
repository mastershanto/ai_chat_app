import 'package:dartz/dartz.dart';
import '../../domain/entities/chat.dart';
import '../../domain/entities/message.dart';
import '../../domain/failures/failures.dart';

abstract class ChatLocalDataSource {
  Future<Either<Failure, List<Chat>>> getAllChats();
  Future<Either<Failure, Chat>> getChat(String chatId);
  Future<Either<Failure, Chat>> saveChat(Chat chat);
  Future<Either<Failure, Unit>> deleteChat(String chatId);
  Future<Either<Failure, Chat>> addMessage(String chatId, Message message);
  Future<Either<Failure, Chat>> updateMessage(String chatId, Message message);
  Future<Either<Failure, Chat>> deleteMessage(String chatId, String messageId);
}

class ChatLocalDataSourceImpl implements ChatLocalDataSource {
  // In-memory storage for demonstration
  // In a real app, this would use SharedPreferences, SQLite, or other local storage
  final Map<String, Chat> _chats = {};

  @override
  Future<Either<Failure, List<Chat>>> getAllChats() async {
    try {
      final chats = _chats.values.toList();
      chats.sort((a, b) =>
          (b.updatedAt ?? b.createdAt).compareTo(a.updatedAt ?? a.createdAt));
      return Right(chats);
    } catch (e) {
      return Left(CacheFailure(
        message: 'Failed to load chats from local storage',
        code: 'CACHE_READ_ERROR',
        details: e.toString(),
      ));
    }
  }

  @override
  Future<Either<Failure, Chat>> getChat(String chatId) async {
    try {
      final chat = _chats[chatId];
      if (chat == null) {
        return const Left(CacheFailure(
          message: 'Chat not found in local storage',
          code: 'CHAT_NOT_FOUND',
        ));
      }
      return Right(chat);
    } catch (e) {
      return Left(CacheFailure(
        message: 'Failed to load chat from local storage',
        code: 'CACHE_READ_ERROR',
        details: e.toString(),
      ));
    }
  }

  @override
  Future<Either<Failure, Chat>> saveChat(Chat chat) async {
    try {
      _chats[chat.id] = chat;
      return Right(chat);
    } catch (e) {
      return Left(CacheFailure(
        message: 'Failed to save chat to local storage',
        code: 'CACHE_WRITE_ERROR',
        details: e.toString(),
      ));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteChat(String chatId) async {
    try {
      _chats.remove(chatId);
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(
        message: 'Failed to delete chat from local storage',
        code: 'CACHE_DELETE_ERROR',
        details: e.toString(),
      ));
    }
  }

  @override
  Future<Either<Failure, Chat>> addMessage(
      String chatId, Message message) async {
    try {
      final chat = _chats[chatId];
      if (chat == null) {
        return const Left(CacheFailure(
          message: 'Chat not found in local storage',
          code: 'CHAT_NOT_FOUND',
        ));
      }

      final updatedChat = chat.addMessage(message);
      _chats[chatId] = updatedChat;
      return Right(updatedChat);
    } catch (e) {
      return Left(CacheFailure(
        message: 'Failed to add message to local storage',
        code: 'CACHE_WRITE_ERROR',
        details: e.toString(),
      ));
    }
  }

  @override
  Future<Either<Failure, Chat>> updateMessage(
      String chatId, Message message) async {
    try {
      final chat = _chats[chatId];
      if (chat == null) {
        return const Left(CacheFailure(
          message: 'Chat not found in local storage',
          code: 'CHAT_NOT_FOUND',
        ));
      }

      final updatedChat = chat.updateMessage(message.id, message);
      _chats[chatId] = updatedChat;
      return Right(updatedChat);
    } catch (e) {
      return Left(CacheFailure(
        message: 'Failed to update message in local storage',
        code: 'CACHE_WRITE_ERROR',
        details: e.toString(),
      ));
    }
  }

  @override
  Future<Either<Failure, Chat>> deleteMessage(
      String chatId, String messageId) async {
    try {
      final chat = _chats[chatId];
      if (chat == null) {
        return const Left(CacheFailure(
          message: 'Chat not found in local storage',
          code: 'CHAT_NOT_FOUND',
        ));
      }

      final updatedChat = chat.removeMessage(messageId);
      _chats[chatId] = updatedChat;
      return Right(updatedChat);
    } catch (e) {
      return Left(CacheFailure(
        message: 'Failed to delete message from local storage',
        code: 'CACHE_DELETE_ERROR',
        details: e.toString(),
      ));
    }
  }
}
