import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:conecta_mobile/data/api_client.dart';
import 'package:conecta_mobile/features/settings/settings_screen.dart';
import 'widget_test.dart' show MemoryTokenStore;

void main() {
  testWidgets('new contrast and font values persist without relying on parent rebuild', (tester) async {
    Map<String, dynamic> saved = {'highContrast': false, 'fontSizeScale': 1.0};
    final api = ApiClient(tokenStore: (MemoryTokenStore()..token = 'test-session'), httpClient: MockClient((request) async {
      if (request.url.path.endsWith('/settings')) {
        if (request.method == 'PUT') saved = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(jsonEncode(saved), 200);
      }
      return http.Response('[]', 200);
    }));
    Widget screen() => MaterialApp(home: SettingsScreen(key: UniqueKey(), api: api,
      textScale: 1, highContrast: false, onTextScaleChanged: (_) {}, onHighContrastChanged: (_) {}));
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(saved['highContrast'], true);
    final slider = tester.widget<Slider>(find.byType(Slider));
    slider.onChanged!(1.3);
    await tester.pump();
    tester.widget<Slider>(find.byType(Slider)).onChangeEnd!(1.3);
    await tester.pumpAndSettle();
    expect(saved['fontSizeScale'], 1.3);
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile).first).value, true);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 1.3);
  });
}
