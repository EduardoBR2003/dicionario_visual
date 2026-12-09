import 'constants.dart';

/// Funções de validação usadas pelos TextFormField dos formulários.
/// Retornam null quando o valor é válido ou a mensagem de erro.
class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[\w.+-]+@[a-zA-Z\d-]+(\.[a-zA-Z\d-]+)*\.[a-zA-Z]{2,}$',
  );
  static final RegExp _wordRegex = RegExp(r"^[a-zA-Z]+([ '-][a-zA-Z]+)*$");

  static String? required(String? value, [String field = 'Campo']) {
    if (value == null || value.trim().isEmpty) {
      return '$field é obrigatório';
    }
    return null;
  }

  static String? email(String? value) {
    final empty = required(value, 'E-mail');
    if (empty != null) return empty;
    if (!_emailRegex.hasMatch(value!.trim())) return 'E-mail inválido';
    return null;
  }

  static String? password(String? value) {
    final empty = required(value, 'Senha');
    if (empty != null) return empty;
    if (value!.length < 6) return 'A senha deve ter pelo menos 6 caracteres';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final empty = required(value, 'Confirmação');
    if (empty != null) return empty;
    if (value != password) return 'As senhas não conferem';
    return null;
  }

  static String? name(String? value) {
    final empty = required(value, 'Nome');
    if (empty != null) return empty;
    if (value!.trim().length < 2) return 'Nome muito curto';
    return null;
  }

  /// A Free Dictionary API só aceita palavras em inglês (letras, espaço,
  /// hífen ou apóstrofo).
  static String? searchWord(String? value) {
    final empty = required(value, 'Palavra');
    if (empty != null) return empty;
    final word = value!.trim();
    if (word.length > 40) return 'Palavra muito longa';
    if (!_wordRegex.hasMatch(word)) {
      return 'Use apenas letras (palavras em inglês)';
    }
    return null;
  }

  static String? category(String? value) {
    if (value == null || value.isEmpty) return 'Selecione uma categoria';
    if (!AppConstants.categories.contains(value)) return 'Categoria inválida';
    return null;
  }

  static String? note(String? value) {
    if (value != null && value.length > AppConstants.noteMaxLength) {
      return 'Máximo de ${AppConstants.noteMaxLength} caracteres';
    }
    return null;
  }

  static String? definition(String? value) {
    final empty = required(value, 'Definição');
    if (empty != null) return empty;
    if (value!.trim().length < 3) return 'Definição muito curta';
    return null;
  }
}
