import 'dart:io';

import 'package:scaa_inteligente/backend_client.dart';

Future<BackendClient> connectProbe(String baseUrl) async {
  final client = BackendClient(baseUrl: baseUrl);
  final password = stdin.readLineSync();
  if (password == null) throw StateError('Falta la credencial sintética.');
  final result = await client.requestJson(
    'POST',
    '/api/v1/admin/session',
    body: {'password': password},
  ) as Map<String, dynamic>;
  client.sessionToken = result['token'] as String;
  return client;
}
