import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:conecta_mobile/data/api_client.dart';
import 'package:conecta_mobile/features/matches/matches_tab.dart';

class TestTokens implements TokenStore {
  @override Future<String?> read() async => 'test-token';
  @override Future<void> write(String value) async {}
  @override Future<void> clear() async {}
}
void main() {
  testWidgets('user-provided affinity index rendered', (tester) async {
    tester.view.physicalSize=const Size(700,1200);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final api=ApiClient(tokenStore:TestTokens(),httpClient:MockClient((r) async {
      expect(r.url.path,'/api/matches');expect(r.headers['Authorization'],'Bearer test-token');
      return http.Response(jsonEncode([{'id':'test-id','name':'Pessoa teste','age':60,'city':'Aracaju','state':'SE','score':.63,'trainingDataOrigin':'user-provided','validatedOnRealUsers':false,'explanation':'Interesse informado em comum: plantas.'}]),200,headers:{'content-type':'application/json; charset=utf-8'});
    }));
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:MatchesTab(api:api,interests:const []))));
    expect(find.byType(CircularProgressIndicator),findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('63/100'),findsOneWidget);
    expect(find.text('Sugestões em teste'), findsNothing);
    expect(find.textContaining('Modelo treinado com dados sintéticos'), findsNothing);
    expect(find.textContaining('Pessoa teste'),findsOneWidget);
    await tester.tap(find.text('Ver detalhes e conectar'));await tester.pumpAndSettle();
    expect(find.text('Afinidade: 63/100'),findsOneWidget);
  });
  testWidgets('model failure is an error, not empty successful recommendations',(tester) async {
    final api=ApiClient(tokenStore:TestTokens(),httpClient:MockClient((_) async =>http.Response('{"message":"Modelo indisponível"}',503)));
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:MatchesTab(api:api,interests:const []))));await tester.pumpAndSettle();
    expect(find.text('Não foi possível carregar as sugestões.'),findsOneWidget);
    expect(find.text('Tentar novamente'),findsOneWidget);
    expect(find.text('Ainda não há sugestões'),findsNothing);
  });
}
