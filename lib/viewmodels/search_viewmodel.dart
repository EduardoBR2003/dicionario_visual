import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../core/exceptions.dart';
import '../core/view_state.dart';
import '../models/dictionary_entry.dart';
import '../models/pixabay_image.dart';
import '../services/dictionary_api_service.dart';
import '../services/pixabay_api_service.dart';

/// Busca a palavra no dicionário e as imagens na Pixabay.
class SearchViewModel extends ChangeNotifier {
  static const _historyKey = 'search_history';

  final DictionaryApiService _dictionary;
  final PixabayApiService _pixabay;

  ViewState _state = ViewState.idle;
  DictionaryEntry? _entry;
  List<PixabayImage> _images = [];
  String? _error;
  String? _imageError;
  List<String> _history = [];

  SearchViewModel(this._dictionary, this._pixabay) {
    _loadHistory();
  }

  ViewState get state => _state;
  DictionaryEntry? get entry => _entry;
  List<PixabayImage> get images => List.unmodifiable(_images);
  String? get error => _error;
  String? get imageError => _imageError;
  List<String> get history => List.unmodifiable(_history);
  bool get imagesEnabled => _pixabay.isConfigured;

  Future<void> search(String word) async {
    final term = word.trim().toLowerCase();
    if (term.isEmpty) return;

    _state = ViewState.loading;
    _error = null;
    _imageError = null;
    _entry = null;
    _images = [];
    notifyListeners();

    // As duas APIs são chamadas em paralelo.
    final imagesFuture = _pixabay
        .searchImages(term)
        .then<List<PixabayImage>>(
          (value) => value,
          onError: (Object e) {
            _imageError = e.toString();
            return <PixabayImage>[];
          },
        );

    try {
      _entry = await _dictionary.fetchWord(term);
      _images = await imagesFuture;
      _state = ViewState.success;
      await _addToHistory(term);
    } on NotFoundException catch (e) {
      _error = e.message;
      _state = ViewState.empty;
    } on AppException catch (e) {
      _error = e.message;
      _state = ViewState.error;
    }
    notifyListeners();
  }

  void clear() {
    _state = ViewState.idle;
    _entry = null;
    _images = [];
    _error = null;
    notifyListeners();
  }

  Future<void> removeFromHistory(String term) async {
    _history.remove(term);
    await _saveHistory();
    notifyListeners();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    _history = prefs.getStringList(_historyKey) ?? [];
    notifyListeners();
  }

  Future<void> _addToHistory(String term) async {
    _history.remove(term);
    _history.insert(0, term);
    if (_history.length > AppConstants.maxHistory) {
      _history = _history.sublist(0, AppConstants.maxHistory);
    }
    await _saveHistory();
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_historyKey, _history);
  }
}
