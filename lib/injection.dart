import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';
import 'core/data/datasources/local/database.dart';
import 'core/data/datasources/remote/network_service.dart';

import 'injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
void configureDependencies() => getIt.init();

@module
abstract class RegisterModule {
  @singleton
  Logger get logger => Logger(
        printer: PrettyPrinter(
          methodCount: 2,
          errorMethodCount: 8,
          lineLength: 120,
          colors: true,
          printEmojis: true,
          printTime: true,
        ),
      );

  @singleton
  AppDatabase get appDatabase => AppDatabase();

  @singleton
  Dio get dio => Dio();

  @Named('openaiApiKey')
  @singleton
  String get openaiApiKey => const String.fromEnvironment(
        'OPENAI_API_KEY',
        defaultValue: 'your-api-key-here',
      );

  @Named('aiBaseUrl')
  @singleton
  String get aiBaseUrl => 'https://api.openai.com/v1';
}
