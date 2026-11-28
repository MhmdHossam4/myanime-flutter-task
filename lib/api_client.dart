import 'package:dio/dio.dart';

class ApiClient {
  // Singleton: بيضمن إن التطبيق كله بيستخدم نسخة Dio واحدة فقط (A3)
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio dio;

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: "https://kitsu.app/api/edge",
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 10),
        headers: {
          "Accept": "application/vnd.api+json",
          "Content-Type": "application/vnd.api+json",
        },
      ),
    );
  }
}