/// Uma definição de uma palavra, com exemplo opcional.
class Definition {
  final String definition;
  final String? example;

  const Definition({required this.definition, this.example});

  factory Definition.fromJson(Map<String, dynamic> json) => Definition(
    definition: json['definition'] as String? ?? '',
    example: json['example'] as String?,
  );
}

/// Um significado agrupado por classe gramatical (noun, verb...).
class Meaning {
  final String partOfSpeech;
  final List<Definition> definitions;
  final List<String> synonyms;
  final List<String> antonyms;

  const Meaning({
    required this.partOfSpeech,
    required this.definitions,
    this.synonyms = const [],
    this.antonyms = const [],
  });

  factory Meaning.fromJson(Map<String, dynamic> json) {
    final defs = (json['definitions'] as List? ?? [])
        .map((d) => Definition.fromJson(d as Map<String, dynamic>))
        .toList();
    // A API coloca sinônimos tanto no significado quanto em cada definição.
    final synonyms = <String>{
      ..._strings(json['synonyms']),
      for (final d in json['definitions'] as List? ?? [])
        ..._strings((d as Map<String, dynamic>)['synonyms']),
    };
    final antonyms = <String>{
      ..._strings(json['antonyms']),
      for (final d in json['definitions'] as List? ?? [])
        ..._strings((d as Map<String, dynamic>)['antonyms']),
    };
    return Meaning(
      partOfSpeech: json['partOfSpeech'] as String? ?? '',
      definitions: defs,
      synonyms: synonyms.toList(),
      antonyms: antonyms.toList(),
    );
  }

  static Iterable<String> _strings(dynamic list) =>
      (list as List? ?? []).whereType<String>();
}
