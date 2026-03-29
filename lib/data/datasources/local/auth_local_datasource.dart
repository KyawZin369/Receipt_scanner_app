import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/hive_constants.dart';
import '../../../domain/entities/auth_session.dart';
import '../../models/user_model.dart';

abstract class AuthLocalDatasource {
  AuthSession? get currentSession;

  Future<void> saveSession(AuthSession session);

  Future<void> clearSession();
}

class AuthLocalDatasourceImpl implements AuthLocalDatasource {
  AuthLocalDatasourceImpl(this._box);

  final Box<UserModel> _box;

  @override
  AuthSession? get currentSession {
    final u = _box.get(HiveConstants.sessionKey);
    if (u == null || (u.accessToken ?? '').isEmpty) return null;
    return AuthSession(
      id: u.id,
      email: u.email,
      username: u.displayName,
      accessToken: u.accessToken!,
    );
  }

  @override
  Future<void> saveSession(AuthSession session) async {
    final model = UserModel(
      id: session.id,
      email: session.email,
      displayName: session.username,
      accessToken: session.accessToken,
      createdAt: DateTime.now(),
    );
    await _box.put(HiveConstants.sessionKey, model);
  }

  @override
  Future<void> clearSession() async {
    await _box.delete(HiveConstants.sessionKey);
  }
}
