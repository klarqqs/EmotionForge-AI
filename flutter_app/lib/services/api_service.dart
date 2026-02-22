import 'dart:io';
import 'package:dio/dio.dart';

class ApiService {
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );

  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 120), // SD can be slow
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: false,
    ));
  }

  /// Analyze emotion from text
  Future<Map<String, dynamic>> analyzeTextEmotion(String text) async {
    final response = await _dio.post(
      '/emotions/analyze/text',
      data: {'text': text},
    );
    return response.data as Map<String, dynamic>;
  }

  /// Analyze emotion from audio file
  Future<Map<String, dynamic>> analyzeVoiceEmotion(File audioFile) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        audioFile.path,
        filename: 'audio.wav',
      ),
    });
    final response = await _dio.post(
      '/emotions/analyze/voice',
      data: formData,
    );
    return response.data as Map<String, dynamic>;
  }

  /// Generate art from text
  Future<Map<String, dynamic>> generateArtFromText({
    required String text,
    String style = 'painting',
    String? userContext,
    int width = 768,
    int height = 768,
  }) async {
    final response = await _dio.post(
      '/art/generate',
      data: {
        'text': text,
        'style': style,
        if (userContext != null) 'user_context': userContext,
        'width': width,
        'height': height,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  /// Generate art from voice
  Future<Map<String, dynamic>> generateArtFromVoice({
    required File audioFile,
    String style = 'painting',
    String? userContext,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(audioFile.path, filename: 'audio.wav'),
      'style': style,
      if (userContext != null) 'user_context': userContext,
    });
    final response = await _dio.post(
      '/art/generate/voice',
      data: formData,
    );
    return response.data as Map<String, dynamic>;
  }

  /// Health check
  Future<bool> checkHealth() async {
    try {
      final response = await _dio.get('/health');
      return response.data['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }
}
