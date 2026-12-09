import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/exceptions.dart';
import '../core/view_state.dart';
import '../models/saved_word.dart';
import '../repositories/saved_words_repository.dart';

/// Filtro da lista "Meu Vocabulário".
enum LearnedFilter { all, learning, learned }

/// ViewModel do CRUD de palavras salvas.
///
/// Não sabe se os dados estão no Firestore ou no SQLite: recebe um
/// [SavedWordsRepository] e o troca quando o usuário muda de modo.
class SavedWordsViewModel extends ChangeNotifier {
  final Uuid _uuid;
  SavedWordsRepository? _repository;
  Object? _repositoryOwner;

  ViewState _state = ViewState.idle;
  List<SavedWord> _words = [];
  String? _error;
  LearnedFilter _filter = LearnedFilter.all;
  String? _categoryFilter;

  SavedWordsViewModel({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  ViewState get state => _state;
  String? get error => _error;
  LearnedFilter get filter => _filter;
  String? get categoryFilter => _categoryFilter;
  int get total => _words.length;
  int get learnedCount => _words.where((w) => w.learned).length;

  List<SavedWord> get words => _words.where((w) {
    if (_filter == LearnedFilter.learned && !w.learned) return false;
    if (_filter == LearnedFilter.learning && w.learned) return false;
    if (_categoryFilter != null && w.category != _categoryFilter) {
      return false;
    }
    return true;
  }).toList();

  /// Define o repositório ativo. [owner] identifica o dono dos dados
  /// (uid ou 'guest') para evitar recarregar sem necessidade.
  void attach(SavedWordsRepository? repository, Object? owner) {
    if (owner == _repositoryOwner) return;
    _repositoryOwner = owner;
    _repository = repository;
    _words = [];
    _state = ViewState.idle;
    // Adiado para não notificar ouvintes durante o build do Provider.
    if (repository != null) Future.microtask(load);
  }

  bool contains(String word) =>
      _words.any((w) => w.word.toLowerCase() == word.toLowerCase());

  SavedWord? findByWord(String word) {
    for (final w in _words) {
      if (w.word.toLowerCase() == word.toLowerCase()) return w;
    }
    return null;
  }

  // READ
  Future<void> load() async {
    final repo = _repository;
    if (repo == null) return;
    _state = ViewState.loading;
    _error = null;
    notifyListeners();
    try {
      _words = await repo.getAll();
      _state = _words.isEmpty ? ViewState.empty : ViewState.success;
    } on AppException catch (e) {
      _error = e.message;
      _state = ViewState.error;
    } catch (e) {
      _error = 'Erro ao carregar: $e';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  // CREATE
  Future<SavedWord?> create({
    required String word,
    String? phonetic,
    required String definition,
    String? imageUrl,
    required String note,
    required String category,
  }) {
    final now = DateTime.now();
    final saved = SavedWord(
      id: _uuid.v4(),
      word: word.trim().toLowerCase(),
      phonetic: phonetic,
      definition: definition.trim(),
      imageUrl: imageUrl,
      note: note.trim(),
      category: category,
      createdAt: now,
      updatedAt: now,
    );
    return _mutate(() async {
      final result = await _repository!.create(saved);
      _words.insert(0, result);
      return result;
    });
  }

  // UPDATE
  Future<SavedWord?> update(SavedWord word) {
    final updated = word.copyWith(updatedAt: DateTime.now());
    return _mutate(() async {
      final result = await _repository!.update(updated);
      final index = _words.indexWhere((w) => w.id == result.id);
      if (index >= 0) _words[index] = result;
      return result;
    });
  }

  Future<SavedWord?> toggleLearned(SavedWord word) =>
      update(word.copyWith(learned: !word.learned));

  // DELETE
  Future<bool> delete(String id) async {
    final result = await _mutate(() async {
      await _repository!.delete(id);
      _words.removeWhere((w) => w.id == id);
      return true;
    });
    return result ?? false;
  }

  /// Reinsere uma palavra excluída (ação "Desfazer").
  Future<SavedWord?> restore(SavedWord word) => _mutate(() async {
    final result = await _repository!.create(word);
    _words.add(result);
    _words.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  });

  /// Copia as palavras de outro repositório (ex.: do modo visitante para a
  /// conta), ignorando as que já existem. Retorna quantas foram importadas.
  Future<int> importFrom(SavedWordsRepository source) async {
    final result = await _mutate(() async {
      var count = 0;
      for (final word in await source.getAll()) {
        if (contains(word.word)) continue;
        _words.add(await _repository!.create(word));
        count++;
      }
      _words.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return count;
    });
    return result ?? 0;
  }

  void setFilter(LearnedFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<T?> _mutate<T>(Future<T> Function() action) async {
    if (_repository == null) {
      _error = 'Nenhum armazenamento disponível.';
      notifyListeners();
      return null;
    }
    _error = null;
    try {
      final result = await action();
      _state = _words.isEmpty ? ViewState.empty : ViewState.success;
      return result;
    } on AppException catch (e) {
      _error = e.message;
      return null;
    } catch (e) {
      _error = 'Erro inesperado: $e';
      return null;
    } finally {
      notifyListeners();
    }
  }
}
