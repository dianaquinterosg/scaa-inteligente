import 'package:flutter_test/flutter_test.dart';
import 'package:scaa_inteligente/admin_session.dart';
import 'package:scaa_inteligente/backend_client.dart';

class SessionClient extends BackendClient {
  String? revoked;

  @override
  Future<Object?> requestJson(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Duration responseTimeout = const Duration(seconds: 5),
    Future<void>? cancelled,
    String? tokenOverride,
  }) async {
    if (method == 'DELETE') {
      revoked = tokenOverride;
      return null;
    }
    return {'token': 'synthetic-token', 'expires_in': 2};
  }
}

void main() {
  test('El cliente exige HTTPS fuera de loopback y conserva el origen', () {
    const path = '/api/v1/admin/session';
    expect(
      BackendClient(baseUrl: 'http://127.0.0.1:8015').endpoint(path).path,
      path,
    );
    expect(
      BackendClient(baseUrl: 'https://scaa.local').endpoint(path).path,
      path,
    );
    expect(
      () => BackendClient(baseUrl: 'http://192.0.2.5').endpoint(path),
      throwsFormatException,
    );
    expect(
      () =>
          BackendClient(baseUrl: 'https://scaa.local')
              .endpoint('https://other.local/api/v1/admin/session'),
      throwsFormatException,
    );
  });

  testWidgets('La sesión limpia el token al vencer, revocar o recibir 401', (
    tester,
  ) async {
    final client = SessionClient();
    final session = AdminSession(client);
    addTearDown(session.dispose);
    await session.signIn('contraseña sintética');
    expect(session.active, isTrue);
    await tester.pump(const Duration(seconds: 2));
    expect(client.sessionToken, isNull);

    await session.signIn('contraseña sintética');
    await session.signOut();
    expect(session.active, isFalse);
    expect(client.revoked, 'synthetic-token');

    await session.signIn('contraseña sintética');
    client.rejectSession('token de una sesión anterior');
    expect(session.active, isTrue);
    client.rejectSession(client.sessionToken);
    expect(session.active, isFalse);
  });
}
