import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:gps/services/api_exception.dart';
import 'package:gps/services/quadra_service.dart';

Map<String, dynamic> quadraJson({
  bool ativa = true,
  String nome = 'Quadra Teste',
}) {
  return {
    'id': 1,
    'nome': nome,
    'tipo_piso': 'Saibro',
    'valor_hora': '100.00',
    'ativa': ativa,
  };
}

void main() {
  group('Gerenciamento administrativo de quadras', () {
    test('Lista quadras ativas e inativas com token', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/quadras/');
        expect(request.headers['authorization'], 'Token token_teste');

        return http.Response(
          jsonEncode([
            quadraJson(),
            {...quadraJson(ativa: false), 'id': 2},
          ]),
          200,
        );
      });

      addTearDown(client.close);

      final service = QuadraService(client: client);

      final quadras = await service.listarQuadras(
        apenasAtivas: false,
        token: 'token_teste',
      );

      expect(quadras.length, 2);
      expect(quadras.first.ativa, isTrue);
      expect(quadras.last.ativa, isFalse);
    });

    test('Cadastra uma nova quadra', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/quadras/');
        expect(request.headers['authorization'], 'Token token_teste');

        expect(jsonDecode(request.body), {
          'nome': 'Quadra Teste',
          'tipo_piso': 'Saibro',
          'valor_hora': '100.00',
          'ativa': true,
        });

        return http.Response(jsonEncode(quadraJson()), 201);
      });

      addTearDown(client.close);

      final service = QuadraService(client: client);

      final quadra = await service.criarQuadra(
        token: 'token_teste',
        nome: 'Quadra Teste',
        tipoPiso: 'Saibro',
        valorHora: 100,
        ativa: true,
      );

      expect(quadra.id, 1);
      expect(quadra.nome, 'Quadra Teste');
    });

    test('Edita uma quadra existente', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/quadras/1/');
        expect(request.headers['authorization'], 'Token token_teste');

        expect(jsonDecode(request.body), {
          'nome': 'Quadra Editada',
          'tipo_piso': 'Saibro',
          'valor_hora': '120.00',
          'ativa': true,
        });

        return http.Response(
          jsonEncode({
            ...quadraJson(nome: 'Quadra Editada'),
            'valor_hora': '120.00',
          }),
          200,
        );
      });

      addTearDown(client.close);

      final service = QuadraService(client: client);

      final quadra = await service.atualizarQuadra(
        token: 'token_teste',
        id: 1,
        nome: 'Quadra Editada',
        tipoPiso: 'Saibro',
        valorHora: 120,
        ativa: true,
      );

      expect(quadra.nome, 'Quadra Editada');
      expect(quadra.valorHora, 120);
    });

    test('Altera a disponibilidade da quadra', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/quadras/1/');
        expect(request.headers['authorization'], 'Token token_teste');

        final dados = jsonDecode(request.body) as Map;
        final ativa = dados['ativa'] as bool;

        expect(dados.length, 1);

        return http.Response(jsonEncode(quadraJson(ativa: ativa)), 200);
      });

      addTearDown(client.close);

      final service = QuadraService(client: client);

      final inativa = await service.alterarDisponibilidade(
        token: 'token_teste',
        id: 1,
        ativa: false,
      );

      expect(inativa.ativa, isFalse);

      final ativa = await service.alterarDisponibilidade(
        token: 'token_teste',
        id: 1,
        ativa: true,
      );

      expect(ativa.ativa, isTrue);
    });

    test('Trata falha de autenticacao', () async {
      final client = MockClient((request) async {
        return http.Response('{"detail":"Token invalido"}', 401);
      });

      addTearDown(client.close);

      final service = QuadraService(client: client);

      await expectLater(
        service.listarQuadras(apenasAtivas: false, token: 'token_invalido'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
    });
  });
}
