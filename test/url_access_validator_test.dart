import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:url_access_validator/url_access_validator.dart';

void main() {
  late HttpServer server;
  late String baseUrl;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    baseUrl = 'http://${server.address.address}:${server.port}';

    server.listen((HttpRequest request) async {
      switch (request.uri.path) {
        case '/html':
          request.response.headers.contentType = ContentType.html;
          request.response.write('<!doctype html><html><body>web</body></html>');
          await request.response.close();
          break;

        case '/json':
          request.response.headers.contentType = ContentType.json;
          request.response.write(jsonEncode({'ok': true}));
          await request.response.close();
          break;

        case '/error':
          request.response.statusCode = 500;
          request.response.headers.contentType = ContentType.text;
          request.response.write('server error');
          await request.response.close();
          break;

        case '/slow':
          await Future.delayed(const Duration(seconds: 2));
          request.response.headers.contentType = ContentType.json;
          request.response.write(jsonEncode({'ok': true}));
          await request.response.close();
          break;

        default:
          request.response.statusCode = 404;
          await request.response.close();
      }
    });
  });

  tearDown(() async {
    await server.close(force: true);
  });

  group('UrlAccessValidator.check', () {
    test('blocks HTML when blockHtmlWebSystems=true', () async {
      final validator = UrlAccessValidator(
        blockHtmlWebSystems: true,
        timeout: const Duration(seconds: 2),
      );

      final result = await validator.check('$baseUrl/html');

      expect(result.isAccessible, isFalse);
      expect(result.reason, UrlAccessFailureReason.webSystemNotAllowed);
    });

    test('allows HTML when blockHtmlWebSystems=false', () async {
      final validator = UrlAccessValidator(
        blockHtmlWebSystems: false,
        timeout: const Duration(seconds: 2),
      );

      final result = await validator.check('$baseUrl/html');

      expect(result.isAccessible, isTrue);
      expect(result.reason, isNull);
    });

    test('allows JSON endpoint', () async {
      final validator = UrlAccessValidator(
        blockHtmlWebSystems: true,
        timeout: const Duration(seconds: 2),
      );

      final result = await validator.check('$baseUrl/json');

      expect(result.isAccessible, isTrue);
    });

    test('httpError when statusCode >= 400', () async {
      final validator = UrlAccessValidator(
        blockHtmlWebSystems: true,
        timeout: const Duration(seconds: 2),
      );

      final result = await validator.check('$baseUrl/error');

      expect(result.isAccessible, isFalse);
      expect(result.reason, UrlAccessFailureReason.httpError);
      expect(result.message, contains('500'));
    });

    test('timeout when server is slow', () async {
      final validator = UrlAccessValidator(
        blockHtmlWebSystems: true,
        timeout: const Duration(milliseconds: 300),
      );

      final result = await validator.check('$baseUrl/slow');

      expect(result.isAccessible, isFalse);
      expect(result.reason, UrlAccessFailureReason.timeout);
    });

    test('connectionRefused when port is closed', () async {
      // pega uma porta livre, fecha, e tenta conectar (tende a gerar connection refused)
      final temp = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = temp.port;
      await temp.close();

      final validator = UrlAccessValidator(
        blockHtmlWebSystems: true,
        timeout: const Duration(seconds: 1),
      );

      final result = await validator.check('http://127.0.0.1:$port');

      expect(result.isAccessible, isFalse);

      // Pode variar entre connectionRefused/timeout dependendo do SO, mas normalmente é refused
      expect(
        [UrlAccessFailureReason.connectionRefused, UrlAccessFailureReason.timeout, UrlAccessFailureReason.unknown],
        contains(result.reason),
      );
    });
  });
}
