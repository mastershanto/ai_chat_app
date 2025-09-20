import 'package:dartz/dartz.dart';
import '../entities/message.dart';
import '../failures/failures.dart';

abstract class AIRepository {
  /// Send a message to AI and get response
  Future<Either<Failure, Message>> sendMessage(Message message,
      {List<Message>? context});

  /// Send a message stream for real-time responses
  Stream<Either<Failure, String>> sendMessageStream(Message message,
      {List<Message>? context});

  /// Get AI capabilities
  Future<Either<Failure, AICapabilities>> getCapabilities();

  /// Check AI service health
  Future<Either<Failure, bool>> healthCheck();
}

class AICapabilities {
  final bool supportsStreaming;
  final bool supportsImages;
  final bool supportsFiles;
  final int maxTokens;
  final List<String> supportedModels;

  const AICapabilities({
    required this.supportsStreaming,
    required this.supportsImages,
    required this.supportsFiles,
    required this.maxTokens,
    required this.supportedModels,
  });
}
