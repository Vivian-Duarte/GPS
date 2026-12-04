
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:gps/models/agendamento.dart';
import 'package:gps/services/agendamento_service.dart';
import 'package:gps/services/api_exception.dart';

void main() {
  group('AgendamentoService', () {
    test('consulta horários ocupados corretamente', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(
          request.url.path,
          '/api/agendamentos/horarios-ocupados/',
        );

        expect(
          request.url.queryParameters['quadra'],
          '1',
        );

        expect(
          request.url.queryParameters['data'],
          '2026-12-05',
        );

        return http.Response(
          '''
          {
            "quadra": 1,
            "data": "2026-12-05",
            "horarios_ocupados": [
              "15:00:00",
              "09:30"
            ]
          }
          ''',
          200,
          headers: {
            'content-type': 'application/json',
          },
        );
      });

      addTearDown(client.close);

      final service = AgendamentoService(client: client);

      final horarios = await service.listarHorariosOcupados(
        quadraId: 1,
        data: DateTime(2026, 12, 5),
      );

      expect(horarios, {'15:00', '09:30'});
    });

    test('rejeita horários inválidos retornados pela API', () async {
      final client = MockClient((request) async {
        return http.Response(
          '''
          {
            "horarios_ocupados": ["25:90:00"]
          }
          ''',
          200,
          headers: {
            'content-type': 'application/json',
          },
        );
      });

      addTearDown(client.close);

      final service = AgendamentoService(client: client);

      await expectLater(
        service.listarHorariosOcupados(
          quadraId: 1,
          data: DateTime(2026, 12, 5),
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('cria um agendamento corretamente', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/agendamentos/');

        final body = jsonDecode(request.body);

        expect(body['quadra'], 1);
        expect(body['nome_cliente'], 'Cliente Teste');
        expect(body['telefone_cliente'], '31999990000');
        expect(body['data'], '2026-12-05');
        expect(body['horario_inicio'], '15:00:00');

        return http.Response(
          '''
          {
            "id": 10,
            "quadra": 1,
            "quadra_nome": "Quadra Central",
            "nome_cliente": "Cliente Teste",
            "telefone_cliente": "31999990000",
            "data": "2026-12-05",
            "horario_inicio": "15:00:00",
            "status": "PENDENTE"
          }
          ''',
          201,
          headers: {
            'content-type': 'application/json',
          },
        );
      });

      addTearDown(client.close);

      final service = AgendamentoService(client: client);

      final agendamento = await service.criarAgendamento(
        quadraId: 1,
        nomeCliente: 'Cliente Teste',
        telefoneCliente: '31999990000',
        data: DateTime(2026, 12, 5),
        horarioInicio: '15:00',
      );

      expect(agendamento, isA<Agendamento>());
      expect(agendamento.id, 10);
      expect(agendamento.quadraNome, 'Quadra Central');
      expect(agendamento.status, 'PENDENTE');
      expect(agendamento.horarioInicio, '15:00:00');
    });

    test('apresenta erro quando o horário não está disponível', () async {
      final client = MockClient((request) async {
        return http.Response(
          '{"detail": "Horário indisponível"}',
          409,
          headers: {
            'content-type': 'application/json',
          },
        );
      });

      addTearDown(client.close);

      final service = AgendamentoService(client: client);

      await expectLater(
        service.criarAgendamento(
          quadraId: 1,
          nomeCliente: 'Cliente Teste',
          telefoneCliente: '31999990000',
          data: DateTime(2026, 12, 5),
          horarioInicio: '15:00',
        ),
        throwsA(
          isA<ApiException>()
              .having(
                (error) => error.statusCode,
                'statusCode',
                409,
              )
              .having(
                (error) => error.message,
                'message',
                'Horário indisponível',
              ),
        ),
      );
    });

    test('não envia horário com formato inválido', () async {
      final client = MockClient((request) async {
        fail('A requisição não deveria ter sido enviada.');
      });

      addTearDown(client.close);

      final service = AgendamentoService(client: client);

      await expectLater(
        service.criarAgendamento(
          quadraId: 1,
          nomeCliente: 'Cliente Teste',
          telefoneCliente: '31999990000',
          data: DateTime(2026, 12, 5),
          horarioInicio: '25:90',
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
