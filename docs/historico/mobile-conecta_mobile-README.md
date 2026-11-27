# Conecta+ — Flutter

Aplicativo para pessoas 50+ em Sergipe, integrado à mesma API Spring do React.

## Execução local

Na raiz do projeto, consulte `scripts/start-local-demo.ps1` e `docs/ml/execucao.md`. O ambiente de demonstração usa a API isolada em `http://localhost:18085/api`.

Nesta pasta:

```powershell
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub --dart-define=API_BASE_URL=http://localhost:18085/api
```

O teste HTTP real requer `ML_ISOLATED_TEST=true` e a API de QA disponível. Nunca executar criação de contas de teste em produção.

Acessibilidade permanece em Configurações. O cartão informativo da lista de sugestões foi removido por solicitação do usuário; o modelo continua experimental, treinado com dados sintéticos.

## Situação de entrega

Flutter Web foi compilado e testado. Isso não valida Android/iOS nativos. O Android ainda usa `com.example.conecta_mobile` e assinatura de depuração na configuração release; preparar identificador, assinatura própria e testes de dispositivo antes de distribuir.

Consulte a revisão atual em `../../output/auditoria-final/relatorio.html` e os limites do modelo em `../../docs/ml/relatorio-final.md`.


## Preparação Android local verificada nesta continuação

O projeto usa identificador `br.com.conectaplus.app`. O Gradle foi fixado em 8.14 para compatibilidade com o plugin Android 8.11.1. O arquivo de manifesto de debug foi corrigido, e a permissão de Internet está declarada. A assinatura de distribuição nunca usa automaticamente a chave de debug.

Ferramentas locais: Java 17, Flutter 3.47.5, NDK 28.2.13676358, plataformas Android 35/36 e Build Tools 35.0.0. Nesta instalação, o `sdkmanager` é um adaptador para o novo Android CLI: o pacote NDK foi instalado com `android sdk install ndk/28.2.13676358`.

Para gerar uma versão de teste para o emulador Android:

```powershell
flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:18085/api
```

A API precisa estar ativa no computador. O endereço `10.0.2.2` é destinado ao emulador; não deve ser usado como endereço de produção. Para um celular por USB, gere com `API_BASE_URL=http://localhost:18085/api` e configure `adb reverse tcp:18085 tcp:18085` antes de abrir o aplicativo. Essa execução em aparelho ainda depende de um dispositivo conectado.

Para distribuição, preencher `android/key.properties` a partir do exemplo e usar uma chave própria. O arquivo e as chaves estão ignorados pelo Git. Não há validação iOS em Windows.

Resultados atualizados: `../../output/prontidao-local/relatorio.html`.
