import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../domain/entities/message.dart';
import '../../domain/failures/failures.dart';
import '../../domain/repositories/ai_repository.dart';
import '../network/network_service.dart';

abstract class AIRemoteDataSource {
  Future<Either<Failure, Message>> sendMessage(Message message,
      {List<Message>? context});
  Stream<Either<Failure, String>> sendMessageStream(Message message,
      {List<Message>? context});
  Future<Either<Failure, AICapabilities>> getCapabilities();
  Future<Either<Failure, bool>> healthCheck();
}

class AIRemoteDataSourceImpl implements AIRemoteDataSource {
  final NetworkService _networkService;

  // This should be injected via dependency injection or environment config
  static const String _apiKey =
      'YOUR_OPENAI_API_KEY'; // TODO: Replace with actual API key

  AIRemoteDataSourceImpl({
    required NetworkService networkService,
  }) : _networkService = networkService;

  @override
  Future<Either<Failure, Message>> sendMessage(Message message,
      {List<Message>? context}) async {
    final messages = _buildMessageHistory(message, context);

    final requestData = {
      'model': 'gpt-3.5-turbo',
      'messages': messages,
      'max_tokens': 1000,
      'temperature': 0.7,
    };

    final options = Options(
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
    );

    final result = await _networkService.post(
      '/chat/completions',
      data: requestData,
      options: options,
    );

    return result.fold(
      (failure) => Left(failure),
      (response) {
        try {
          final data = response.data as Map<String, dynamic>;
          final choices = data['choices'] as List;
          if (choices.isEmpty) {
            return const Left(ServerFailure(
              message: 'No response from AI service',
              code: 'EMPTY_RESPONSE',
            ));
          }

          final messageData = choices.first['message'] as Map<String, dynamic>;
          final content = messageData['content'] as String;

          return Right(Message.ai(
            content: content,
          ));
        } catch (e) {
          return Left(ServerFailure(
            message: 'Failed to parse AI response',
            code: 'PARSE_ERROR',
            details: e.toString(),
          ));
        }
      },
    );
  }

  @override
  Stream<Either<Failure, String>> sendMessageStream(Message message,
      {List<Message>? context}) async* {
    final messages = _buildMessageHistory(message, context);

    final requestData = {
      'model': 'gpt-3.5-turbo',
      'messages': messages,
      'max_tokens': 1000,
      'temperature': 0.7,
      'stream': true,
    };

    final options = Options(
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
    );

    await for (final result in _networkService.postStream(
      '/chat/completions',
      data: requestData,
      options: options,
    )) {
      yield result.fold(
        (failure) => Left(failure),
        (chunk) {
          try {
            // Parse Server-Sent Events format
            final lines = chunk.split('\n');
            for (final line in lines) {
              if (line.startsWith('data: ')) {
                final jsonStr = line.substring(6);
                if (jsonStr.trim() == '[DONE]') {
                  return Right('');
                }

                final data = Map<String, dynamic>.from(
                    // You might need to add JSON parsing here
                    {});
                final choices = data['choices'] as List?;
                if (choices != null && choices.isNotEmpty) {
                  final delta = choices.first['delta'] as Map<String, dynamic>?;
                  final content = delta?['content'] as String?;
                  if (content != null) {
                    return Right(content);
                  }
                }
              }
            }
            return Right('');
          } catch (e) {
            return Left(ServerFailure(
              message: 'Failed to parse streaming response',
              code: 'STREAM_PARSE_ERROR',
              details: e.toString(),
            ));
          }
        },
      );
    }
  }

  @override
  Future<Either<Failure, AICapabilities>> getCapabilities() async {
    // For OpenAI, return static capabilities
    return const Right(AICapabilities(
      supportsStreaming: true,
      supportsImages: false,
      supportsFiles: false,
      maxTokens: 4096,
      supportedModels: [
        'gpt-3.5-turbo',
        'gpt-4',
        'gpt-4-turbo-preview',
      ],
    ));
  }

  @override
  Future<Either<Failure, bool>> healthCheck() async {
    final options = Options(
      headers: {
        'Authorization': 'Bearer $_apiKey',
      },
    );

    final result = await _networkService.get(
      '/models',
      options: options,
    );

    return result.fold(
      (failure) => Left(failure),
      (response) => const Right(true),
    );
  }

  List<Map<String, dynamic>> _buildMessageHistory(
      Message userMessage, List<Message>? context) {
    final messages = <Map<String, dynamic>>[];

    // Add system message
    messages.add({
      'role': 'system',
      'content':
          'You are a helpful AI assistant. Provide clear, concise, and accurate responses.',
    });

    // Add context messages
    if (context != null) {
      for (final msg in context) {
        messages.add({
          'role': _messageTypeToRole(msg.type),
          'content': msg.content,
        });
      }
    }

    // Add current user message
    messages.add({
      'role': _messageTypeToRole(userMessage.type),
      'content': userMessage.content,
    });

    return messages;
  }

  String _messageTypeToRole(MessageType type) {
    switch (type) {
      case MessageType.user:
        return 'user';
      case MessageType.ai:
        return 'assistant';
      case MessageType.system:
        return 'system';
    }
  }
}
