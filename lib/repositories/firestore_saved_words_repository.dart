import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/exceptions.dart';
import '../models/saved_word.dart';
import 'saved_words_repository.dart';

/// CRUD no Cloud Firestore, em users/{uid}/saved_words/{id}.
class FirestoreSavedWordsRepository implements SavedWordsRepository {
  final String uid;
  final FirebaseFirestore _firestore;

  FirestoreSavedWordsRepository(this.uid, {FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('users').doc(uid).collection('saved_words');

  @override
  Future<List<SavedWord>> getAll() => _guard(() async {
    final snap = await _collection.orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => SavedWord.fromJson(d.data())).toList();
  });

  @override
  Future<SavedWord> create(SavedWord word) => _guard(() async {
    await _collection.doc(word.id).set(word.toJson());
    return word;
  });

  @override
  Future<SavedWord> update(SavedWord word) => _guard(() async {
    await _collection.doc(word.id).update(word.toJson());
    return word;
  });

  @override
  Future<void> delete(String id) => _guard(() => _collection.doc(id).delete());

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw AppException('Erro na nuvem: ${e.message ?? e.code}');
    }
  }
}
