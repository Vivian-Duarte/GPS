import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:gps/services/auth_service.dart';
import 'package:gps/services/api_exception.dart';

void main() {
  group('AuthService', () {
    test('Realiza login e retorna o token', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');

        expect(request.url.path, '/api/auth/login/');

        expect(jsonDecode(request.body), {
          'username': 'proprietario',
          'password': 'senha_teste',
        });

        return http.Response('{"token":"token_teste"}', 200);
      });

      addTearDown(client.close);

      final service = AuthService(client);

      final token = await service.login(
        username: 'proprietario',
        password: 'senha_teste',
      );

      expect(token, 'token_teste');
    });

    test('Rejeita credenciais invalidas', () async {
      final client = MockClient((request) async {
        return http.Response('{"detail":"Invalid credentials"}', 400);
      });

      addTearDown(client.close);

      final service = AuthService(client);

      await expectLater(
        service.login(username: 'usuario_invalido', password: 'senha_invalida'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 400)
              .having(
                (error) => error.message,
                'message',
                'Usuário ou senha incorretos.',
              ),
        ),
      );
    });

    test('Rejeita resposta sem token', () async {
      final client = MockClient((request) async {
        return http.Response('{}', 200);
      });

      addTearDown(client.close);

      final service = AuthService(client);

      await expectLater(
        service.login(username: 'proprietario', password: 'senha_teste'),
        throwsA(isA<FormatException>()),
      );
    });

    test('Rejeita token vazio', () async {
      final client = MockClient((request) async {
        return http.Response('{"token":""}', 200);
      });

      addTearDown(client.close);

      final service = AuthService(client);

      await expectLater(
        service.login(username: 'proprietario', password: 'senha_teste'),
        throwsA(isA<FormatException>()),
      );
    });

    test('Trata erro interno do servidor', () async {
      final client = MockClient((request) async {
        return http.Response('{"detail":"Server error"}', 500);
      });

      addTearDown(client.close);

      final service = AuthService(client);

      await expectLater(
        service.login(username: 'proprietario', password: 'senha_teste'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    });

    test('Trata falha de conexao', () async {
      final client = MockClient((request) async {
        throw http.ClientException('Servidor indisponivel');
      });

      addTearDown(client.close);

      final service = AuthService(client);

      await expectLater(
        service.login(username: 'proprietario', password: 'senha_teste'),
        throwsA(isA<http.ClientException>()),
      );
    });

    test('Monta cabecalho de autenticacao', () {
      final headers = AuthService.authenticatedHeaders('token_teste');

      expect(headers['Authorization'], 'Token token_teste');

      expect(headers['Accept'], 'application/json');
    });
  });
}
