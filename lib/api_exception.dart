import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException("Connection timed out. Please try again.");
      case DioExceptionType.sendTimeout:
        return const ApiException("Sending the request took too long.");
      case DioExceptionType.receiveTimeout:
        return const ApiException("The server took too long to respond.");
      case DioExceptionType.transformTimeout:
        return const ApiException("Processing the response took too long.");
      case DioExceptionType.connectionError:
        return const ApiException("No internet connection.");
      case DioExceptionType.cancel:
        return const ApiException("Request was cancelled.");
      case DioExceptionType.badCertificate:
        return const ApiException("Secure connection failed (bad certificate).");
      case DioExceptionType.badResponse:
        return ApiException._fromBadResponse(e.response);
      case DioExceptionType.unknown:
        return const ApiException("Something went wrong. Please try again.");
    }
  }

  factory ApiException._fromBadResponse(Response? response) {
    final code = response?.statusCode;
    final data = response?.data;

    // 1. لو السيرفر باعت مصفوفة errors ناخد errors[0].detail (A2)
    if (data is Map<String, dynamic> &&
        data["errors"] is List &&
        (data["errors"] as List).isNotEmpty) {
      final firstError = (data["errors"] as List).first;
      if (firstError is Map<String, dynamic> && firstError["detail"] != null) {
        return ApiException(firstError["detail"].toString(), statusCode: code);
      }
    }

    // 2. رسائل واضحة حسب كود الخطأ (A2)
    switch (code) {
      case 400:
        return ApiException("Bad request: invalid parameters.", statusCode: code);
      case 401:
        return ApiException("Unauthorized. Please log in again.", statusCode: code);
      case 403:
        return ApiException("You don't have permission to do this.", statusCode: code);
      case 404:
        return ApiException("Requested data was not found.", statusCode: code);
      case 406:
        return ApiException(
          "Not Acceptable (406): Server requires JSON:API Accept header.",
          statusCode: code,
        );
      case 429:
        return ApiException("Too many requests. Slow down a little.", statusCode: code);
      case 500:
      case 502:
      case 503:
        return ApiException("Server error. Please try again later.", statusCode: code);
      default:
        return ApiException("Unexpected error ($code).", statusCode: code);
    }
  }

  @override
  String toString() => message;
}