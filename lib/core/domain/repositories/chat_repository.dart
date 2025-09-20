import 'package:dartz/dartz.dart';
import '../entities/chat.dart';
import '../entities/message.dart';
import '../failures/failures.dart';

abstract class ChatRepository {
  /// Get all chats
  Future<Either<Failure, List<Chat>>> getAllChats();

  /// Get a specific chat by ID
  Future<Either<Failure, Chat?>> getChatById(String chatId);

  /// Create a new chat
  Future<Either<Failure, Chat>> createChat(Chat chat);

  /// Update an existing chat
  Future<Either<Failure, Chat>> updateChat(Chat chat);

  /// Delete a chat
  Future<Either<Failure, void>> deleteChat(String chatId);

  /// Add a message to a chat
  Future<Either<Failure, Chat>> addMessageToChat(
      String chatId, Message message);

  /// Update a message in a chat
  Future<Either<Failure, Chat>> updateMessageInChat(
      String chatId, Message message);

  /// Delete a message from a chat
  Future<Either<Failure, Chat>> deleteMessageFromChat(
      String chatId, String messageId);

  /// Search chats
  Future<Either<Failure, List<Chat>>> searchChats(String query);

  /// Get chat stream for real-time updates
  Stream<Either<Failure, List<Chat>>> watchChats();

  /// Get specific chat stream
  Stream<Either<Failure, Chat?>> watchChat(String chatId);
}
