import 'package:personal_finances_mobile_v1/app/settings/repository/personal_finances_settings_repository.dart';
import 'package:finances_api/finances_api.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/logging/app_logger.dart';
import 'package:personal_finances_mobile_v1/commons/persistence/secure_token_storage.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/mapper/session_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/user_session.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/auth_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/google_identity_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._transport,
    this._identity,
    this._tokens, [
    this._preferences,
  ]) : _api = FinancesApi(dio: _transport.dio).getAuthApi() {
    _transport.configureSessionRenewal(
      generation: () => _generation,
      refresh: _recoverAuthorization,
    );
  }

  final ApiTransport _transport;
  final GoogleIdentityDataSource _identity;
  final TokenStorage _tokens;
  final AuthApi _api;
  final PersonalFinancesSettingsRepository? _preferences;
  Future<UserSession?>? _restoration;
  Future<UserSession?>? _renewal;
  int _generation = 0;

  @override
  Future<UserSession> signInWithGoogle() async {
    final generation = ++_generation;
    _renewal = null;
    try {
      final idToken = await _identity.signInAndReadIdToken();
      return await _transport.run(() async {
        final response = await _api.signInWithGoogle(
          callerName: _transport.callerName,
          traceParent: _transport.trace(),
          extra: _transport.operation('signInWithGoogle'),
          signInRequestDto: SignInRequestDto(idToken: idToken),
        );
        final session = mapSession(requireValue(response.data, 'session'));
        await _persistTokens(session, generation);
        return _withPreferences(session, generation);
      });
    } on GoogleSignInException catch (error) {
      AppLogger.warning(
        'Inicio de sesión con Google: ${error.code.name}',
        name: 'auth',
      );
      if (error.code == GoogleSignInExceptionCode.clientConfigurationError) {
        throw const ValidationFailure(
          'Revisa la configuración OAuth de Google para esta compilación.',
        );
      }
      throw const ValidationFailure(
        'No se completó el inicio de sesión con Google.',
      );
    }
  }

  @override
  Future<UserSession?> restoreSession() async {
    final active = _restoration;
    if (active != null) return active;
    final refresh = _restore(_generation);
    _restoration = refresh;
    try {
      return await refresh;
    } finally {
      _restoration = null;
    }
  }

  Future<UserSession?> _restore(int generation) async {
    final session = await _renew(generation);
    if (session == null) return null;
    return _withPreferences(session, generation);
  }

  Future<bool> _recoverAuthorization(String rejected, int generation) async {
    if (generation != _generation) return false;
    final accessToken = await _tokens.readAccessToken();
    if (generation != _generation || accessToken == null) return false;
    if ('Bearer $accessToken' != rejected) return true;
    return await _renew(generation) != null;
  }

  Future<UserSession?> _renew(int generation) async {
    if (generation != _generation) return null;
    final active = _renewal;
    if (active != null) return active;
    final renewal = _refresh(generation);
    _renewal = renewal;
    try {
      return await renewal;
    } finally {
      if (identical(_renewal, renewal)) _renewal = null;
    }
  }

  Future<UserSession?> _refresh(int generation) async {
    final token = await _tokens.readRefreshToken();
    if (generation != _generation) return null;
    if (token == null || token.isEmpty) {
      if (await _tokens.readAccessToken() != null) {
        await _expireSession(generation);
      }
      return null;
    }
    try {
      return await _transport.run(() async {
        final response = await _api.refreshToken(
          callerName: _transport.callerName,
          traceParent: _transport.trace(),
          extra: _transport.operation('refreshToken'),
          refreshTokenRequestDto: RefreshTokenRequestDto(refreshToken: token),
        );
        final session = mapSession(requireValue(response.data, 'session'));
        await _persistTokens(session, generation);
        return session;
      });
    } on UnauthorizedFailure {
      await _expireSession(generation);
      return null;
    }
  }

  Future<void> _expireSession(int generation) async {
    if (generation != _generation) return;
    final expiredGeneration = ++_generation;
    await _tokens.clear();
    if (expiredGeneration == _generation) _tokens.notifySessionExpired();
  }

  Future<void> _persistTokens(UserSession session, int generation) async {
    if (generation != _generation) throw const CancelledFailure();
    await _tokens.saveTokens(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );
    if (generation != _generation) throw const CancelledFailure();
  }

  Future<UserSession> _withPreferences(
    UserSession session,
    int generation,
  ) async {
    if (generation != _generation) throw const CancelledFailure();
    final preferences = _preferences;
    if (preferences == null) return session;
    try {
      final settings = await preferences.getUserPreferences();
      if (generation != _generation) throw const CancelledFailure();
      return UserSession(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        expiresIn: session.expiresIn,
        user: session.user,
        preferences: settings,
      );
    } on NotFoundFailure {
      if (generation != _generation) throw const CancelledFailure();
      return session;
    }
  }

  @override
  Future<void> signOut() async {
    _generation++;
    _renewal = null;
    await _tokens.clear();
    try {
      await _identity.signOut();
    } on GoogleSignInException {
      throw const ValidationFailure(
        'La sesi\u00f3n local se cerr\u00f3. Google no complet\u00f3 el cierre.',
      );
    }
  }

  @override
  Future<String> requestGmailAccessToken() async {
    try {
      return await _identity.requestGmailAccessToken();
    } on GoogleSignInException {
      throw const ValidationFailure(
        'No se pudo autorizar la sincronización con Gmail.',
      );
    }
  }

  @override
  Future<String?> requestGmailAccessTokenIfAuthorized() async {
    try {
      return await _identity.requestGmailAccessTokenIfAuthorized();
    } on GoogleSignInException catch (error) {
      AppLogger.warning(
        'No se pudo renovar el acceso Gmail: ${error.code.name}',
        name: 'auth',
      );
      return null;
    }
  }
}
