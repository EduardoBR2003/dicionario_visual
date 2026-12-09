import 'meaning.dart';

/// Resultado da Free Dictionary API para uma palavra.
///
/// A API devolve uma lista de entradas (uma por etimologia); o método
/// [DictionaryEntry.fromApiList] junta todas em um único objeto.
class DictionaryEntry {
  final String word;
  final String? phonetic;
  final String? audioUrl;
  final List<Meaning> meanings;

  const DictionaryEntry({
    required this.word,
    this.phonetic,
    this.audioUrl,
    required this.meanings,
  });

  factory DictionaryEntry.fromApiList(List<dynamic> list) {
    final entries = list.cast<Map<String, dynamic>>();
    String? phonetic;
    String? audio;
    final meanings = <Meaning>[];

    for (final entry in entries) {
      phonetic ??= _nonEmpty(entry['phonetic'] as String?);
      for (final p in entry['phonetics'] as List? ?? []) {
        final map = p as Map<String, dynamic>;
        phonetic ??= _nonEmpty(map['text'] as String?);
        audio ??= _nonEmpty(map['audio'] as String?);
      }
      meanings.addAll(
        (entry['meanings'] as List? ?? []).map(
          (m) => Meaning.fromJson(m as Map<String, dynamic>),
        ),
      );
    }

    return DictionaryEntry(
      word: entries.isEmpty ? '' : entries.first['word'] as String? ?? '',
      phonetic: phonetic,
      audioUrl: audio,
      meanings: meanings,
    );
  }

  /// Primeira definição disponível, usada como sugestão ao salvar.
  String get firstDefinition => meanings
      .expand((m) => m.definitions)
      .map((d) => d.definition)
      .firstWhere((d) => d.isNotEmpty, orElse: () => '');

  /// Classe gramatical principal (noun, verb...).
  String? get mainPartOfSpeech =>
      meanings.isEmpty ? null : meanings.first.partOfSpeech;

  List<String> get allSynonyms =>
      meanings.expand((m) => m.synonyms).toSet().toList();

  List<String> get allAntonyms =>
      meanings.expand((m) => m.antonyms).toSet().toList();

  static String? _nonEmpty(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s;
}
