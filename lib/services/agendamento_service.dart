import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/agendamento.dart';
import 'api_exception.dart';

class AgendamentoService {
  AgendamentoService({http.Client? client}) : this._internal(client);

  AgendamentoService._internal(this._client);

  final http.Client? _client;

  Future<http.Response> _get(Uri uri) {
    final headers = {'Accept': 'application/json'};

    final client = _client;

    if (client != null) {
      return client.get(uri, headers: headers);
    }

    return http.get(uri, headers: headers);
  }

  Future<http.Response> _post(Uri uri, {required Map<String, dynamic> body}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final encodedBody = jsonEncode(body);
    final client = _client;

    if (client != null) {
      return client.post(uri, headers: headers, body: encodedBody);
    }

    return http.post(uri, headers: headers, body: encodedBody);
  }

  String _formatarData(DateTime data) {
    final ano = data.year.toString().padLeft(4, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final dia = data.day.toString().padLeft(2, '0');

    return '$ano-$mes-$dia';
  }

  String _normalizarHorario(dynamic horario) {
    if (horario is! String) {
      throw const FormatException('Horário recebido possui formato inválido.');
    }

    final valor = horario.trim();

    final regex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)(?::[0-5]\d)?$');

    final match = regex.firstMatch(valor);

    if (match == null) {
      throw FormatException('Horário inválido: $valor');
    }

    return '${match.group(1)}:${match.group(2)}';
  }

  String _formatarHorarioParaEnvio(String horario) {
    final valor = horario.trim();

    final regex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)(?::[0-5]\d)?$');

    if (!regex.hasMatch(valor)) {
      throw FormatException('Horário inválido: $valor');
    }

    return valor.length == 5 ? '$valor:00' : valor;
  }

  Future<Set<String>> listarHorariosOcupados({
    required int quadraId,
    required DateTime data,
  }) async {
    final uri = ApiConfig.endpoint(
      'agendamentos/horarios-ocupados/',
      queryParameters: {
        'quadra': quadraId.toString(),
        'data': _formatarData(data),
      },
    );

    final response = await _get(uri);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map) {
      throw const FormatException('Formato de resposta dos horários inválido.');
    }

    final horarios = dados['horarios_ocupados'];

    if (horarios is! List) {
      throw const FormatException('Lista de horários ocupados inválida.');
    }

    final horariosNormalizados = <String>{};

    for (final horario in horarios) {
      horariosNormalizados.add(_normalizarHorario(horario));
    }

    return horariosNormalizados;
  }

  Future<Agendamento> criarAgendamento({
    required int quadraId,
    required String nomeCliente,
    required String telefoneCliente,
    required DateTime data,
    required String horarioInicio,
  }) async {
    final uri = ApiConfig.endpoint('agendamentos/');

    final response = await _post(
      uri,
      body: {
        'quadra': quadraId,
        'nome_cliente': nomeCliente,
        'telefone_cliente': telefoneCliente,
        'data': _formatarData(data),
        'horario_inicio': _formatarHorarioParaEnvio(horarioInicio),
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response);
    }

    final dados = decodeResponseBody(response);

    if (dados is! Map) {
      throw const FormatException('Resposta de agendamento inválida.');
    }

    return Agendamento.fromJson(Map<String, dynamic>.from(dados));
  }
}
