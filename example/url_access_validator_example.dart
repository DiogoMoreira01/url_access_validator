import 'package:url_access_validator/url_access_validator.dart';

Future<void> main() async {
  final validator = UrlAccessValidator(
    blockHtmlWebSystems: true,
    validBaseUrl: true,
  );

  final result = await validator.check('https://pub.dev/');

  if (result.isAccessible) {
    print('URL permitida');
  } else {
    print('URL bloqueada');
    print('Motivo: ${result.reason}');
    print('Mensagem: ${result.message}');
  }
}
Future<void> mainExtension() async {

  final result =
    await 'https://pub.dev/'.checkUrlAccess(
      blockHtmlWebSystems: true,
      validBaseUrl: true,
    );

  if (result.isAccessible) {
    print('URL permitida');
  } else {
    print('URL bloqueada');
    print('Motivo: ${result.reason}');
    print('Mensagem: ${result.message}');
  }
}
