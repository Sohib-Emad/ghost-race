/// Transport/contract level failure. Domain code never sees a DioException.
class ApiFailure implements Exception {
  const ApiFailure(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}
