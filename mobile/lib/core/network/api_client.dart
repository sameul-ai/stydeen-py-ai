import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/env.dart';

class SseEvent {
  final String id;
  final String event;
  final Map<String, dynamic> data;

  SseEvent({required this.id, required this.event, required this.data});
}

class ApiClient {
  static const _accessKey = 'stydeen_access_token';
  static const _refreshKey = 'stydeen_refresh_token';

  final FlutterSecureStorage storage = const FlutterSecureStorage();
  final Dio dio;

  ApiClient()
      : dio = Dio(
          BaseOptions(
            baseUrl: AppEnv.apiBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storage.read(key: _accessKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await storage.write(key: _accessKey, value: accessToken);
    await storage.write(key: _refreshKey, value: refreshToken);
  }

  Future<void> clearTokens() async {
    await storage.delete(key: _accessKey);
    await storage.delete(key: _refreshKey);
  }

  Future<String?> readAccessToken() => storage.read(key: _accessKey);
  Future<String?> readRefreshToken() => storage.read(key: _refreshKey);

  /// Execute a request with up to 3 attempts and exponential backoff (Rule 8).
  Future<Response<T>> withRetry<T>(Future<Response<T>> Function() call) async {
    DioException? lastError;
    for (int attempt = 0; attempt < 3; attempt++) {
      try {
        return await call();
      } on DioException catch (e) {
        lastError = e;
        if (e.response != null && (e.response!.statusCode ?? 500) < 500) {
          rethrow;
        }
        if (attempt < 2) {
          await Future.delayed(Duration(milliseconds: 500 * (1 << attempt)));
        }
      }
    }
    throw lastError!;
  }

  Stream<SseEvent> streamMessage({
    required String conversationId,
    required String content,
    String? lastEventId,
  }) async* {
    final headers = <String, dynamic>{
      'Accept': 'text/event-stream',
      if (lastEventId != null) 'Last-Event-ID': lastEventId,
    };

    final response = await dio.post<ResponseBody>(
      '/conversations/$conversationId/messages',
      data: {'content': content},
      options: Options(
        responseType: ResponseType.stream,
        headers: headers,
        receiveTimeout: const Duration(minutes: 5),
      ),
    );

    final stream = response.data!.stream.cast<List<int>>().transform(utf8.decoder);
    var buffer = '';
    var currentId = '';
    var currentEvent = 'message';
    var currentData = '';

    await for (final chunk in stream) {
      buffer += chunk;
      final lines = buffer.split('\n');
      buffer = lines.removeLast();

      for (final rawLine in lines) {
        final line = rawLine.trimRight();
        if (line.isEmpty) {
          if (currentData.isNotEmpty) {
            final parsed = jsonDecode(currentData) as Map<String, dynamic>;
            yield SseEvent(id: currentId, event: currentEvent, data: parsed);
          }
          currentId = '';
          currentEvent = 'message';
          currentData = '';
          continue;
        }
        if (line.startsWith('id:')) {
          currentId = line.substring(3).trim();
        } else if (line.startsWith('event:')) {
          currentEvent = line.substring(6).trim();
        } else if (line.startsWith('data:')) {
          currentData += line.substring(5).trim();
        }
      }
    }
  }
}

final apiClient = ApiClient();
