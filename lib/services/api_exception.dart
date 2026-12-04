import 'dart:convert';

import 'package:http/http.dart' as http;

dynamic decodeResponseBody(http.Response response) {
  final body = utf8.decode(response.bodyBytes, allowMalformed: true);

  if (body.trim().isEmpty) {
    return null;
  }

  try {
    return jsonDecode(body);
  } on FormatException {
    return body;
  }
}

class ApiException implements Exception {
  const ApiException({required this.statusCode, required this.message});

  final int statusCode;
  final String message;

  factory ApiException.fromResponse(http.Response response) {
    final dados = decodeResponseBody(response);

    return ApiException(
      statusCode: response.statusCode,
      message: _extractMessage(dados, response.statusCode),
    );
  }

  static String _extractMessage(dynamic dados, int statusCode) {
    if (dados is Map) {
      const preferredKeys = [
        'detail',
        'erro',
        'error',
        'mensagem',
        'message',
        'non_field_errors',
      ];

      for (final key in preferredKeys) {
        final value = dados[key];

        if (value != null) {
          final message = _formatValue(value);

          if (message.isNotEmpty) {
            return message;
          }
        }
      }

      final messages = dados.entries
          .map((entry) {
            return '${entry.key}: ${_formatValue(entry.value)}';
          })
          .where((message) => !message.endsWith(': '))
          .toList();

      if (messages.isNotEmpty) {
        return messages.join('\n');
      }
    }

    if (dados is String && dados.trim().isNotEmpty) {
      return dados.trim();
    }

    return 'Erro na comunicação com a API (HTTP $statusCode).';
  }

  static String _formatValue(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).join(' ');
    }

    if (value is Map) {
      return jsonEncode(value);
    }

    return value?.toString() ?? '';
  }

  @override
  String toString() {
    return 'ApiException ($statusCode): $message';
  }
}
