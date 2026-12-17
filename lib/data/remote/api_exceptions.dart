import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(
      this.message, {
        this.statusCode,
      });

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {

      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          "Connection timeout. Please try again.",
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          "Please check your internet connection.",
        );

      case DioExceptionType.badResponse:
        return ApiException(
          "Server error (${e.response?.statusCode})",
          statusCode: e.response?.statusCode,
        );

      case DioExceptionType.cancel:
        return const ApiException(
          "Request cancelled",
        );

      case DioExceptionType.badCertificate:
        return const ApiException(
          "Invalid server certificate",
        );

      default:
        return const ApiException(
          "Something went wrong.",
        );
    }
  }

  @override
  String toString() => message;
}