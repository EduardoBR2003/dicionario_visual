import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants.dart';
import '../core/exceptions.dart';
import '../models/dictionary_entry.dart';

/// Consome a Free Dictionary API (https://dictionaryapi.dev).
class DictionaryApiService {
  final http.Client _client;

  DictionaryApiService({http.Client? client})
    : _client = client ?? http.Client();

  Future<DictionaryEntry> fetchWord(String word) async {
    final uri = Uri.parse(
      '${AppConstants.dictionaryBaseUrl}/${Uri.encodeComponent(word.trim().toLowerCase())}',
    );
    try {
      final response = await _client.get(uri).timeout(AppConstants.httpTimeout);

      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes)) as List;
        return DictionaryEntry.fromApiList(body);
      }
      if (response.statusCode == 404) {
        throw NotFoundException('Nenhuma definição encontrada para "$word".');
      }
      throw AppException('Erro no dicionário (código ${response.statusCode}).');
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException('O dicionário demorou para responder.');
    } on http.ClientException {
      throw const NetworkException();
    } on FormatException {
      throw const AppException('Resposta inválida do dicionário.');
    }
  }
}
