import 'package:dio/dio.dart';

import 'api_failure.dart';

/// Thin Codeforces API transport. Knows the envelope (`status` / `result` /
/// `comment`) and nothing about the domain.
class CodeforcesApi {
  CodeforcesApi(this._dio);

  final Dio _dio;

  Future<dynamic> get(String method, {Map<String, dynamic>? query}) async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        '/api/$method',
        queryParameters: query,
      );
      final dynamic body = response.data;
      if (body is! Map) {
        throw const ApiFailure('Codeforces returned an unexpected payload.');
      }
      if (body['status'] != 'OK') {
        final dynamic comment = body['comment'];
        throw ApiFailure(comment is String && comment.isNotEmpty ? comment : 'Codeforces rejected the request.');
      }
      return body['result'];
    } on DioException catch (error) {
      throw ApiFailure(_describe(error), cause: error);
    }
  }

  String _describe(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Codeforces did not answer in time. Check the connection and retry.';
      case DioExceptionType.connectionError:
        return 'Could not reach codeforces.com.';
      case DioExceptionType.badResponse:
        return 'Codeforces answered ${error.response?.statusCode ?? 'an error'}.';
      default:
        return 'Request to Codeforces failed.';
    }
  }
}
