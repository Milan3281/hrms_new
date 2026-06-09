import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/logger.dart';
import '../../utils/toast_utils.dart';
import '../../services/api_service.dart';
import 'package:flutter/foundation.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late Dio dio;

  factory DioClient() {
    return _instance;
  }

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiService.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('access_token');
          
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Content-Type'] = 'application/json';
          options.headers['Accept'] = 'application/json';

          appLogger.i(
              "API REQUEST => [${options.method}] ${options.uri}\nHEADERS => ${options.headers}\nPAYLOAD => ${options.data}");
          
          return handler.next(options);
        },
        onResponse: (response, handler) {
          appLogger.i(
              "API RESPONSE => [${response.statusCode}] ${response.requestOptions.uri}\nBODY => ${response.data}");
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          appLogger.e(
              "API ERROR => [${e.response?.statusCode}] ${e.requestOptions.uri}\nERROR => ${e.message}\nRESPONSE => ${e.response?.data}");

          if (e.response?.statusCode == 401) {
            // Unauthenticated or Token Expired
            ToastUtils.showError("Session Expired. Please Login Again");
            
            // Clear local session data to force logout on next check
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('access_token');
            await prefs.remove('refresh_token');
            await prefs.remove('auth_user');
          } else if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
            ToastUtils.showError("Network Connection Failed / Timeout");
          } else if (e.response != null) {
            final msg = e.response?.data['message'] ?? "Operation Failed";
            ToastUtils.showError(msg);
          } else {
            ToastUtils.showError("Something Went Wrong");
          }

          return handler.next(e);
        },
      ),
    );
  }
}
