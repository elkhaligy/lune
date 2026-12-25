/// A server answered with a status that is not a success.
class HttpStatusException implements Exception {
  const HttpStatusException(this.statusCode);
  final int statusCode;

  @override
  String toString() => 'HTTP $statusCode';
}
