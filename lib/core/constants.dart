/// URLs base e constantes globais do aplicativo.
class AppConstants {
  static const String dictionaryBaseUrl =
      'https://api.dictionaryapi.dev/api/v2/entries/en';
  static const String pixabayBaseUrl = 'https://pixabay.com/api/';

  /// A Pixabay exige que as respostas sejam guardadas em cache por 24h.
  static const Duration pixabayCacheDuration = Duration(hours: 24);
  static const Duration httpTimeout = Duration(seconds: 12);

  static const int noteMaxLength = 300;
  static const int maxHistory = 10;

  static const List<String> categories = [
    'Substantivo',
    'Verbo',
    'Adjetivo',
    'Advérbio',
    'Expressão',
    'Outro',
  ];
}

/// Converte a classe gramatical da API (em inglês) para uma categoria do app.
String categoryFromPartOfSpeech(String? partOfSpeech) {
  switch (partOfSpeech) {
    case 'noun':
      return 'Substantivo';
    case 'verb':
      return 'Verbo';
    case 'adjective':
      return 'Adjetivo';
    case 'adverb':
      return 'Advérbio';
    default:
      return 'Outro';
  }
}
