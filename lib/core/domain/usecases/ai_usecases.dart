import 'package:dartz/dartz.dart';
import '../entities/message.dart';
import '../failures/failures.dart';
import '../repositories/ai_repository.dart';
import 'base_usecase.dart';

class SendMessage implements UseCase<Message, SendMessageParams> {
  final AIRepository repository;

  SendMessage(this.repository);

  @override
  Future<Either<Failure, Message>> call(SendMessageParams params) async {
    final userMessage = Message.user(content: params.content);
    return await repository.sendMessage(userMessage, context: params.context);
  }
}

class SendMessageParams {
  final String chatId;
  final String content;
  final List<Message>? context;

  SendMessageParams({
    required this.chatId,
    required this.content,
    this.context,
  });
}

class StreamAIResponse
    implements
        UseCase<Stream<Either<Failure, String>>, StreamAIResponseParams> {
  final AIRepository repository;

  StreamAIResponse(this.repository);

  @override
  Future<Either<Failure, Stream<Either<Failure, String>>>> call(
      StreamAIResponseParams params) async {
    final userMessage = Message.user(content: params.content);
    return Right(
        repository.sendMessageStream(userMessage, context: params.context));
  }
}

class StreamAIResponseParams {
  final String content;
  final List<Message>? context;

  StreamAIResponseParams({
    required this.content,
    this.context,
  });
}

class CheckAIHealth implements UseCase<bool, NoParams> {
  final AIRepository repository;

  CheckAIHealth(this.repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    return await repository.healthCheck();
  }
}
