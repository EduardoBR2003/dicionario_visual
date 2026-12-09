/// Exceção padronizada da camada de dados, com mensagem pronta para a UI.
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Sem conexão com a internet. Tente novamente.',
  ]);
}
