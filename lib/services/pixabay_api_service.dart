import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../core/env.dart';
import '../core/exceptions.dart';
import '../models/pixabay_image.dart';

/// Consome a Pixabay API (https://pixabay.com/api/docs/).
///
/// Os termos da Pixabay exigem cache das respostas por 24h, por isso cada
/// busca é guardada no SharedPreferences junto com o horário.
class PixabayApiService {
  final http.Client _client;
  final String _apiKey;

  PixabayApiService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? Env.pixabayKey;

  bool get isConfigured => _apiKey.isNotEmpty;

  Future<List<PixabayImage>> searchImages(String query) async {
    if (!isConfigured) return [];
    final term = query.trim().toLowerCase();

    final cached = await _readCache(term);
    if (cached != null) return cached;

    final uri = Uri.parse(AppConstants.pixabayBaseUrl).replace(
      queryParameters: {
        'key': _apiKey,
        'q': term,
        'image_type': 'photo',
        'safesearch': 'true',
        'per_page': '12',
        'lang': 'en',
      },
    );

    try {
      final response = await _client.get(uri).timeout(AppConstants.httpTimeout);
      if (response.statusCode != 200) {
        throw AppException(
          'Erro ao buscar imagens (código ${response.statusCode}).',
        );
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final hits = (body['hits'] as List? ?? [])
          .map((h) => PixabayImage.fromJson(h as Map<String, dynamic>))
          .toList();
      await _writeCache(term, hits);
      return hits;
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException('A busca de imagens demorou demais.');
    } on http.ClientException {
      throw const NetworkException();
    }
  }

  String _cacheKey(String term) => 'pixabay_cache_$term';

  Future<List<PixabayImage>?> _readCache(String term) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey(term));
    if (raw == null) return null;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final savedAt = DateTime.parse(data['savedAt'] as String);
    if (DateTime.now().difference(savedAt) >
        AppConstants.pixabayCacheDuration) {
      await prefs.remove(_cacheKey(term));
      return null;
    }
    return (data['hits'] as List)
        .map((h) => PixabayImage.fromJson(h as Map<String, dynamic>))
        .toList();
  }

  Future<void> _writeCache(String term, List<PixabayImage> hits) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheKey(term),
      jsonEncode({
        'savedAt': DateTime.now().toIso8601String(),
        'hits': hits.map((h) => h.toJson()).toList(),
      }),
    );
  }
}
