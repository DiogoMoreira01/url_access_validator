enum UrlAccessFailureReason {
  dnsFailure,
  timeout,
  connectionRefused,
  sslHandshake,
  httpError,
  webSystemNotAllowed,
  unknown,
}

class UrlAccessResultEntity {
  const UrlAccessResultEntity({
    required this.isAccessible,
    this.reason,
    this.message,
  });
  final bool isAccessible;
  final UrlAccessFailureReason? reason;
  final String? message;
  static const ok = UrlAccessResultEntity(isAccessible: true);

  @override
  String toString() =>
      'UrlAccessResultEntity(isAccessible: $isAccessible, reason: $reason, message: $message)';
}
