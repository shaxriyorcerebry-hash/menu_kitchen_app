/// Data qatlami xatosi — HTTP status kodini olib yuradi.
///
/// Mock ham xuddi shu kodlarni tashlaydi: remote datasource ulanganda
/// repository va UI o'zgarmaydi.
final class ServerException implements Exception {
  const ServerException(this.statusCode, [this.message]);

  final int statusCode;

  /// Serverning `detail` matni — bo'lsa, foydalanuvchiga shu ko'rsatiladi.
  final String? message;

  @override
  String toString() => 'ServerException($statusCode, $message)';
}

/// Real-time oqim (WS/SSE) uzildi.
final class StreamDisconnectedException implements Exception {
  const StreamDisconnectedException([this.message]);

  final String? message;

  @override
  String toString() => 'StreamDisconnectedException($message)';
}
