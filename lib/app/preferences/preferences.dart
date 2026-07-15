import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Preferences {
  const Preferences({String? currency, String? language})
    : currency = currency ?? 'PEN',
      language = language ?? 'es',
      hasCurrencyPreference = currency != null,
      hasLanguagePreference = language != null;

  final String currency;
  final String language;
  final bool hasCurrencyPreference;
  final bool hasLanguagePreference;

  static const _storage = FlutterSecureStorage();
  static const _currencyKey = 'preferred_currency';
  static const _languageKey = 'preferred_language';

  static Future<Preferences> restore() async {
    final currency = await _storage.read(key: _currencyKey);
    final language = await _storage.read(key: _languageKey);
    return Preferences(
      currency: currency != null && RegExp(r'^[A-Z]{3}$').hasMatch(currency)
          ? currency
          : null,
      language: language == 'en' || language == 'es' ? language : null,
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
    state = Preferences(
      currency: code,
      language: state.hasLanguagePreference ? state.language : null,
    );
  }

  Future<void> setLanguage(String code) async {
    await Preferences._storage.write(
      key: Preferences._languageKey,
      value: code,
    );
    if (!ref.mounted) return;
    state = Preferences(
      currency: state.hasCurrencyPreference ? state.currency : null,
      language: code,
    );
  }
}
