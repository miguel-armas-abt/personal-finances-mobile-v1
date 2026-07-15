import 'dart:convert';

import 'package:finances_api/finances_api.dart' hide MovementSummary;
import 'package:personal_finances_mobile_v1/commons/logging/app_logger.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/utils/backend_date_time_format.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/movement.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_summary.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/mapper/movement_summary_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/movement_reader.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/mapper/movement_response_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/gmail_movement_importer.dart';

import 'package:personal_finances_mobile_v1/personal_finances/movements/model/movement_filter.dart';

class MovementRepository
    implements MovementReader, MovementFilterReader, GmailMovementImporter {
  MovementRepository(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getMovementApi();

  final ApiTransport _transport;
  final MovementApi _api;

  @override
  Future<MovementPage<Movement>> searchMovements({
    required DateTime from,
    required DateTime to,
    required bool includeUndated,
    String? encodedCursor,
  }) => _search(
    from: from,
    to: to,
    includeUndated: includeUndated,
    encodedCursor: encodedCursor,
  );

  @override
  Future<MovementPage<Movement>> filterMovements(
    MovementFilter filter, {
    String? encodedCursor,
  }) => _search(
    from: filter.from,
    to: filter.to,
    text: filter.text,
    categoryId: filter.categoryId,
    currency: filter.currency,
    direction: switch (filter.scope) {
      MovementSearchScope.all => TransactionScope.ALL,
      MovementSearchScope.expense => TransactionScope.EXPENSE,
      MovementSearchScope.income => TransactionScope.INCOME,
    },
    encodedCursor: encodedCursor,
  );

  Future<MovementPage<Movement>> _search({
    DateTime? from,
    DateTime? to,
    String? text,
    String? categoryId,
    String? currency,
    TransactionScope direction = TransactionScope.ALL,
    bool includeUndated = false,
    String? encodedCursor,
  }) => _transport.run(() async {
    final trace = _transport.trace();
    final response = await _api.searchMovements(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: trace,
      extra: _transport.operation('searchMovements'),
      direction: direction,
      includeUndated: includeUndated ? true : null,
      from: from == null ? null : formatBackendUtcDateTime(from),
      to: to == null ? null : formatBackendUtcDateTime(to),
      text: text,
      categoryId: categoryId,
      currency: currency,
      encodedCursor: _optionalText(encodedCursor),
    );
    return mapMovementPage(
      requireValue(response.data, 'movement page'),
      map: mapMovement,
      onInvalidMovement: (index, error) {
        AppLogger.warning(
          jsonEncode({
            'event': 'movements.invalidRecord',
            'traceId': trace.split('-')[1],
            'index': index,
            'reason': error.message,
          }),
          name: 'app.movements',
        );
      },
    );
  });

  @override
  Future<MovementSummary> summarize({
    required DateTime from,
    required DateTime to,
    required String targetCurrency,
  }) => _transport.run(() async {
    final response = await _api.getMovementSummary(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('getMovementSummary'),
      from: formatBackendUtcDateTime(from),
      to: formatBackendUtcDateTime(to),
      targetCurrency: targetCurrency,
    );
    return mapMovementSummary(requireValue(response.data, 'movement summary'));
  });

  @override
  Future<List<String>> sync(String gmailAccessToken) =>
      _transport.run(() async {
        final response = await _api.syncMovements(
          authorization: await _transport.authorization(),
          callerName: _transport.callerName,
          traceParent: _transport.trace(),
          extra: _transport.operation(
            'syncMovements',
            receiveTimeout: Duration.zero,
          ),
          gmailAccessToken: gmailAccessToken,
        );
        if (response.statusCode == 204) return const [];
        return List.unmodifiable(
          requireValue(response.data?.gmailMessageIds, 'synced IDs'),
        );
      });
}

String? _optionalText(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
