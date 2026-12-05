import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';

class AuthService {
  const AuthService(this._client);

  final http.Client _client;

  Future<String> login({
    required String username,
    required String password,
  }) async {
    final uri = ApiConfig.endpoint('auth/login/');

    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'username': username.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw ApiException(
        statusCode: response.statusCode,
        message: switch (response.statusCode) {
          400 || 401 => 'Usuário ou senha incorretos.',
          403 => 'Acesso não autorizado.',
          429 => 'Muitas tentativas. Tente novamente mais tarde.',
          _ => 'Não foi possível realizar o login.',
        },
      );
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map ||
        dados['token'] is! String ||
        (dados['token'] as String).trim().isEmpty) {
      throw const FormatException('Resposta de autenticação inválida.');
    }

    return dados['token'] as String;
  }

  static Map<String, String> authenticatedHeaders(String token) {
    return {'Accept': 'application/json', 'Authorization': 'Token $token'};
  }
}
