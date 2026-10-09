/// Server javobidagi xato (HTTP status + server matni).
///
/// Mock datasource ham aynan shuni tashlaydi — remote datasource'ga
/// o'tilganda repository va UI o'zgarmaydi.
class ServerException implements Exception {
  const ServerException(this.statusCode, [this.message]);

  final int statusCode;
  final String? message;

  @override
  String toString() => 'ServerException($statusCode, $message)';
}
