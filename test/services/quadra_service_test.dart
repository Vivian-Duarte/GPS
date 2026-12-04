
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:gps/services/api_exception.dart';
import 'package:gps/services/quadra_service.dart';

void main() {
  group('QuadraService', () {
    test('lista somente quadras ativas por padrão', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/quadras/');

        return http.Response(
          '''
          [
            {
              "id": 1,
              "nome": "Quadra Central",
              "tipo_piso": "Saibro",
              "valor_hora": "120.00",
              "ativa": true
            },
            {
              "id": 2,
              "nome": "Quadra 02",
              "tipo_piso": "Duro",
              "valor_hora": "90.00",
              "ativa": true
            },
            {
              "id": 3,
              "nome": "Quadra 03",
              "tipo_piso": "Saibro",
              "valor_hora": "80.00",
              "ativa": false
            }
          ]
          ''',
          200,
          headers: {
            'content-type': 'application/json; charset=utf-8',
          },
        );
      });

      addTearDown(client.close);

      final service = QuadraService(client: client);

      final quadras = await service.listarQuadras();

      expect(quadras, hasLength(2));
      expect(quadras.every((quadra) => quadra.ativa), isTrue);
      expect(quadras.first.nome, 'Quadra Central');
      expect(quadras.first.valorHora, 120.0);
    });

    test('permite listar quadras inativas quando solicitado', () async {
      final client = MockClient((request) async {
        return http.Response(
          '''
          [
            {
              "id": 1,
              "nome": "Quadra Central",
              "tipo_piso": "Saibro",
              "valor_hora": "120.00",
              "ativa": true
            },
            {
              "id": 3,
              "nome": "Quadra 03",
              "tipo_piso": "Saibro",
              "valor_hora": "80.00",
              "ativa": false
            }
          ]
          ''',
          200,
          headers: {
            'content-type': 'application/json',
          },
        );
      });

      addTearDown(client.close);

      final service = QuadraService(client: client);

      final quadras = await service.listarQuadras(
        apenasAtivas: false,
      );

      expect(quadras, hasLength(2));
      expect(quadras.any((quadra) => !quadra.ativa), isTrue);
    });

    test('apresenta erro quando a API retorna HTTP 500', () async {
      final client = MockClient((request) async {
        return http.Response(
          '{"detail": "Erro interno do servidor"}',
          500,
          headers: {
            'content-type': 'application/json',
          },
        );
      });

      addTearDown(client.close);

      final service = QuadraService(client: client);

      await expectLater(
        service.listarQuadras(),
        throwsA(
          isA<ApiException>()
              .having(
                (error) => error.statusCode,
                'statusCode',
                500,
              )
              .having(
                (error) => error.message,
                'message',
                'Erro interno do servidor',
              ),
        ),
      );
    });

    test('rejeita resposta em formato inválido', () async {
      final client = MockClient((request) async {
        return http.Response(
          'Resposta inválida',
          200,
        );
      });

      addTearDown(client.close);

      final service = QuadraService(client: client);

      await expectLater(
        service.listarQuadras(),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
