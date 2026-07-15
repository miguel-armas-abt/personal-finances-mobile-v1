import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/app/preferences/account_preferences.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/commons/config/app_config.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/persistence/secure_token_storage.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/auth_user.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/model/user_session.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/auth_repository_impl.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/google_identity_data_source.dart';

const _config = AppConfig(
  apiBaseUrl: 'https://example.invalid',
  callerName: 'test',
  googleClientId: null,
  googleWebClientId: null,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ApiTransport transport;
  late TokenStorage tokens;
  late AuthRepositoryImpl repository;
  late _Api adapter;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    tokens = TokenStorage(const FlutterSecureStorage());
    await tokens.saveTokens(
      accessToken: 'old-access',
      refreshToken: 'old-refresh',
    );
    transport = ApiTransport(_config, tokens);
    repository = AuthRepositoryImpl(transport, _Identity(_config), tokens);
    adapter = _Api();
    transport.dio.httpClientAdapter = adapter;
  });

  tearDown(() async {
    transport.dio.close(force: true);
    await tokens.dispose();
  });

  Future<void> request() => transport.run(() async {
    await transport.dio.get<void>(
      '/protected',
      options: Options(
        headers: {'Authorization': await transport.authorization()},
      ),
    );
  });

  test(
    'concurrent expired requests rotate once and replay with the new token',
    () async {
      final requests = Future.wait([request(), request()]);
      await adapter.refreshStarted.future;
      adapter.completeRefresh(200);

      await requests;

      expect(adapter.refreshes, 1);
      expect(adapter.replayed, 2);
      expect(await tokens.readRefreshToken(), 'new-refresh');
    },
  );

  test('a rejected refresh tells the app to sign in again', () async {
    final expiration = tokens.sessionExpired.first;
    final pending = expectLater(request(), throwsA(isA<UnauthorizedFailure>()));
    await adapter.refreshStarted.future;
    adapter.completeRefresh(401);

    await pending;
    await expiration;
    expect(await tokens.readRefreshToken(), isNull);
    expect(adapter.replayed, 0);
  });

  test(
    'a transient refresh failure keeps the session for a later retry',
    () async {
      final pending = expectLater(request(), throwsA(isA<RemoteFailure>()));
      await adapter.refreshStarted.future;
      adapter.completeRefresh(503);

      await pending;
      expect(await tokens.readRefreshToken(), 'old-refresh');
      expect(adapter.replayed, 0);
    },
  );

  test('logout discards an in-flight refresh response', () async {
    final pending = expectLater(request(), throwsA(isA<CancelledFailure>()));
    await adapter.refreshStarted.future;
    await repository.signOut();
    adapter.completeRefresh(200);

    await pending;
    expect(await tokens.readAccessToken(), isNull);
    expect(await tokens.readRefreshToken(), isNull);
    expect(adapter.replayed, 0);
  });

  test(
    'an external 401 keeps the app session without attempting refresh',
    () async {
      adapter.rejectedOrigin = 'PARTNER';
      adapter.completeRefresh(503);
      await expectLater(request(), throwsA(isA<RemoteFailure>()));

      expect(adapter.refreshes, 0);
      expect(await tokens.readRefreshToken(), 'old-refresh');
    },
  );

  test('a second unauthorized result is not retried again', () async {
    adapter.rejectReplacement = true;
    final pending = expectLater(request(), throwsA(isA<UnauthorizedFailure>()));
    await adapter.refreshStarted.future;
    adapter.completeRefresh(200);

    await pending;
    expect(adapter.refreshes, 1);
    expect(adapter.replayed, 1);
  });

  test(
    'changing the remote language uses settings without a provider cycle',
    () async {
      final container = ProviderContainer(
        overrides: [
          appConfigProvider.overrideWithValue(_config),
          tokenStorageProvider.overrideWithValue(tokens),
        ],
      );
      addTearDown(container.dispose);
      container.read(transportProvider).dio.httpClientAdapter = adapter;
      final preferences = container.read(preferencesProvider.notifier);
      preferences.useAccount(
        const UserSession(
          accessToken: 'old-access',
          refreshToken: 'old-refresh',
          expiresIn: 300,
          user: AuthUser(
            id: 'account',
            email: 'account@example.invalid',
            fullName: 'Test Account',
            plan: 'FREE',
            gmailConnected: false,
          ),
          preferences: AccountPreferences(timeZone: 'UTC', language: 'es'),
        ),
      );

      await preferences.setLanguage('en');

      expect(container.read(preferencesProvider).language, 'en');
      expect(adapter.updatedLanguage, 'en');
    },
  );
}

class _Identity extends GoogleIdentityDataSource {
  _Identity(super.config);

  @override
  Future<void> signOut() async {}
}

class _Api implements HttpClientAdapter {
  final refreshStarted = Completer<void>();
  final _refreshResult = Completer<int>();
  int refreshes = 0;
  int replayed = 0;
  bool rejectReplacement = false;
  String? rejectedOrigin;
  String? updatedLanguage;

  void completeRefresh(int status) => _refreshResult.complete(status);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.endsWith('/personal-finances/preferences')) {
      final payload =
          jsonDecode(options.data as String) as Map<String, dynamic>;
      updatedLanguage = payload['language'] as String?;
      return _response(200, {'timeZone': 'UTC', 'language': updatedLanguage});
    }
    if (options.path.endsWith('/auth/refresh')) {
      refreshes++;
      if (!refreshStarted.isCompleted) refreshStarted.complete();
      final status = await _refreshResult.future;
      return _response(
        status,
        status == 200
            ? {
                'accessToken': 'new-access',
                'refreshToken': 'new-refresh',
                'expiresIn': 300,
                'user': {
                  'id': 'account',
                  'email': 'account@example.invalid',
                  'fullName': 'Test Account',
                  'plan': 'FREE',
                },
              }
            : {},
      );
    }
    final authorization = options.headers.entries
        .firstWhere((entry) => entry.key.toLowerCase() == 'authorization')
        .value;
    if (authorization != 'Bearer new-access') {
      return _response(401, {'origin': rejectedOrigin});
    }
    replayed++;
    return _response(rejectReplacement ? 401 : 200, {});
  }

  ResponseBody _response(int status, Map<String, Object?> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
