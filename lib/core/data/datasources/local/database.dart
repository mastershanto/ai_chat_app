import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../domain/entities/message.dart';
import '../../../domain/entities/chat.dart';

part 'database.g.dart';

class Chats extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  TextColumn get metadata => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Messages extends Table {
  TextColumn get id => text()();
  TextColumn get chatId => text()();
  TextColumn get content => text()();
  TextColumn get type => text()();
  TextColumn get status => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  TextColumn get metadata => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Chats, Messages])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Chat operations
  Future<List<ChatsCompanion>> getAllChatsCompanion() => select(chats).get();

  Future<ChatsCompanion?> getChatByIdCompanion(String id) =>
      (select(chats)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<int> insertChatCompanion(ChatsCompanion chat) =>
      into(chats).insert(chat);

  Future<bool> updateChatCompanion(ChatsCompanion chat) =>
      update(chats).replace(chat);

  Future<int> deleteChatCompanion(String id) =>
      (delete(chats)..where((c) => c.id.equals(id))).go();

  // Message operations
  Future<List<MessagesCompanion>> getMessagesByChatIdCompanion(String chatId) =>
      (select(messages)..where((m) => m.chatId.equals(chatId))).get();

  Future<int> insertMessageCompanion(MessagesCompanion message) =>
      into(messages).insert(message);

  Future<bool> updateMessageCompanion(MessagesCompanion message) =>
      update(messages).replace(message);

  Future<int> deleteMessageCompanion(String id) =>
      (delete(messages)..where((m) => m.id.equals(id))).go();

  Future<int> deleteMessagesByChatIdCompanion(String chatId) =>
      (delete(messages)..where((m) => m.chatId.equals(chatId))).go();

  // Watch operations
  Stream<List<ChatsCompanion>> watchAllChatsCompanion() =>
      select(chats).watch();

  Stream<ChatsCompanion?> watchChatByIdCompanion(String id) =>
      (select(chats)..where((c) => c.id.equals(id))).watchSingleOrNull();

  Stream<List<MessagesCompanion>> watchMessagesByChatIdCompanion(
          String chatId) =>
      (select(messages)..where((m) => m.chatId.equals(chatId))).watch();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'ai_chat_app.db'));
    return NativeDatabase(file);
  });
}

@injectable
class LocalDatabaseService {
  final AppDatabase _database;

  LocalDatabaseService(this._database);

  // Chat operations
  Future<List<Chat>> getAllChats() async {
    final chatsData = await _database.getAllChatsCompanion();
    final List<Chat> result = [];

    for (final chatData in chatsData) {
      final messages = await getMessagesByChatId(chatData.id.value);
      result.add(_chatFromCompanion(chatData, messages));
    }

    return result;
  }

  Future<Chat?> getChatById(String id) async {
    final chatData = await _database.getChatByIdCompanion(id);
    if (chatData == null) return null;

    final messages = await getMessagesByChatId(id);
    return _chatFromCompanion(chatData, messages);
  }

  Future<Chat> insertChat(Chat chat) async {
    await _database.insertChatCompanion(_chatToCompanion(chat));
    return chat;
  }

  Future<Chat> updateChat(Chat chat) async {
    await _database.updateChatCompanion(_chatToCompanion(chat));
    return chat;
  }

  Future<void> deleteChat(String id) async {
    await _database.deleteMessagesByChatIdCompanion(id);
    await _database.deleteChatCompanion(id);
  }

  // Message operations
  Future<List<Message>> getMessagesByChatId(String chatId) async {
    final messagesData = await _database.getMessagesByChatIdCompanion(chatId);
    return messagesData.map(_messageFromCompanion).toList();
  }

  Future<Message> insertMessage(Message message, String chatId) async {
    await _database
        .insertMessageCompanion(_messageToCompanion(message, chatId));
    return message;
  }

  Future<Message> updateMessage(Message message, String chatId) async {
    await _database
        .updateMessageCompanion(_messageToCompanion(message, chatId));
    return message;
  }

  Future<void> deleteMessage(String id) async {
    await _database.deleteMessageCompanion(id);
  }

  // Watch operations
  Stream<List<Chat>> watchAllChats() async* {
    await for (final chatsData in _database.watchAllChatsCompanion()) {
      final List<Chat> result = [];
      for (final chatData in chatsData) {
        final messages = await getMessagesByChatId(chatData.id.value);
        result.add(_chatFromCompanion(chatData, messages));
      }
      yield result;
    }
  }

  Stream<Chat?> watchChatById(String id) async* {
    await for (final chatData in _database.watchChatByIdCompanion(id)) {
      if (chatData == null) {
        yield null;
      } else {
        final messages = await getMessagesByChatId(id);
        yield _chatFromCompanion(chatData, messages);
      }
    }
  }

  // Helper methods
  ChatsCompanion _chatToCompanion(Chat chat) {
    return ChatsCompanion(
      id: Value(chat.id),
      title: Value(chat.title),
      createdAt: Value(chat.createdAt),
      updatedAt: Value(chat.updatedAt),
      metadata: Value(chat.metadata?.toString()),
    );
  }

  Chat _chatFromCompanion(ChatsCompanion companion, List<Message> messages) {
    return Chat(
      id: companion.id.value,
      title: companion.title.value,
      messages: messages,
      createdAt: companion.createdAt.value,
      updatedAt: companion.updatedAt.value,
      metadata: companion.metadata.value != null ? {} : null,
    );
  }

  MessagesCompanion _messageToCompanion(Message message, String chatId) {
    return MessagesCompanion(
      id: Value(message.id),
      chatId: Value(chatId),
      content: Value(message.content),
      type: Value(message.type.when(
        user: () => 'user',
        ai: () => 'ai',
        system: () => 'system',
      )),
      status: Value(message.status.when(
        sending: () => 'sending',
        sent: () => 'sent',
        delivered: () => 'delivered',
        failed: () => 'failed',
      )),
      createdAt: Value(message.createdAt),
      updatedAt: Value(message.updatedAt),
      metadata: Value(message.metadata?.toString()),
    );
  }

  Message _messageFromCompanion(MessagesCompanion companion) {
    MessageType messageType;
    switch (companion.type.value) {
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
    switch (companion.status.value) {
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
      id: companion.id.value,
      content: companion.content.value,
      type: messageType,
      status: messageStatus,
      createdAt: companion.createdAt.value,
      updatedAt: companion.updatedAt.value,
      metadata: companion.metadata.value != null ? {} : null,
    );
  }
}
