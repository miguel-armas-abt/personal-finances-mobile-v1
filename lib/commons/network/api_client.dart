import 'package:dio/dio.dart';
import 'package:personal_finances_mobile_v1/commons/config/rest_log_config.dart';
import 'package:personal_finances_mobile_v1/commons/logging/app_logger.dart';
import 'package:personal_finances_mobile_v1/commons/config/app_config.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/errors/failure_mapper.dart';
import 'package:personal_finances_mobile_v1/commons/persistence/secure_token_storage.dart';
import 'package:personal_finances_mobile_v1/commons/utils/trace_parent.dart';
import 'package:personal_finances_mobile_v1/commons/network/rest_log_interceptor.dart';

class ApiTransport {
  ApiTransport(AppConfig config, this._tokens)
    : callerName = config.callerName,
      dio = Dio(
        BaseOptions(
          baseUrl: config.apiBaseUrl,
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 20),
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          final timeout = request.extra[_receiveTimeoutKey];
          if (timeout is Duration) request.receiveTimeout = timeout;
          handler.next(request);
        },
      ),
    );
    dio.interceptors.add(
      RestLogInterceptor(
        config: RestLogConfig.fromEnvironment(),
        traceHeaderName: 'trace-parent',
        write: AppLogger.rest,
      ),
    );
  }

  static const _receiveTimeoutKey = 'operationReceiveTimeout';

  final String callerName;
  final Dio dio;
  final TokenStorage _tokens;
  ({int Function() generation, Future<bool> Function(String, int) refresh})?
  _sessionRenewal;

  void configureSessionRenewal({
    required int Function() generation,
    required Future<bool> Function(String, int) refresh,
  }) => _sessionRenewal = (generation: generation, refresh: refresh);

  Future<String> authorization() async {
    final token = await _tokens.readAccessToken();
    if (token == null || token.isEmpty) throw const UnauthorizedFailure();
    return 'Bearer $token';
  }

  String trace() => createTraceParent();

  Map<String, Object?> operation(String name, {Duration? receiveTimeout}) => {
    RestLogInterceptor.operationKey: name,
    _receiveTimeoutKey: ?receiveTimeout,
  };

  Future<T> run<T>(Future<T> Function() action) async {
    final renewal = _sessionRenewal;
    final generation = renewal?.generation();
    try {
      try {
        return await action();
      } on DioException catch (error) {
        // Access-token 401s are rejected by server authentication before a route runs.
        final authorization = error.requestOptions.headers.entries
            .where((entry) => entry.key.toLowerCase() == 'authorization')
            .firstOrNull
            ?.value;
        if (renewal == null ||
            generation == null ||
            error.response?.statusCode != 401 ||
            isExternalUnauthorized(error) ||
            authorization is! String ||
            !authorization.startsWith('Bearer ') ||
            error.requestOptions.cancelToken?.isCancelled == true ||
            !await renewal.refresh(authorization, generation)) {
          rethrow;
        }
        if (generation != renewal.generation() ||
            error.requestOptions.cancelToken?.isCancelled == true) {
          throw const CancelledFailure();
        }
        return await action();
      }
    } on DioException catch (error) {
      throw mapDioException(error);
    } on FormatException {
      throw const DecodingFailure();
    }
  }
}

T requireValue<T>(T? value, String field) {
  if (value == null || (value is String && value.trim().isEmpty)) {
    throw FormatException('Missing $field');
  }
  return value;
}
