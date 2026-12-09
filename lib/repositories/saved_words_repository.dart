import '../models/saved_word.dart';

/// Contrato do CRUD de palavras salvas.
///
/// O ViewModel depende apenas desta abstração; a implementação concreta
/// (Firestore ou SQLite) é escolhida conforme o modo de uso.
abstract class SavedWordsRepository {
  Future<List<SavedWord>> getAll();
  Future<SavedWord> create(SavedWord word);
  Future<SavedWord> update(SavedWord word);
  Future<void> delete(String id);
}
