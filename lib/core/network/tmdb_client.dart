import 'package:dio/dio.dart';

import '../config/env_config.dart';
import '../constants/tmdb_constants.dart';

class TmdbException implements Exception {
  final String message;
  final int? statusCode;

  const TmdbException(this.message, {this.statusCode});

  @override
  String toString() => 'TmdbException($statusCode): $message';
}

class TmdbClient {
  final Dio _dio;
  final EnvConfig envConfig;

  TmdbClient({
    required this.envConfig,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: TmdbConstants.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: {
                  'Accept': 'application/json',
                },
              ),
            );

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    if (!envConfig.hasCredentials) {
      throw const TmdbException(
        'TMDB credentials not found in .env. Please set TMDB_READ_ACCESS_TOKEN or TMDB_API_KEY.',
      );
    }

    final params = <String, dynamic>{
      'language': 'en-US',
      ...?queryParameters,
    };

    final headers = <String, dynamic>{};
    if (envConfig.readAccessToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer ${envConfig.readAccessToken}';
    } else if (envConfig.apiKey.isNotEmpty) {
      params['api_key'] = envConfig.apiKey;
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: params,
        options: Options(headers: headers),
      );
      final data = response.data;
      if (data == null) {
        throw const TmdbException('Empty response from TMDB API.');
      }
      return data;
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final serverMessage = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['status_message'] as String?)
          : null;
      throw TmdbException(
        serverMessage ?? e.message ?? 'Network error while contacting TMDB.',
        statusCode: statusCode,
      );
    }
  }
}
