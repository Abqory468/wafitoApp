import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads TMDB credentials exclusively from `.env` via [flutter_dotenv].
class EnvConfig {
  final String readAccessToken;
  final String apiKey;

  const EnvConfig({
    required this.readAccessToken,
    required this.apiKey,
  });

  factory EnvConfig.fromDotEnv() {
    final token = dotenv.env['TMDB_READ_ACCESS_TOKEN']?.trim() ?? '';
    final key = dotenv.env['TMDB_API_KEY']?.trim() ?? '';
    return EnvConfig(readAccessToken: token, apiKey: key);
  }

  bool get hasCredentials => readAccessToken.isNotEmpty || apiKey.isNotEmpty;
}
