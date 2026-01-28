import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'entity.dart';
import 'socket_mapper.dart';

class UrlAccessValidator {
  final Duration timeout;
  final int maxBytesToRead;
  final bool blockHtmlWebSystems;
  final bool validBaseUrl;

  const UrlAccessValidator({
    this.timeout = const Duration(seconds: 5),
    this.maxBytesToRead = 2048,
    this.blockHtmlWebSystems = true,
    this.validBaseUrl = true,
  });

  Future<UrlAccessResultEntity> check(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return const UrlAccessResultEntity(
        isAccessible: false,
        reason: UrlAccessFailureReason.unknown,
        message: 'URL inválida',
      );
    }

    final client = HttpClient()..connectionTimeout = timeout;

    try {
      final request = await client.getUrl(uri).timeout(timeout);
      request.followRedirects = true;
      request.maxRedirects = 5;
      request.headers
          .set(HttpHeaders.rangeHeader, 'bytes=0-${maxBytesToRead - 1}');
      request.headers.set(HttpHeaders.acceptHeader, '*/*');

      final response = await request.close().timeout(timeout);
      if (validBaseUrl && response.statusCode == 404) {
        return UrlAccessResultEntity.ok;
      }
      if (response.statusCode >= 400) {
        return UrlAccessResultEntity(
          isAccessible: false,
          reason: UrlAccessFailureReason.httpError,
          message: 'Servidor respondeu com status ${response.statusCode}',
        );
      }
      if (blockHtmlWebSystems) {
        final contentType =
            response.headers.contentType?.mimeType.toLowerCase();
        final isHtmlByHeader = contentType == 'text/html' ||
            contentType == 'application/xhtml+xml';

        final headBytes = await _readAtMost(response, maxBytesToRead);
        final headText = _safeDecode(headBytes).toLowerCase();
        final isHtmlByBody = headText.contains('<!doctype html') ||
            headText.contains('<html') ||
            headText.contains('<head') ||
            headText.contains('<body');

        if (isHtmlByHeader || isHtmlByBody) {
          return const UrlAccessResultEntity(
            isAccessible: false,
            reason: UrlAccessFailureReason.webSystemNotAllowed,
            message: 'Link aponta para um sistema web (HTML) e não é permitido',
          );
        }
      }

      return UrlAccessResultEntity.ok;
    } on TimeoutException {
      return const UrlAccessResultEntity(
        isAccessible: false,
        reason: UrlAccessFailureReason.timeout,
        message: 'Tempo limite excedido ao acessar o servidor',
      );
    } on HandshakeException {
      return const UrlAccessResultEntity(
        isAccessible: false,
        reason: UrlAccessFailureReason.sslHandshake,
        message: 'Falha no handshake SSL/TLS',
      );
    } on SocketException catch (e) {
      return mapSocketException(e, uri);
    } catch (e) {
      return UrlAccessResultEntity(
        isAccessible: false,
        reason: UrlAccessFailureReason.unknown,
        message: 'Erro inesperado: $e',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<List<int>> _readAtMost(
      HttpClientResponse response, int maxBytes) async {
    final bytes = <int>[];
    await for (final chunk in response) {
      bytes.addAll(chunk);
      if (bytes.length >= maxBytes) break;
    }
    return bytes.length > maxBytes ? bytes.sublist(0, maxBytes) : bytes;
  }

  String _safeDecode(List<int> bytes) {
    try {
      return utf8.decode(bytes, allowMalformed: true);
    } catch (_) {
      return '';
    }
  }
}
