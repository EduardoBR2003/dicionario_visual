import 'package:dicionario_visual/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('rejeita vazio e formato inválido', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
    });
    test('aceita e-mail válido', () {
      expect(Validators.email('aluno@ifsp.edu.br'), isNull);
    });
  });

  group('Validators.password', () {
    test('exige mínimo de 6 caracteres', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
    test('confirmação deve ser igual', () {
      expect(Validators.confirmPassword('abc123', 'abc124'), isNotNull);
      expect(Validators.confirmPassword('abc123', 'abc123'), isNull);
    });
  });

  group('Validators.searchWord', () {
    test('aceita palavras e expressões em inglês', () {
      expect(Validators.searchWord('apple'), isNull);
      expect(Validators.searchWord('ice cream'), isNull);
      expect(Validators.searchWord("don't"), isNull);
      expect(Validators.searchWord('well-being'), isNull);
    });
    test('rejeita vazio, números e símbolos', () {
      expect(Validators.searchWord('  '), isNotNull);
      expect(Validators.searchWord('abc1'), isNotNull);
      expect(Validators.searchWord('maçã'), isNotNull);
      expect(Validators.searchWord('a@b'), isNotNull);
    });
  });

  group('Validators do formulário', () {
    test('categoria obrigatória e válida', () {
      expect(Validators.category(null), isNotNull);
      expect(Validators.category('Inexistente'), isNotNull);
      expect(Validators.category('Verbo'), isNull);
    });
    test('nota limitada a 300 caracteres', () {
      expect(Validators.note(''), isNull);
      expect(Validators.note('a' * 300), isNull);
      expect(Validators.note('a' * 301), isNotNull);
    });
  });
}
