import 'dart:convert';

import 'package:conecta_mobile/conecta_mobile_app.dart';
import 'package:conecta_mobile/data/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('welcome opens signup and login', (tester) async {
    final api = ApiClient(
      httpClient: MockClient((_) async => http.Response('{}', 500)),
      tokenStore: MemoryTokenStore(),
      baseUrl: 'http://localhost:8080/api',
    );
    await tester.pumpWidget(ConectaMobileApp(apiClient: api));
    await tester.pumpAndSettle();

    expect(find.text('Novas conexões. Novas possibilidades.'), findsOneWidget);
    await tester.ensureVisible(find.text('Criar minha conta'));
    await tester.tap(find.text('Criar minha conta'));
    await tester.pumpAndSettle();
    expect(find.text('Criar conta'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Já tenho uma conta'));
    await tester.tap(find.text('Já tenho uma conta'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar').last, findsOneWidget);
  });

  testWidgets('registration saves profile and loads AI match suggestions', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tokenStore = MemoryTokenStore();
    final requests = <String>[];
    final profile = <String, dynamic>{
      'userId': 'user-1',
      'email': 'maria@example.com',
      'fullName': 'Maria Silva',
      'birthDate': '1971-06-15',
      'city': 'Aracaju',
      'state': 'SE',
      'bio': '',
      'connectionGoal': 'LEARN',
      'skillsOffered': <String>[],
      'needs': <String>[],
      'interests': <String>[],
    };
    final api = ApiClient(
      httpClient: MockClient((request) async {
        requests.add('${request.method} ${request.url.path}');
        if (request.url.path.endsWith('/auth/register')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['state'], 'SE');
          expect(body['fullName'], 'Maria Silva');
          return http.Response(jsonEncode({'token': 'test-jwt', 'profile': profile}), 201);
        }
        if (request.url.path.endsWith('/profile')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['skillsOffered'], contains('Costura'));
          expect(body['needs'], contains('Aprender informática'));
          return http.Response(jsonEncode({...profile, ...body}), 200);
        }
        if (request.url.path.endsWith('/matches')) {
          return http.Response('[]', 200);
        }
        if (request.url.path.endsWith('/connections') ||
            request.url.path.endsWith('/connections/history') ||
            request.url.path.endsWith('/notifications') ||
            request.url.path.endsWith('/settings')) {
          return http.Response('[]', 200);
        }
        return http.Response(jsonEncode({'message': 'Unexpected request'}), 404);
      }),
      tokenStore: tokenStore,
      baseUrl: 'http://localhost:8080/api',
    );

    await tester.pumpWidget(ConectaMobileApp(apiClient: api));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Criar minha conta'));
    await tester.tap(find.text('Criar minha conta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Maria Silva');
    await tester.enterText(find.byType(TextFormField).at(1), 'maria@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'senha-segura-50');
    await tester.tap(find.text('Selecionar data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Aracaju');
    await tester.scrollUntilVisible(
      find.text('Continuar para o perfil'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Continuar para o perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Seu perfil'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Costura');
    await tester.tap(find.byTooltip('Adicionar').first);
    await tester.enterText(find.byType(TextField).at(1), 'Aprender informática');
    await tester.tap(find.byTooltip('Adicionar').last);
    await tester.scrollUntilVisible(
      find.text('Encontrar conexões'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Encontrar conexões'));
    await tester.pumpAndSettle();

    expect(tokenStore.token, 'test-jwt');
    expect(requests, contains('PUT /api/profile'));
    expect(requests, contains('GET /api/matches'));
    expect(find.text('Ainda não há sugestões'), findsOneWidget);
  });
}

class MemoryTokenStore implements TokenStore {
  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}
