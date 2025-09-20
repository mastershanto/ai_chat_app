import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  // Register logger
  getIt.registerSingleton<Logger>(
    Logger(
      printer: PrettyPrinter(
        methodCount: 2,
        errorMethodCount: 8,
        lineLength: 120,
        colors: true,
        printEmojis: true,
        dateTimeFormat: DateTimeFormat.none,
      ),
    ),
  );

  // Register Dio
  getIt.registerSingleton<Dio>(Dio());

  // Register API configuration
  getIt.registerSingleton<String>(
    const String.fromEnvironment(
      'OPENAI_API_KEY',
      defaultValue: 'your-api-key-here',
    ),
    instanceName: 'openaiApiKey',
  );

  getIt.registerSingleton<String>(
    'https://api.openai.com/v1',
    instanceName: 'aiBaseUrl',
  );
}
