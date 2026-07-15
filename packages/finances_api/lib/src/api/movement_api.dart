//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:finances_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:finances_api/src/model/error_dto.dart';
import 'package:finances_api/src/model/movement_search_response_dto.dart';
import 'package:finances_api/src/model/movement_summary.dart';
import 'package:finances_api/src/model/movement_sync_response_dto.dart';
import 'package:finances_api/src/model/transaction_scope.dart';

class MovementApi {
  final Dio _dio;

  const MovementApi(this._dio);

  /// Consultar totales del calendario por dirección.
  ///
  ///
  /// Parameters:
  /// * [authorization]
  /// * [callerName]
  /// * [traceParent]
  /// * [from]
  /// * [to]
  /// * [targetCurrency]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MovementSummary] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MovementSummary>> getMovementSummary({
    required String authorization,
    required String callerName,
    required String traceParent,
    required String from,
    required String to,
    String? targetCurrency,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/movements/summary';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        r'Authorization': authorization,
        r'caller-name': callerName,
        r'trace-parent': traceParent,
        ...?headers,
      },
      extra: <String, dynamic>{'secure': <Map<String, String>>[], ...?extra},
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      r'from': from,
      r'to': to,
      if (targetCurrency != null) r'targetCurrency': targetCurrency,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MovementSummary? _responseData;

    try {
      final rawData = _response.data;
      _responseData = rawData == null
          ? null
          : deserialize<MovementSummary, MovementSummary>(
              rawData,
              'MovementSummary',
              growable: true,
            );
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MovementSummary>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Buscar movimientos de un usuario.
  /// La operación busca los movimientos de un usuario aplicando filtros opcionales y paginación basada en cursor.
  ///
  /// Parameters:
  /// * [authorization]
  /// * [callerName]
  /// * [traceParent]
  /// * [recipient]
  /// * [text] - Fragmento literal del comentario o destinatario, sin distinguir mayúsculas.
  /// * [categoryId] - Identificador de la categoría del usuario.
  /// * [currency] - Moneda del gasto.
  /// * [from]
  /// * [to]
  /// * [includeUndated] - Incluye movimientos sin fecha aunque se especifique un intervalo de fechas.
  /// * [encodedCursor] - Cursor codificado para obtener la siguiente página de resultados.
  /// * [direction] - Usa EXPENSE cuando se omite.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MovementSearchResponseDto] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MovementSearchResponseDto>> searchMovements({
    required String authorization,
    required String callerName,
    required String traceParent,
    String? recipient,
    String? text,
    String? categoryId,
    String? currency,
    String? from,
    String? to,
    bool? includeUndated,
    String? encodedCursor,
    TransactionScope? direction,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/movements';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        r'Authorization': authorization,
        r'caller-name': callerName,
        r'trace-parent': traceParent,
        ...?headers,
      },
      extra: <String, dynamic>{'secure': <Map<String, String>>[], ...?extra},
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (recipient != null) r'recipient': recipient,
      if (text != null) r'text': text,
      if (categoryId != null) r'categoryId': categoryId,
      if (currency != null) r'currency': currency,
      if (from != null) r'from': from,
      if (to != null) r'to': to,
      if (includeUndated != null) r'includeUndated': includeUndated,
      if (encodedCursor != null) r'encodedCursor': encodedCursor,
      if (direction != null) r'direction': direction,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MovementSearchResponseDto? _responseData;

    try {
      final rawData = _response.data;
      _responseData = rawData == null
          ? null
          : deserialize<MovementSearchResponseDto, MovementSearchResponseDto>(
              rawData,
              'MovementSearchResponseDto',
              growable: true,
            );
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MovementSearchResponseDto>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Sincronizar nuevos movimientos desde la bandeja de correo electrónico del usuario.
  /// La operación busca nuevos mensajes de Gmail a partir del último checkpoint registrado, extrae los movimientos encontrados y los guarda en base de datos.  Si se guardaron nuevos movimientos, devuelve una lista con sus &#x60;gmailMessageId&#x60;.  Si no se guardó ningún movimiento, responde sin contenido.
  ///
  /// Parameters:
  /// * [authorization]
  /// * [gmailAccessToken]
  /// * [callerName]
  /// * [traceParent]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MovementSyncResponseDto] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MovementSyncResponseDto>> syncMovements({
    required String authorization,
    required String gmailAccessToken,
    required String callerName,
    required String traceParent,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/movements/sync';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        r'Authorization': authorization,
        r'gmail-access-token': gmailAccessToken,
        r'caller-name': callerName,
        r'trace-parent': traceParent,
        ...?headers,
      },
      extra: <String, dynamic>{'secure': <Map<String, String>>[], ...?extra},
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MovementSyncResponseDto? _responseData;

    try {
      final rawData = _response.data;
      _responseData = rawData == null
          ? null
          : deserialize<MovementSyncResponseDto, MovementSyncResponseDto>(
              rawData,
              'MovementSyncResponseDto',
              growable: true,
            );
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MovementSyncResponseDto>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }
}
