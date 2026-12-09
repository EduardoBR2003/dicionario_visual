import 'package:dicionario_visual/core/exceptions.dart';
import 'package:dicionario_visual/core/view_state.dart';
import 'package:dicionario_visual/models/saved_word.dart';
import 'package:dicionario_visual/repositories/saved_words_repository.dart';
import 'package:dicionario_visual/viewmodels/saved_words_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

/// Repositório em memória usado no lugar do Firestore/SQLite.
class FakeRepository implements SavedWordsRepository {
  final Map<String, SavedWord> data = {};
  bool fail = false;

  void _check() {
    if (fail) throw const AppException('falha simulada');
  }

  @override
  Future<List<SavedWord>> getAll() async {
    _check();
    return data.values.toList();
  }

  @override
  Future<SavedWord> create(SavedWord word) async {
    _check();
    return data[word.id] = word;
  }

  @override
  Future<SavedWord> update(SavedWord word) async {
    _check();
    return data[word.id] = word;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    data.remove(id);
  }
}

Future<SavedWord?> _create(SavedWordsViewModel vm, String word) => vm.create(
  word: word,
  definition: 'definição de $word',
  note: '',
  category: 'Substantivo',
);

void main() {
  late FakeRepository repo;
  late SavedWordsViewModel vm;

  setUp(() async {
    repo = FakeRepository();
    vm = SavedWordsViewModel();
    vm.attach(repo, 'test');
    await vm.load();
  });

  test('começa vazio', () {
    expect(vm.state, ViewState.empty);
    expect(vm.total, 0);
  });

  test('CRUD completo', () async {
    // Create
    final apple = await _create(vm, 'Apple');
    expect(apple, isNotNull);
    expect(apple!.word, 'apple');
    expect(repo.data, hasLength(1));
    expect(vm.contains('APPLE'), isTrue);

    // Read
    await vm.load();
    expect(vm.state, ViewState.success);
    expect(vm.words.single.word, 'apple');

    // Update
    await vm.update(apple.copyWith(note: 'maçã'));
    expect(repo.data[apple.id]!.note, 'maçã');
    await vm.toggleLearned(vm.words.single);
    expect(vm.learnedCount, 1);

    // Delete
    expect(await vm.delete(apple.id), isTrue);
    expect(repo.data, isEmpty);
    expect(vm.state, ViewState.empty);
  });

  test('filtros de aprendidas e categoria', () async {
    final a = await _create(vm, 'apple');
    await _create(vm, 'run');
    await vm.toggleLearned(a!);

    vm.setFilter(LearnedFilter.learned);
    expect(vm.words.map((w) => w.word), ['apple']);
    vm.setFilter(LearnedFilter.learning);
    expect(vm.words.map((w) => w.word), ['run']);
    vm.setFilter(LearnedFilter.all);
    vm.setCategoryFilter('Verbo');
    expect(vm.words, isEmpty);
  });

  test('desfazer exclusão restaura a palavra', () async {
    final a = await _create(vm, 'apple');
    await vm.delete(a!.id);
    await vm.restore(a);
    expect(vm.contains('apple'), isTrue);
    expect(repo.data, hasLength(1));
  });

  test('importa de outro repositório sem duplicar', () async {
    await _create(vm, 'apple');
    final other = FakeRepository();
    final now = DateTime.now();
    for (final w in ['apple', 'run']) {
      other.data[w] = SavedWord(
        id: w,
        word: w,
        definition: 'x',
        category: 'Outro',
        createdAt: now,
        updatedAt: now,
      );
    }
    expect(await vm.importFrom(other), 1);
    expect(vm.total, 2);
  });

  test('erro do repositório vira mensagem e não altera a lista', () async {
    repo.fail = true;
    final result = await _create(vm, 'apple');
    expect(result, isNull);
    expect(vm.error, 'falha simulada');
    expect(vm.total, 0);
  });
}
