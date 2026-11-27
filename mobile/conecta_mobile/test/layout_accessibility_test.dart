import 'package:conecta_mobile/core/theme/mobile_theme.dart';
import 'package:conecta_mobile/data/api_client.dart';
import 'package:conecta_mobile/features/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'widget_test.dart' show MemoryTokenStore;

void main() {
  for (final high in [false, true]) {
    testWidgets('settings at 360px and 200% text, contrast=$high', (tester) async {
      tester.view.physicalSize = const Size(360, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = ApiClient(baseUrl: 'http://localhost:8080/api', tokenStore: MemoryTokenStore(),
        httpClient: MockClient((request) async => http.Response(request.url.path.contains('blocks') ? '[]' : '{}', 200)));
      await tester.pumpWidget(MaterialApp(
        theme: high ? MobileTheme.highContrastTheme() : MobileTheme.lightTheme(),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)), child: child!),
        home: SettingsScreen(api: api, textScale: 1.4, highContrast: high, onTextScaleChanged: (_) {}, onHighContrastChanged: (_) {}),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Configurações'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (high) {
        final theme = Theme.of(tester.element(find.byType(SettingsScreen)));
        expect(theme.colorScheme.onSurface, Colors.white);
        expect(theme.colorScheme.onSurfaceVariant, Colors.white);
      }
    });
  }
}
