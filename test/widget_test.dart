import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:gps/main.dart';

void main() {
  late MockClient client;

  setUp(() {
    client = MockClient((request) async {
      // Simula a consulta de quadras.
      if (request.method == 'GET' && request.url.path == '/api/quadras/') {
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
            }
          ]
          ''',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      // Simula a consulta de horários ocupados.
      if (request.method == 'GET' &&
          request.url.path == '/api/agendamentos/horarios-ocupados/') {
        return http.Response(
          '''
          {
            "quadra": 1,
            "data": "2026-12-03",
            "horarios_ocupados": []
          }
          ''',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      return http.Response(
        '{"detail": "Endpoint não encontrado"}',
        404,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
  });

  tearDown(() {
    client.close();
  });

  testWidgets('TennisApp inicia e exibe a tela principal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(TennisApp(httpClient: client));

    await tester.pumpAndSettle();

    expect(find.byType(TennisApp), findsOneWidget);
    expect(find.byType(TennisLandingPage), findsOneWidget);
  });
}
