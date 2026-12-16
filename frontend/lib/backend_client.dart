import 'dart:convert';
import 'dart:io';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message, {this.detail});
  final int statusCode;
  final String message;
  final Map<String, dynamic>? detail;
  @override
  String toString() => message;
}

class BackendClient {
  BackendClient({String? baseUrl})
    : baseUri = Uri.parse(
        baseUrl ??
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: 'http://localhost:8000',
            ),
      );
  final Uri baseUri;
  String? sessionToken;
  void Function()? onSessionRejected;

  Uri endpoint(String path) {
    final uri = baseUri.resolve(path);
    final loopback =
        uri.host == 'localhost' ||
        InternetAddress.tryParse(uri.host)?.isLoopback == true;
    if (uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.scheme != 'https' && !(uri.scheme == 'http' && loopback)) ||
        !['http', 'https'].contains(baseUri.scheme) ||
        uri.origin != baseUri.origin) {
      throw const FormatException(
        'Usa HTTPS para acceder fuera de este dispositivo.',
      );
    }
    return uri;
  }

  void rejectSession(String? token) {
    if (token != null && token == sessionToken) onSessionRejected?.call();
  }

  Future<Object?> requestJson(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Duration responseTimeout = const Duration(seconds: 5),
    Future<void>? cancelled,
    String? tokenOverride,
  }) async {
    final uri = endpoint(path);
    final token = tokenOverride ?? sessionToken;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    Future<Object?> send() async {
      final request = await client.openUrl(method, uri);
      request.followRedirects = false;
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(body));
      }
      final response = await request.close().timeout(responseTimeout);
      if (response.statusCode == HttpStatus.unauthorized) rejectSession(token);
      final text = await utf8.decoder
          .bind(response)
          .join()
          .timeout(responseTimeout);
      if (response.statusCode == HttpStatus.noContent) return null;
      final data = jsonDecode(text);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = data is Map<String, dynamic> ? data['detail'] : null;
        final message = detail is String
            ? detail
            : detail is Map<String, dynamic> && detail['message'] is String
            ? detail['message'] as String
            : detail is List
            ? detail
                  .map(
                    (item) => item is Map
                        ? item['msg'].toString()
                        : 'Entrada no válida',
                  )
                  .join('. ')
            : 'No se pudo completar la solicitud';
        throw ApiException(
          response.statusCode,
          message,
          detail: detail is Map<String, dynamic> ? detail : null,
        );
      }
      return data;
    }

    try {
      return await (cancelled == null
          ? send()
          : Future.any<Object?>([send(), cancelled.then((_) => null)]));
    } finally {
      client.close(force: true);
    }
  }

  Future<void> check() async {
    final data = await requestJson('GET', '/api/v1/health');
    if (data is! Map<String, dynamic> ||
        data['status'] != 'ok' ||
        data['database'] != 'ok') {
      throw const FormatException('Respuesta de salud no válida');
    }
  }
}
