import 'dart:convert';

import 'package:dicionario_visual/core/constants.dart';
import 'package:dicionario_visual/models/dictionary_entry.dart';
import 'package:dicionario_visual/models/saved_word.dart';
import 'package:flutter_test/flutter_test.dart';

// Trecho real (reduzido) da resposta da Free Dictionary API para "apple".
const _appleJson = '''
[{"word":"apple","phonetic":"/ˈæp.əl/","phonetics":[{"text":"/ˈæp.əl/","audio":"https://api.dictionaryapi.dev/media/pronunciations/en/apple-uk.mp3"}],
"meanings":[{"partOfSpeech":"noun","definitions":[
{"definition":"A common, round fruit produced by the tree Malus domestica.","synonyms":["pome"],"antonyms":[]},
{"definition":"The wood of the apple tree.","example":"a table made of apple","synonyms":[],"antonyms":[]}],
"synonyms":["fruit"],"antonyms":[]}]}]
''';

void main() {
  group('DictionaryEntry.fromApiList', () {
    final entry = DictionaryEntry.fromApiList(jsonDecode(_appleJson) as List);

    test('lê palavra, fonética e áudio', () {
      expect(entry.word, 'apple');
      expect(entry.phonetic, '/ˈæp.əl/');
      expect(entry.audioUrl, endsWith('apple-uk.mp3'));
    });

    test('lê significados, exemplos e junta sinônimos', () {
      expect(entry.meanings, hasLength(1));
      expect(entry.mainPartOfSpeech, 'noun');
      expect(entry.meanings.first.definitions[1].example, isNotNull);
      expect(entry.firstDefinition, startsWith('A common, round fruit'));
      expect(entry.allSynonyms, containsAll(['fruit', 'pome']));
    });

    test('categoria derivada da classe gramatical', () {
      expect(categoryFromPartOfSpeech(entry.mainPartOfSpeech), 'Substantivo');
      expect(categoryFromPartOfSpeech('interjection'), 'Outro');
    });
  });

  group('SavedWord', () {
    final word = SavedWord(
      id: '1',
      word: 'apple',
      definition: 'A fruit',
      category: 'Substantivo',
      learned: true,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 2),
    );

    test('ida e volta pelo formato do Firestore', () {
      final copy = SavedWord.fromJson(word.toJson());
      expect(copy.word, 'apple');
      expect(copy.learned, isTrue);
      expect(copy.createdAt, word.createdAt);
    });

    test('SQLite guarda booleano como inteiro', () {
      final map = word.toDbMap();
      expect(map['learned'], 1);
      expect(SavedWord.fromJson(map).learned, isTrue);
    });

    test('copyWith altera só o campo informado', () {
      final edited = word.copyWith(note: 'maçã');
      expect(edited.note, 'maçã');
      expect(edited.id, word.id);
      expect(edited.definition, word.definition);
    });
  });
}
