import 'package:dio/dio.dart';
import '../config/env.dart';

/// Thin, single Dio instance for the whole app. Feature code never
/// constructs its own HTTP client — everything goes through ContentApi,
/// which wraps this (§33: "The UI must not directly manage raw HTTP
/// requests").
class DioClient {
  DioClient._();

  static Dio? _instance;

  static Dio get instance {
    return _instance ??= Dio(
      BaseOptions(
        baseUrl: Env.contentBaseUrl,
        connectTimeout: Env.networkTimeout,
        receiveTimeout: Env.networkTimeout,
        headers: {'Accept': 'application/json'},
      ),
    )..interceptors.add(
        InterceptorsWrapper(
          onError: (error, handler) {
            // Never leak raw exceptions to the UI (§39). Callers translate
            // DioException into ContentApiFailure below.
            handler.next(error);
          },
        ),
      );
  }
}
