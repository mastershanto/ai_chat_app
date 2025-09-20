import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

// Domain
import '../../domain/repositories/chat_repository.dart';
import '../../domain/repositories/ai_repository.dart';
import '../../domain/usecases/chat_usecases.dart';
import '../../domain/usecases/ai_usecases.dart';

// Data
import '../../data/repositories/chat_repository_impl.dart';
import '../../data/repositories/ai_repository_impl.dart';
import '../../data/datasources/ai_remote_datasource.dart';
import '../../data/datasources/chat_local_datasource.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/network/network_service.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // External dependencies
  getIt.registerLazySingleton<Logger>(() => Logger(
        printer: PrettyPrinter(
          methodCount: 2,
          errorMethodCount: 8,
          lineLength: 120,
          colors: true,
          printEmojis: true,
          dateTimeFormat: DateTimeFormat.none,
        ),
      ));

  getIt.registerLazySingleton<Dio>(() {
    final dio = Dio();
    dio.options.connectTimeout = const Duration(seconds: 30);
    dio.options.receiveTimeout = const Duration(seconds: 30);
    dio.options.sendTimeout = const Duration(seconds: 30);

    // Add logging interceptor
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      requestHeader: true,
      responseHeader: false,
      logPrint: (obj) => getIt<Logger>().d(obj),
    ));

    return dio;
  });

  getIt.registerLazySingleton<NetworkService>(() => NetworkService(
        dio: getIt<Dio>(),
        logger: getIt<Logger>(),
      ));

  // Data sources
  getIt.registerLazySingleton<AIRemoteDataSource>(() => AIRemoteDataSourceImpl(
        networkService: getIt<NetworkService>(),
      ));

  getIt.registerLazySingleton<ChatLocalDataSource>(
      () => ChatLocalDataSourceImpl());

  getIt.registerLazySingleton<ChatRemoteDataSource>(
      () => ChatRemoteDataSourceImpl());

  // Repositories
  getIt.registerLazySingleton<AIRepository>(() => AIRepositoryImpl(
        remoteDataSource: getIt<AIRemoteDataSource>(),
      ));

  getIt.registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl(
        localDataSource: getIt<ChatLocalDataSource>(),
        remoteDataSource: getIt<ChatRemoteDataSource>(),
      ));

  // Use cases - Chat
  getIt.registerLazySingleton<GetAllChats>(
      () => GetAllChats(getIt<ChatRepository>()));
  getIt.registerLazySingleton<GetChat>(() => GetChat(getIt<ChatRepository>()));
  getIt.registerLazySingleton<CreateChat>(
      () => CreateChat(getIt<ChatRepository>()));
  getIt.registerLazySingleton<DeleteChat>(
      () => DeleteChat(getIt<ChatRepository>()));
  getIt.registerLazySingleton<AddMessage>(
      () => AddMessage(getIt<ChatRepository>()));
  getIt.registerLazySingleton<UpdateMessage>(
      () => UpdateMessage(getIt<ChatRepository>()));
  getIt.registerLazySingleton<DeleteMessage>(
      () => DeleteMessage(getIt<ChatRepository>()));

  // Use cases - AI
  getIt.registerLazySingleton<SendMessage>(
      () => SendMessage(getIt<AIRepository>()));
  getIt.registerLazySingleton<StreamAIResponse>(
      () => StreamAIResponse(getIt<AIRepository>()));
  getIt.registerLazySingleton<CheckAIHealth>(
      () => CheckAIHealth(getIt<AIRepository>()));
}
