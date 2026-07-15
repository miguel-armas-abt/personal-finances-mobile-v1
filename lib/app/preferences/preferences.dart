import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/user_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';

class Preferences {
  const Preferences({
    String? currency,
    String? language,
    this.timeZone = 'America/Lima',
  }) : currency = currency ?? 'PEN',
       language = language ?? 'es',
       hasCurrencyPreference = currency != null,
       hasLanguagePreference = language != null;

  final String currency;
  final String language;
  final String timeZone;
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

final expenseTimeZoneProvider = Provider<ExpenseTimeZone>((ref) {
  return ExpenseTimeZone(
    ref.watch(preferencesProvider.select((p) => p.timeZone)),
  );
});

final initialPreferencesProvider = Provider((ref) => const Preferences());
final preferencesProvider =
    NotifierProvider<PreferencesController, Preferences>(
      PreferencesController.new,
    );

class PreferencesController extends Notifier<Preferences> {
  String? _accountId;
  bool _remote = false;

  @override
  Preferences build() => ref.watch(initialPreferencesProvider);

  void useAccount(UserSession session) {
    final saved = session.preferences;
    if (saved != null && !ExpenseTimeZone.supports(saved.timeZone)) {
      throw const DecodingFailure(
        'La zona horaria de la cuenta no está disponible. Actualiza la app.',
      );
    }
    _accountId = session.user.id;
    _remote = saved != null;
    final local = ref.read(initialPreferencesProvider);
    state = Preferences(
      currency:
          saved?.currency ??
          (local.hasCurrencyPreference ? local.currency : null),
      language:
          saved?.language ??
          (local.hasLanguagePreference ? local.language : null),
      timeZone: saved?.timeZone ?? local.timeZone,
    );
  }

  void clearAccount() {
    _accountId = null;
    _remote = false;
    state = ref.read(initialPreferencesProvider);
  }

  Future<void> setCurrency(String code) async {
    final account = _accountId;
    if (_remote) {
      await ref
          .read(personalSettingsRepositoryProvider)
          .updateUserPreferences(currency: code);
    } else {
      await Preferences._storage.write(
        key: Preferences._currencyKey,
        value: code,
      );
    }
    if (!ref.mounted || _accountId != account) return;
    state = Preferences(
      timeZone: state.timeZone,
      currency: code,
      language: state.hasLanguagePreference ? state.language : null,
    );
  }

  Future<void> setLanguage(String code) async {
    final account = _accountId;
    if (_remote) {
      await ref
          .read(personalSettingsRepositoryProvider)
          .updateUserPreferences(language: code);
    } else {
      await Preferences._storage.write(
        key: Preferences._languageKey,
        value: code,
      );
    }
    if (!ref.mounted || _accountId != account) return;
    state = Preferences(
      timeZone: state.timeZone,
      language: code,
      currency: state.hasCurrencyPreference ? state.currency : null,
    );
  }

  Future<void> setTimeZone(String id) async {
    if (!ExpenseTimeZone.supports(id)) {
      throw const ValidationFailure('Zona horaria inválida.');
    }
    final account = _accountId;
    final saved = await ref
        .read(personalSettingsRepositoryProvider)
        .updateUserPreferences(timeZone: id);
    if (!ref.mounted || _accountId != account) return;
    _remote = true;
    state = Preferences(
      timeZone: saved.timeZone,
      currency: state.hasCurrencyPreference ? state.currency : null,
      language: state.hasLanguagePreference ? state.language : null,
    );
  }
}
