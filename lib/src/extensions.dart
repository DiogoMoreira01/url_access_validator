import 'checker.dart';
import 'entity.dart';

extension UrlAccessStringExtension on String {
  /// Verifica se a URL é acessível como serviço web/API
  ///
  /// Exemplo:
  /// ```dart
  /// final result = await 'http://localhost:8080'.checkUrlAccess();
  /// ```
  Future<UrlAccessResultEntity> checkUrlAccess({
    bool blockHtmlWebSystems = true,
    bool validBaseUrl = true,
    Duration timeout = const Duration(seconds: 5),
  }) {
    final validator = UrlAccessValidator(
      blockHtmlWebSystems: blockHtmlWebSystems,
      validBaseUrl: validBaseUrl,
      timeout: timeout,
    );

    return validator.check(this);
  }
}