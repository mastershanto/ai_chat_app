import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import '../../../domain/entities/message.dart';

part 'ai_remote_datasource.g.dart';

@RestApi()
abstract class AIRemoteDataSource {
  @factoryMethod
  factory AIRemoteDataSource(Dio dio, {@Named('aiBaseUrl') String baseUrl}) =
      _AIRemoteDataSource;

  @POST('/chat/completions')
  Future<AIResponseModel> sendMessage(@Body() AIRequestModel request);

  @POST('/chat/completions')
  @DioResponseType(ResponseType.stream)
  Stream<String> sendMessageStream(@Body() AIRequestModel request);
}

class AIRequestModel {
  final String model;
  final List<AIMessageModel> messages;
  final double temperature;
  final int maxTokens;
  final bool stream;

  const AIRequestModel({
    this.model = 'gpt-3.5-turbo',
    required this.messages,
    this.temperature = 0.7,
    this.maxTokens = 1000,
    this.stream = false,
  });

  Map<String, dynamic> toJson() => {
        'model': model,
        'messages': messages.map((m) => m.toJson()).toList(),
        'temperature': temperature,
        'max_tokens': maxTokens,
        'stream': stream,
      };
}

class AIMessageModel {
  final String role;
  final String content;

  const AIMessageModel({
    required this.role,
    required this.content,
  });

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
      };

  factory AIMessageModel.fromMessage(Message message) {
    final role = message.type.when(
      user: () => 'user',
      ai: () => 'assistant',
      system: () => 'system',
    );

    return AIMessageModel(
      role: role,
      content: message.content,
    );
  }
}

class AIResponseModel {
  final String id;
  final String object;
  final int created;
  final String model;
  final List<AIChoiceModel> choices;
  final AIUsageModel usage;

  const AIResponseModel({
    required this.id,
    required this.object,
    required this.created,
    required this.model,
    required this.choices,
    required this.usage,
  });

  factory AIResponseModel.fromJson(Map<String, dynamic> json) =>
      AIResponseModel(
        id: json['id'],
        object: json['object'],
        created: json['created'],
        model: json['model'],
        choices: (json['choices'] as List)
            .map((c) => AIChoiceModel.fromJson(c))
            .toList(),
        usage: AIUsageModel.fromJson(json['usage']),
      );
}

class AIChoiceModel {
  final int index;
  final AIMessageModel message;
  final String finishReason;

  const AIChoiceModel({
    required this.index,
    required this.message,
    required this.finishReason,
  });

  factory AIChoiceModel.fromJson(Map<String, dynamic> json) => AIChoiceModel(
        index: json['index'],
        message: AIMessageModel(
          role: json['message']['role'],
          content: json['message']['content'],
        ),
        finishReason: json['finish_reason'],
      );
}

class AIUsageModel {
  final int promptTokens;
  final int completionTokens;
  final int totalTokens;

  const AIUsageModel({
    required this.promptTokens,
    required this.completionTokens,
    required this.totalTokens,
  });

  factory AIUsageModel.fromJson(Map<String, dynamic> json) => AIUsageModel(
        promptTokens: json['prompt_tokens'],
        completionTokens: json['completion_tokens'],
        totalTokens: json['total_tokens'],
      );
}
