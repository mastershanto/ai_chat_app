import '../failures/failures.dart';

extension FailureExtensions on Failure {
  String get displayMessage => message;

  bool get isNetworkRelated {
    return this is ServerFailure ||
        this is NetworkFailure ||
        this is AuthenticationFailure;
  }

  bool get isRecoverable {
    return this is ServerFailure ||
        this is NetworkFailure ||
        this is CacheFailure ||
        this is AuthenticationFailure;
  }
}
