import 'dart:io';

import 'package:test/test.dart';
import 'package:url_access_validator/url_access_validator.dart';
// Se o mapper não estiver exportado, exporte-o no barrel file ou teste via src (não recomendado).
import 'package:url_access_validator/src/socket_mapper.dart';

void main() {
  group('mapSocketException', () {
    test('dnsFailure', () {
      final uri = Uri.parse('http://example.invalid');
      final e = SocketException(
        'Failed host lookup',
        osError: const OSError('Failed host lookup', 7),
      );

      final result = mapSocketException(e, uri);

      expect(result.isAccessible, isFalse);
      expect(result.reason, UrlAccessFailureReason.dnsFailure);
    });

    test('connectionRefused', () {
      final uri = Uri.parse('http://127.0.0.1:9');
      final e = SocketException(
        'Connection refused',
        osError: const OSError('Connection refused', 61),
      );

      final result = mapSocketException(e, uri);

      expect(result.isAccessible, isFalse);
      expect(result.reason, UrlAccessFailureReason.connectionRefused);
    });

    test('timeout', () {
      final uri = Uri.parse('http://10.255.255.1:8080');
      final e = SocketException(
        'timed out',
        osError: const OSError('Operation timed out', 60),
      );

      final result = mapSocketException(e, uri);

      expect(result.isAccessible, isFalse);
      expect(result.reason, UrlAccessFailureReason.timeout);
    });

    test('unknown fallback', () {
      final uri = Uri.parse('http://127.0.0.1:8080');
      final e = SocketException('some random socket error');

      final result = mapSocketException(e, uri);

      expect(result.isAccessible, isFalse);
      expect(result.reason, UrlAccessFailureReason.unknown);
    });
  });
}
