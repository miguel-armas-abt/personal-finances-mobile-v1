import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Preferences {
  const Preferences({this.currency = 'PEN', this.language = 'es'});

  final String currency;
  final String language;

  static const _storage = FlutterSecureStorage();
  static const _currencyKey = 'preferred_currency';
  static const _languageKey = 'preferred_language';

  static Future<Preferences> restore() async {
    final currency = await _storage.read(key: _currencyKey);
    final language = await _storage.read(key: _languageKey);
    return Preferences(
      currency: currency != null && RegExp(r'^[A-Z]{3}$').hasMatch(currency)
          ? currency
          : 'PEN',
      language: language == 'en' ? 'en' : 'es',
    );
  }
}

final initialPreferencesProvider = Provider((ref) => const Preferences());
final preferencesProvider =
    NotifierProvider<PreferencesController, Preferences>(
      PreferencesController.new,
    );

class PreferencesController extends Notifier<Preferences> {
  @override
  Preferences build() => ref.watch(initialPreferencesProvider);

  Future<void> setCurrency(String code) async {
    await Preferences._storage.write(
      key: Preferences._currencyKey,
      value: code,
    );
    if (!ref.mounted) return;
    state = Preferences(currency: code, language: state.language);
  }

  Future<void> setLanguage(String code) async {
    await Preferences._storage.write(
      key: Preferences._languageKey,
      value: code,
    );
    if (!ref.mounted) return;
    state = Preferences(currency: state.currency, language: code);
  }
}
