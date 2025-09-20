import 'package:dartz/dartz.dart';
import '../failures/failures.dart';

abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

abstract class StreamUseCase<Type, Params> {
  Stream<Either<Failure, Type>> call(Params params);
}

abstract class NoParamsUseCase<Type> {
  Future<Either<Failure, Type>> call();
}

abstract class NoParamsStreamUseCase<Type> {
  Stream<Either<Failure, Type>> call();
}

class NoParams {
  const NoParams();
}
