import 'dart:io';
import 'entity.dart';

UrlAccessResultEntity mapSocketException(SocketException e, Uri uri) {
  final msg = (e.osError?.message ?? e.message).toLowerCase();
  final host = uri.host;

  bool hasAny(List<String> needles) => needles.any(msg.contains);

  if (hasAny([
    'failed host lookup',
    'name or service not known',
    'no address associated',
    'nodename nor servname',
  ])) {
    return UrlAccessResultEntity(
      isAccessible: false,
      reason: UrlAccessFailureReason.dnsFailure,
      message: 'Falha ao resolver DNS para "$host"',
    );
  }

  if (hasAny(['connection refused'])) {
    return UrlAccessResultEntity(
      isAccessible: false,
      reason: UrlAccessFailureReason.connectionRefused,
      message: 'Conexão recusada pelo servidor "$host"',
    );
  }

  if (hasAny(['timed out'])) {
    return UrlAccessResultEntity(
      isAccessible: false,
      reason: UrlAccessFailureReason.timeout,
      message: 'Tempo limite excedido ao conectar em "$host"',
    );
  }

  if (hasAny(['network is unreachable', 'unreachable'])) {
    return UrlAccessResultEntity(
      isAccessible: false,
      reason: UrlAccessFailureReason.connectionRefused,
      message: 'Servidor "$host" inalcançável na rede',
    );
  }

  return UrlAccessResultEntity(
    isAccessible: false,
    reason: UrlAccessFailureReason.unknown,
    message: 'Erro de rede ao acessar "$host": ${e.message}',
  );
}
