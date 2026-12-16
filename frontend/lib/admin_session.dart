import 'dart:async';

import 'package:flutter/foundation.dart';

import 'backend_client.dart';

abstract class AdminAccess extends ChangeNotifier {
  bool get active;
  Future<void> signIn(String password);
  Future<void> signOut();
}

class AdminSession extends AdminAccess {
  AdminSession(this.client) {
    client.onSessionRejected = _clear;
  }

  final BackendClient client;
  Timer? _expiry;

  @override
  bool get active => client.sessionToken != null;

  @override
  Future<void> signIn(String password) async {
    final clock = Stopwatch()..start();
    final result = await client.requestJson(
      'POST',
      '/api/v1/admin/session',
      body: {'password': password},
    ) as Map<String, dynamic>;
    final token = result['token'] as String;
    final remaining =
        Duration(seconds: result['expires_in'] as int) - clock.elapsed;
    if (remaining <= Duration.zero) {
      throw const ApiException(401, 'La sesión expiró. Vuelve a entrar.');
    }
    _expiry?.cancel();
    client.sessionToken = token;
    _expiry = Timer(remaining, _clear);
    notifyListeners();
  }

  void _clear() {
    if (!active) return;
    _expiry?.cancel();
    client.sessionToken = null;
    notifyListeners();
  }

  @override
  Future<void> signOut() async {
    final token = client.sessionToken;
    _clear();
    if (token != null) {
      await client.requestJson(
        'DELETE',
        '/api/v1/admin/session',
        tokenOverride: token,
      );
    }
  }

  @override
  void dispose() {
    _expiry?.cancel();
    client.onSessionRejected = null;
    client.sessionToken = null;
    super.dispose();
  }
}
