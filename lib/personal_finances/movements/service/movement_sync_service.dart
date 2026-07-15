import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/repository/auth_repository.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/repository/gmail_movement_importer.dart';

class MovementSyncService {
  MovementSyncService(this._auth, this._importer);

  final AuthRepository _auth;
  final GmailMovementImporter _importer;
  final _pendingImports = <String, Future<List<String>>>{};

  Future<List<String>> syncFromGmail({
    required bool Function() isActive,
    required void Function() onImportFinished,
  }) async {
    final token = await _auth.requestGmailAccessToken();
    if (!isActive()) throw const CancelledFailure();
    return _syncAndNotify(
      token,
      isActive,
      onImportFinished,
      refreshWhenEmpty: true,
    );
  }

  Future<List<String>?> syncIfGmailAuthorized({
    required bool Function() isActive,
    required void Function() onImportFinished,
  }) async {
    final token = await _auth.requestGmailAccessTokenIfAuthorized();
    if (token == null || token.isEmpty) return null;
    if (!isActive()) throw const CancelledFailure();
    return _syncAndNotify(
      token,
      isActive,
      onImportFinished,
      refreshWhenEmpty: false,
    );
  }

  Future<List<String>> _syncAndNotify(
    String token,
    bool Function() isActive,
    void Function() onImportFinished, {
    required bool refreshWhenEmpty,
  }) async {
    var shouldRefresh = true;
    try {
      final imported = await _sync(token);
      shouldRefresh = refreshWhenEmpty || imported.isNotEmpty;
      return imported;
    } finally {
      if (shouldRefresh && isActive()) onImportFinished();
    }
  }

  Future<List<String>> _sync(String token) async {
    final pending = _pendingImports[token];
    if (pending != null) return pending;
    final request = _importer.sync(token);
    _pendingImports[token] = request;
    try {
      return await request;
    } finally {
      _pendingImports.remove(token);
    }
  }
}
