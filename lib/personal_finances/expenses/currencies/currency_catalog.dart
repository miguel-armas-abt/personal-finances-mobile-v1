import 'package:finances_api/finances_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';

final currenciesProvider = FutureProvider.autoDispose<List<CurrencyCode>>((
  ref,
) {
  return CurrencyRepository(ref.watch(transportProvider)).list();
});

class CurrencyRepository {
  CurrencyRepository(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getCurrencyApi();

  final ApiTransport _transport;
  final CurrencyApi _api;

  Future<List<CurrencyCode>> list() => _transport.run(() async {
    final response = await _api.listCurrencies(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('listCurrencies'),
    );
    return List.unmodifiable(
      requireValue(response.data, 'currencies')
          .where((item) => item.enabled == true)
          .map(
            (item) => CurrencyCode(
              requireValue(item.code, 'currency code'),
              requireValue(item.symbol, 'currency symbol'),
              name: requireValue(item.name, 'currency name'),
              decimalPrecision: requireValue(
                item.decimalPrecision,
                'currency precision',
              ),
            ),
          ),
    );
  });
}
