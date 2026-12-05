import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/quadra.dart';
import 'api_exception.dart';
import 'auth_service.dart';

class QuadraService {
  QuadraService({http.Client? client}) : this._internal(client);

  QuadraService._internal(this._client);

  final http.Client? _client;

  Future<http.Response> _get(Uri uri, {String? token}) {
    final headers = token == null
        ? {'Accept': 'application/json'}
        : AuthService.authenticatedHeaders(token);

    final client = _client;

    if (client != null) {
      return client.get(uri, headers: headers);
    }

    return http.get(uri, headers: headers);
  }

  Future<List<Quadra>> listarQuadras({
    bool apenasAtivas = true,
    String? token,
  }) async {
    final uri = ApiConfig.endpoint('quadras/');

    final response = await _get(
      uri,
      token: token,
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! List) {
      throw const FormatException('Formato de resposta das quadras inválido.');
    }

    final quadras = dados.map((item) {
      return Quadra.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();

    if (apenasAtivas) {
      return quadras.where((quadra) => quadra.ativa).toList();
    }

    return quadras;
  }

  Future<Quadra> criarQuadra({
    required String token,
    required String nome,
    required String tipoPiso,
    required double valorHora,
    required bool ativa,
  }) async {
    final uri = ApiConfig.endpoint('quadras/');

    final headers = {
      ...AuthService.authenticatedHeaders(token),
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({
      'nome': nome.trim(),
      'tipo_piso': tipoPiso.trim(),
      'valor_hora': valorHora.toStringAsFixed(2),
      'ativa': ativa,
    });

    final client = _client;

    final response =
        await (client != null
                ? client.post(uri, headers: headers, body: body)
                : http.post(uri, headers: headers, body: body))
            .timeout(const Duration(seconds: 15));

    return _interpretarQuadra(response);
  }

  Future<Quadra> atualizarQuadra({
    required String token,
    required int id,
    required String nome,
    required String tipoPiso,
    required double valorHora,
    required bool ativa,
  }) {
    return _atualizar(
      token: token,
      id: id,
      dados: {
        'nome': nome.trim(),
        'tipo_piso': tipoPiso.trim(),
        'valor_hora': valorHora.toStringAsFixed(2),
        'ativa': ativa,
      },
    );
  }

  Future<Quadra> alterarDisponibilidade({
    required String token,
    required int id,
    required bool ativa,
  }) {
    return _atualizar(token: token, id: id, dados: {'ativa': ativa});
  }

  Future<Quadra> _atualizar({
    required String token,
    required int id,
    required Map<String, dynamic> dados,
  }) async {
    final uri = ApiConfig.endpoint('quadras/$id/');

    final headers = {
      ...AuthService.authenticatedHeaders(token),
      'Content-Type': 'application/json',
    };

    final body = jsonEncode(dados);
    final client = _client;

    final response =
        await (client != null
                ? client.patch(uri, headers: headers, body: body)
                : http.patch(uri, headers: headers, body: body))
            .timeout(const Duration(seconds: 15));

    return _interpretarQuadra(response);
  }

  Quadra _interpretarQuadra(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map) {
      throw const FormatException('Resposta de quadra inválida.');
    }

    return Quadra.fromJson(Map<String, dynamic>.from(dados));
  }
}
