import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Chaves de API do aplicativo.
///
/// Lidas do arquivo .env (carregado em main.dart). Um valor passado com
/// --dart-define=PIXABAY_KEY=... tem prioridade sobre o arquivo.
class Env {
  static const String _definedPixabayKey =
      String.fromEnvironment('PIXABAY_KEY');

  static String get pixabayKey {
    if (_definedPixabayKey.isNotEmpty) return _definedPixabayKey;
    return dotenv.isInitialized ? dotenv.env['PIXABAY_KEY'] ?? '' : '';
  }

  static bool get hasPixabayKey => pixabayKey.isNotEmpty;
}
