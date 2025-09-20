import 'package:dartz/dartz.dart';
import '../../domain/entities/message.dart';
import '../../domain/failures/failures.dart';
import '../../domain/repositories/ai_repository.dart';
import '../datasources/ai_remote_datasource.dart';

class AIRepositoryImpl implements AIRepository {
  final AIRemoteDataSource _remoteDataSource;

  AIRepositoryImpl({
    required AIRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, Message>> sendMessage(Message message,
      {List<Message>? context}) async {
    return await _remoteDataSource.sendMessage(message, context: context);
  }

  @override
  Stream<Either<Failure, String>> sendMessageStream(Message message,
      {List<Message>? context}) {
    return _remoteDataSource.sendMessageStream(message, context: context);
  }

  @override
  Future<Either<Failure, AICapabilities>> getCapabilities() async {
    return await _remoteDataSource.getCapabilities();
  }

  @override
  Future<Either<Failure, bool>> healthCheck() async {
    return await _remoteDataSource.healthCheck();
  }
}
