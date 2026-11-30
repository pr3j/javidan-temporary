import 'package:dio/dio.dart';
import 'dio_client.dart';

/// Human-readable failure reasons — never surfaced as raw HTTP codes or
/// exception text (§6, §35, §39).
enum ContentApiFailureReason {
  offline,
  timeout,
  serverUnavailable,
  malformedResponse,
  incompatibleSchema,
  unknown,
}

class ContentApiFailure implements Exception {
  const ContentApiFailure(this.reason, {this.debugMessage});
  final ContentApiFailureReason reason;
  final String? debugMessage;

  @override
  String toString() => 'ContentApiFailure(${reason.name}${debugMessage != null ? ': $debugMessage' : ''})';
}

/// Interface for ContentApi so the sync engine can be unit-tested with a
/// fake implementation instead of a real Dio client — see
/// test/sync/sync_service_test.dart.
abstract class ContentApiBase {
  Future<Map<String, dynamic>> fetchManifest();
  Future<Map<String, dynamic>> fetchContent(String relativePath);
  Future<List<Map<String, dynamic>>> fetchContentList(String relativeIndexPath);
}

/// The ONLY place in the app that talks to the remote archive over HTTP.
/// Repositories call this; the sync engine calls this; nothing else does.
class ContentApi implements ContentApiBase {
  ContentApi({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  /// Fetches /manifest.json — see §5. Kept intentionally small so it can be
  /// polled cheaply to check for updates.
  @override
  Future<Map<String, dynamic>> fetchManifest() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/manifest.json');
      final data = response.data;
      if (data == null) {
        throw const ContentApiFailure(ContentApiFailureReason.malformedResponse);
      }
      return data;
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  /// Fetches a single content file, e.g. `content/people/rudaki.json`.
  @override
  Future<Map<String, dynamic>> fetchContent(String relativePath) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/$relativePath');
      final data = response.data;
      if (data == null) {
        throw const ContentApiFailure(ContentApiFailureReason.malformedResponse);
      }
      return data;
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  /// Fetches a whole content directory listing, e.g. all people records for
  /// a dataset delta. Real archives will likely expose an index file per
  /// dataset (content/people/index.json) rather than directory listing.
  @override
  Future<List<Map<String, dynamic>>> fetchContentList(String relativeIndexPath) async {
    try {
      final response = await _dio.get<List<dynamic>>('/$relativeIndexPath');
      final data = response.data;
      if (data == null) {
        throw const ContentApiFailure(ContentApiFailureReason.malformedResponse);
      }
      return data.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  ContentApiFailure _translate(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return ContentApiFailure(ContentApiFailureReason.timeout, debugMessage: e.message);
      case DioExceptionType.connectionError:
        return ContentApiFailure(ContentApiFailureReason.offline, debugMessage: e.message);
      case DioExceptionType.badResponse:
        return ContentApiFailure(ContentApiFailureReason.serverUnavailable, debugMessage: '${e.response?.statusCode}');
      default:
        return ContentApiFailure(ContentApiFailureReason.unknown, debugMessage: e.message);
    }
  }
}
