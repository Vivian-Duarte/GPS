import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/quadra.dart';
import 'api_exception.dart';

class QuadraService {
  QuadraService({http.Client? client}) : this._internal(client);

  QuadraService._internal(this._client);

  final http.Client? _client;

  Future<http.Response> _get(Uri uri) {
    final headers = {'Accept': 'application/json'};

    final client = _client;

    if (client != null) {
      return client.get(uri, headers: headers);
    }

    return http.get(uri, headers: headers);
  }

  Future<List<Quadra>> listarQuadras({bool apenasAtivas = true}) async {
    final uri = ApiConfig.endpoint('quadras/');

    final response = await _get(uri);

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
}
