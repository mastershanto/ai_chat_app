import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../entities/message.dart';
import '../failures/failures.dart';
import '../repositories/ai_repository.dart';
import 'base_usecase.dart';

@injectable
class SendMessageToAI extends UseCase<Message, SendMessageParams> {
  final AIRepository _aiRepository;

  SendMessageToAI(this._aiRepository);

  @override
  Future<Either<Failure, Message>> call(SendMessageParams params) async {
    return await _aiRepository.sendMessage(
      params.message,
      context: params.context,
    );
  }
}

@injectable
class SendMessageToAIStream extends StreamUseCase<String, SendMessageParams> {
  final AIRepository _aiRepository;

  SendMessageToAIStream(this._aiRepository);

  @override
  Stream<Either<Failure, String>> call(SendMessageParams params) {
    return _aiRepository.sendMessageStream(
      params.message,
      context: params.context,
    );
  }
}

class SendMessageParams {
  final Message message;
  final List<Message>? context;

  const SendMessageParams({
    required this.message,
    this.context,
  });
}
