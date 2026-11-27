# Aplicativo Conecta+

Flutter, usando a mesma API e os mesmos dados da web. A versão mobile no navegador é construída pelo Compose e servida em localhost:8089. Consulte o [README principal](../../README.md).

## Desenvolvimento

`flutter pub get`, `flutter analyze` e `flutter test` verificam o aplicativo. O build Docker usa Flutter 3.44.0. Para abrir localmente: `./run-local-web.ps1`.

## Android

`flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:18088/api` gera o aplicativo para o emulador. Para celular USB, use localhost:18088 e configure `adb reverse tcp:18088 tcp:18088`.

Identificador: br.com.conectaplus.app. Java 17, Gradle 8.14 e Android Gradle Plugin 8.11.1. A distribuição exige chave própria em android/key.properties, com exemplo disponível. Não publique chaves. A compilação iOS exige macOS e Xcode.

O aplicativo funciona sem um modelo treinado: utiliza afinidades dos perfis. A autorização opcional para estudos fica em Configurações. Avaliar a utilidade de uma troca exige escolher a nota.
